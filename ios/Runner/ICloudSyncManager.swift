// 🤖 Generated wholely or partially with Gemini 4 Neon (High); Google Antigravity
import Flutter
import Foundation

/// Native iCloud Drive (`CloudDocuments`) sync bridge serving `com.opennote.app/icloud_sync`.
///
/// Uses `FileManager.default.url(forUbiquityContainerIdentifier: "iCloud.com.opennote.app")`,
/// `NSFileCoordinator` for safe cross-process reads/writes, `NSMetadataQuery` for live
/// remote change push notifications, and conflict-safe bidirectional sync (`*_conflict.sbn2`
/// backup preservation whenever divergent edits occur within 2 seconds).
final class ICloudSyncManager: NSObject {
  static let channelName = "com.opennote.app/icloud_sync"
  static let containerIdentifier = "iCloud.com.opennote.app"

  private typealias Payload = [String: Any]

  private static let conflictWindowSeconds: TimeInterval = 2.0

  private static let isoLock = NSLock()
  private static let isoFormatter: ISO8601DateFormatter = {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter
  }()

  private static let compactTimestampFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
    return formatter
  }()

  private struct LocalFileEntry {
    let url: URL
    let relativePath: String
    let modifiedAt: Date
    let sizeBytes: Int
  }

  private struct RemoteFileEntry {
    let logicalURL: URL
    let diskURL: URL
    let relativePath: String
    let modifiedAt: Date
    let sizeBytes: Int
    let downloadStatus: String
  }

  private enum SyncError: LocalizedError {
    case invalidPath(String)
    case containerUnavailable
    case missingSourceFile(String)
    case missingLocalRoot

    var errorDescription: String? {
      switch self {
      case .invalidPath(let path):
        return "Invalid sync path: \(path)"
      case .containerUnavailable:
        return "iCloud Drive is unavailable. Sign in to iCloud in Apple Settings."
      case .missingSourceFile(let path):
        return "File not found: \(path)"
      case .missingLocalRoot:
        return "Could not resolve Opennote's local documents folder."
      }
    }
  }

  private let ioQueue = DispatchQueue(label: "com.opennote.app.icloud_sync.io", qos: .utility)
  private let stateLock = NSLock()

  private var channel: FlutterMethodChannel?
  private var metadataQuery: NSMetadataQuery?
  private var cachedDocumentsURL: URL?

  deinit {
    NotificationCenter.default.removeObserver(self)
    if let query = metadataQuery {
      if Thread.isMainThread {
        query.stop()
      } else {
        DispatchQueue.main.async {
          query.stop()
        }
      }
    }
  }

  // MARK: - Lifecycle

  /// Binds the `com.opennote.app/icloud_sync` MethodChannel and starts watching
  /// iCloud account identity changes and remote file updates when available.
  func attach(messenger: FlutterBinaryMessenger) {
    guard channel == nil else { return }
    let primary = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    primary.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    channel = primary

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleUbiquityIdentityDidChange),
      name: NSNotification.Name.NSUbiquityIdentityDidChange,
      object: nil
    )

    ioQueue.async { [weak self] in
      _ = self?.resolveDocumentsURL()
    }
  }

  @objc private func handleUbiquityIdentityDidChange() {
    ioQueue.async { [weak self] in
      guard let self = self else { return }
      let resolved = self.resolveDocumentsURL()
      if resolved.url == nil {
        DispatchQueue.main.async { [weak self] in
          self?.stopMetadataQuery()
        }
      }
    }
  }

  // MARK: - Method dispatch

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "isAvailable":
      runOnIO(result) { self.checkAvailability() }
    case "listRemoteFiles":
      runOnIO(result) { self.listRemoteFiles() }
    case "uploadFile":
      let localPath = args["localPath"] as? String ?? ""
      let relativePath = args["relativePath"] as? String ?? ""
      runOnIO(result) { self.uploadFile(localPath: localPath, relativePath: relativePath) }
    case "downloadFile":
      let relativePath = args["relativePath"] as? String ?? ""
      let localPath = args["localPath"] as? String ?? ""
      runOnIO(result) { self.downloadFile(relativePath: relativePath, localPath: localPath) }
    case "deleteFile":
      let relativePath = args["relativePath"] as? String ?? ""
      runOnIO(result) { self.deleteFile(relativePath: relativePath) }
    case "syncNow":
      let localRootPath = args["localRootPath"] as? String ?? ""
      runOnIO(result) { self.syncNow(localRootPath: localRootPath) }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func runOnIO(_ result: @escaping FlutterResult, _ work: @escaping () -> Any?) {
    ioQueue.async {
      let value = work()
      DispatchQueue.main.async {
        result(value)
      }
    }
  }

  // MARK: - Container availability

  private func checkAvailability() -> Payload {
    let resolved = resolveDocumentsURL()
    var payload: Payload = [
      "available": resolved.url != nil,
      "accountStatus": resolved.accountStatus,
    ]
    payload["containerPath"] = Self.orNull(resolved.url?.path)
    return payload
  }

  private func resolveDocumentsURL() -> (url: URL?, accountStatus: String) {
    guard FileManager.default.ubiquityIdentityToken != nil else {
      setCachedDocumentsURL(nil)
      return (nil, "signed_out")
    }
    guard let containerURL = FileManager.default.url(
      forUbiquityContainerIdentifier: Self.containerIdentifier
    ) else {
      setCachedDocumentsURL(nil)
      return (nil, "unavailable")
    }

    let documentsURL = containerURL
      .appendingPathComponent("Documents", isDirectory: true)
      .standardizedFileURL
    do {
      if !FileManager.default.fileExists(atPath: documentsURL.path) {
        try FileManager.default.createDirectory(
          at: documentsURL,
          withIntermediateDirectories: true,
          attributes: nil
        )
      }
    } catch {
      setCachedDocumentsURL(nil)
      return (nil, "restricted")
    }

    setCachedDocumentsURL(documentsURL)
    DispatchQueue.main.async { [weak self] in
      self?.startMetadataQueryIfNeeded()
    }
    return (documentsURL, "available")
  }

  private func setCachedDocumentsURL(_ url: URL?) {
    stateLock.lock()
    cachedDocumentsURL = url
    stateLock.unlock()
  }

  private func getCachedDocumentsURL() -> URL? {
    stateLock.lock()
    let url = cachedDocumentsURL
    stateLock.unlock()
    return url
  }

  // MARK: - NSMetadataQuery live monitoring

  private func startMetadataQueryIfNeeded() {
    guard metadataQuery == nil else { return }
    let query = NSMetadataQuery()
    query.searchScopes = [NSMetadataQueryUbiquitousDocumentsScope]
    query.predicate = NSPredicate(format: "%K LIKE '*'", NSMetadataItemFSNameKey)

    let center = NotificationCenter.default
    center.addObserver(
      self,
      selector: #selector(handleMetadataQueryDidFinishGathering(_:)),
      name: NSNotification.Name.NSMetadataQueryDidFinishGathering,
      object: query
    )
    center.addObserver(
      self,
      selector: #selector(handleMetadataQueryDidUpdate(_:)),
      name: NSNotification.Name.NSMetadataQueryDidUpdate,
      object: query
    )

    metadataQuery = query
    query.start()
  }

  private func stopMetadataQuery() {
    guard let query = metadataQuery else { return }
    query.stop()
    let center = NotificationCenter.default
    center.removeObserver(
      self,
      name: NSNotification.Name.NSMetadataQueryDidFinishGathering,
      object: query
    )
    center.removeObserver(
      self,
      name: NSNotification.Name.NSMetadataQueryDidUpdate,
      object: query
    )
    metadataQuery = nil
  }

  @objc private func handleMetadataQueryDidFinishGathering(_ notification: Notification) {
    guard let query = notification.object as? NSMetadataQuery else { return }
    query.disableUpdates()
    defer { query.enableUpdates() }

    guard let items = query.results as? [NSMetadataItem], !items.isEmpty else { return }
    emitChangedPaths(from: items)
  }

  @objc private func handleMetadataQueryDidUpdate(_ notification: Notification) {
    guard let query = notification.object as? NSMetadataQuery else { return }
    query.disableUpdates()
    defer { query.enableUpdates() }

    var items: [NSMetadataItem] = []
    if let added = notification.userInfo?[NSMetadataQueryUpdateAddedItemsKey] as? [NSMetadataItem] {
      items.append(contentsOf: added)
    }
    if let changed = notification.userInfo?[NSMetadataQueryUpdateChangedItemsKey] as? [NSMetadataItem] {
      items.append(contentsOf: changed)
    }
    if let removed = notification.userInfo?[NSMetadataQueryUpdateRemovedItemsKey] as? [NSMetadataItem] {
      items.append(contentsOf: removed)
    }
    guard !items.isEmpty else { return }
    emitChangedPaths(from: items)
  }

  private func emitChangedPaths(from items: [NSMetadataItem]) {
    guard let documentsURL = getCachedDocumentsURL() else { return }
    var uniquePaths = Set<String>()
    for item in items {
      guard let itemURL = item.value(forAttribute: NSMetadataItemURLKey) as? URL else { continue }
      if (try? itemURL.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true {
        continue
      }
      let unwrapped = Self.unwrapICloudPlaceholder(filename: itemURL.lastPathComponent)
      let logicalURL = unwrapped.isPlaceholder
        ? itemURL.deletingLastPathComponent().appendingPathComponent(unwrapped.logicalName, isDirectory: false)
        : itemURL
      if let relative = Self.relativePath(of: logicalURL, under: documentsURL) {
        uniquePaths.insert(relative)
      }
    }
    let sortedPaths = uniquePaths.sorted()
    guard !sortedPaths.isEmpty else { return }

    let arguments: Payload = [
      "changedPaths": sortedPaths,
      "timestamp": Self.isoDate(Date()),
    ]
    channel?.invokeMethod("onICloudFilesChanged", arguments: arguments)
  }

  // MARK: - File listing

  private func listRemoteFiles() -> [Payload] {
    guard let documentsURL = resolveDocumentsURL().url else { return [] }
    let entries = enumerateRemoteFiles(under: documentsURL)
    return entries.keys.sorted().compactMap { key in
      guard let entry = entries[key] else { return nil }
      return [
        "relativePath": entry.relativePath,
        "modifiedAt": Self.isoDate(entry.modifiedAt),
        "sizeBytes": entry.sizeBytes,
        "downloadStatus": entry.downloadStatus,
      ]
    }
  }

  private func enumerateRemoteFiles(under documentsURL: URL) -> [String: RemoteFileEntry] {
    let keys: [URLResourceKey] = [
      .isDirectoryKey,
      .contentModificationDateKey,
      .fileSizeKey,
      .ubiquitousItemDownloadingStatusKey,
      .ubiquitousItemIsDownloadingKey,
    ]
    guard let enumerator = FileManager.default.enumerator(
      at: documentsURL,
      includingPropertiesForKeys: keys,
      options: []
    ) else {
      return [:]
    }

    var results: [String: RemoteFileEntry] = [:]
    while let itemURL = enumerator.nextObject() as? URL {
      guard let values = try? itemURL.resourceValues(forKeys: Set(keys)) else { continue }
      if values.isDirectory == true { continue }

      let rawName = itemURL.lastPathComponent
      let unwrapped = Self.unwrapICloudPlaceholder(filename: rawName)
      if !unwrapped.isPlaceholder && rawName.hasPrefix(".") {
        continue
      }

      let logicalURL = unwrapped.isPlaceholder
        ? itemURL.deletingLastPathComponent().appendingPathComponent(unwrapped.logicalName, isDirectory: false)
        : itemURL
      guard let relativePath = Self.relativePath(of: logicalURL, under: documentsURL) else {
        continue
      }

      let downloadStatus = Self.downloadStatusString(
        values: values,
        isPlaceholder: unwrapped.isPlaceholder
      )
      let entry = RemoteFileEntry(
        logicalURL: logicalURL,
        diskURL: itemURL,
        relativePath: relativePath,
        modifiedAt: values.contentModificationDate ?? Date(timeIntervalSince1970: 0),
        sizeBytes: values.fileSize ?? 0,
        downloadStatus: downloadStatus
      )

      if let existing = results[relativePath], existing.downloadStatus == "current" {
        continue
      }
      results[relativePath] = entry
    }
    return results
  }

  private func enumerateLocalFiles(under localRootURL: URL) -> [String: LocalFileEntry] {
    let keys: [URLResourceKey] = [
      .isDirectoryKey,
      .contentModificationDateKey,
      .fileSizeKey,
    ]
    guard let enumerator = FileManager.default.enumerator(
      at: localRootURL,
      includingPropertiesForKeys: keys,
      options: [.skipsHiddenFiles]
    ) else {
      return [:]
    }

    var results: [String: LocalFileEntry] = [:]
    while let itemURL = enumerator.nextObject() as? URL {
      guard let values = try? itemURL.resourceValues(forKeys: Set(keys)) else { continue }
      if values.isDirectory == true { continue }
      guard let relativePath = Self.relativePath(of: itemURL, under: localRootURL) else {
        continue
      }
      results[relativePath] = LocalFileEntry(
        url: itemURL,
        relativePath: relativePath,
        modifiedAt: values.contentModificationDate ?? Date(timeIntervalSince1970: 0),
        sizeBytes: values.fileSize ?? 0
      )
    }
    return results
  }

  // MARK: - Single-file operations

  private func uploadFile(localPath: String, relativePath: String) -> Payload {
    do {
      guard let cleanRelative = Self.sanitizeRelativePath(relativePath) else {
        throw SyncError.invalidPath(relativePath)
      }
      guard !localPath.isEmpty, FileManager.default.fileExists(atPath: localPath) else {
        throw SyncError.missingSourceFile(localPath)
      }
      guard let documentsURL = resolveDocumentsURL().url else {
        throw SyncError.containerUnavailable
      }

      let localURL = URL(fileURLWithPath: localPath)
      let data = try Data(contentsOf: localURL)
      let modDate = Self.modificationDate(of: localURL) ?? Date()
      let destinationURL = documentsURL.appendingPathComponent(cleanRelative, isDirectory: false)
      try coordinatedWrite(data: data, to: destinationURL, modifiedAt: modDate)

      return [
        "ok": true,
        "modifiedAt": Self.isoDate(modDate),
        "errorMessage": NSNull(),
      ]
    } catch {
      return [
        "ok": false,
        "modifiedAt": NSNull(),
        "errorMessage": error.localizedDescription,
      ]
    }
  }

  private func downloadFile(relativePath: String, localPath: String) -> Payload {
    do {
      guard let cleanRelative = Self.sanitizeRelativePath(relativePath) else {
        throw SyncError.invalidPath(relativePath)
      }
      guard !localPath.isEmpty else {
        throw SyncError.invalidPath(localPath)
      }
      guard let documentsURL = resolveDocumentsURL().url else {
        throw SyncError.containerUnavailable
      }

      let remoteURL = documentsURL.appendingPathComponent(cleanRelative, isDirectory: false)
      let placeholderURL = Self.placeholderURL(for: remoteURL)
      if !FileManager.default.fileExists(atPath: remoteURL.path)
        && !FileManager.default.fileExists(atPath: placeholderURL.path) {
        throw SyncError.missingSourceFile(cleanRelative)
      }

      if FileManager.default.fileExists(atPath: placeholderURL.path) {
        try? FileManager.default.startDownloadingUbiquitousItem(at: placeholderURL)
      } else {
        try? FileManager.default.startDownloadingUbiquitousItem(at: remoteURL)
      }

      let readResult = try coordinatedRead(from: remoteURL)
      let localURL = URL(fileURLWithPath: localPath)
      try writeLocalFile(data: readResult.data, to: localURL, modifiedAt: readResult.modifiedAt)

      return [
        "ok": true,
        "localPath": localURL.path,
        "errorMessage": NSNull(),
      ]
    } catch {
      return [
        "ok": false,
        "localPath": NSNull(),
        "errorMessage": error.localizedDescription,
      ]
    }
  }

  private func deleteFile(relativePath: String) -> Payload {
    do {
      guard let cleanRelative = Self.sanitizeRelativePath(relativePath) else {
        throw SyncError.invalidPath(relativePath)
      }
      guard let documentsURL = resolveDocumentsURL().url else {
        throw SyncError.containerUnavailable
      }

      let remoteURL = documentsURL.appendingPathComponent(cleanRelative, isDirectory: false)
      let placeholderURL = Self.placeholderURL(for: remoteURL)
      let targetURL: URL
      if FileManager.default.fileExists(atPath: remoteURL.path) {
        targetURL = remoteURL
      } else if FileManager.default.fileExists(atPath: placeholderURL.path) {
        targetURL = placeholderURL
      } else {
        return ["ok": true, "errorMessage": NSNull()]
      }

      try coordinatedDelete(at: targetURL)
      return ["ok": true, "errorMessage": NSNull()]
    } catch {
      return [
        "ok": false,
        "errorMessage": error.localizedDescription,
      ]
    }
  }

  // MARK: - Conflict-safe bidirectional sync

  private func syncNow(localRootPath: String) -> Payload {
    guard let documentsURL = resolveDocumentsURL().url else {
      return syncFailurePayload(message: SyncError.containerUnavailable.localizedDescription)
    }

    guard let localRootURL = resolveLocalRootURL(localRootPath) else {
      return syncFailurePayload(message: SyncError.missingLocalRoot.localizedDescription)
    }

    let localFiles = enumerateLocalFiles(under: localRootURL)
    let remoteFiles = enumerateRemoteFiles(under: documentsURL)
    let allPaths = Set(localFiles.keys).union(remoteFiles.keys).sorted()

    var uploadedCount = 0
    var downloadedCount = 0
    var conflictCount = 0
    var firstErrorMessage: String?

    for relativePath in allPaths {
      let localEntry = localFiles[relativePath]
      let remoteEntry = remoteFiles[relativePath]

      do {
        if let remote = remoteEntry {
          conflictCount += preserveSystemConflicts(
            at: remote.logicalURL,
            relativePath: relativePath,
            localRootURL: localRootURL,
            documentsURL: documentsURL
          )
        }

        switch (localEntry, remoteEntry) {
        case (let local?, nil):
          let data = try Data(contentsOf: local.url)
          let remoteURL = documentsURL.appendingPathComponent(relativePath, isDirectory: false)
          try coordinatedWrite(data: data, to: remoteURL, modifiedAt: local.modifiedAt)
          uploadedCount += 1

        case (nil, let remote?):
          let readResult = try readRemoteEntry(remote)
          let localURL = localRootURL.appendingPathComponent(relativePath, isDirectory: false)
          try writeLocalFile(data: readResult.data, to: localURL, modifiedAt: readResult.modifiedAt)
          downloadedCount += 1

        case (let local?, let remote?):
          let outcome = try reconcilePair(
            local: local,
            remote: remote,
            localRootURL: localRootURL,
            documentsURL: documentsURL
          )
          uploadedCount += outcome.uploaded
          downloadedCount += outcome.downloaded
          conflictCount += outcome.conflicts

        case (nil, nil):
          break
        }
      } catch {
        if firstErrorMessage == nil {
          firstErrorMessage = error.localizedDescription
        }
      }
    }

    return [
      "ok": firstErrorMessage == nil,
      "uploadedCount": uploadedCount,
      "downloadedCount": downloadedCount,
      "conflictCount": conflictCount,
      "syncedAt": Self.isoDate(Date()),
      "errorMessage": Self.orNull(firstErrorMessage),
    ]
  }

  private func reconcilePair(
    local: LocalFileEntry,
    remote: RemoteFileEntry,
    localRootURL: URL,
    documentsURL: URL
  ) throws -> (uploaded: Int, downloaded: Int, conflicts: Int) {
    let delta = local.modifiedAt.timeIntervalSince(remote.modifiedAt)

    if abs(delta) <= Self.conflictWindowSeconds {
      let localData = try Data(contentsOf: local.url)
      let remoteRead = try readRemoteEntry(remote)
      if localData == remoteRead.data {
        return (0, 0, 0)
      }

      let conflictRelPath = uniqueConflictRelativePath(
        for: local.relativePath,
        localRootURL: localRootURL,
        documentsURL: documentsURL
      )
      let conflictLocalURL = localRootURL.appendingPathComponent(conflictRelPath, isDirectory: false)
      let conflictRemoteURL = documentsURL.appendingPathComponent(conflictRelPath, isDirectory: false)

      if delta >= 0 {
        try writeLocalFile(data: remoteRead.data, to: conflictLocalURL, modifiedAt: remoteRead.modifiedAt)
        try coordinatedWrite(data: remoteRead.data, to: conflictRemoteURL, modifiedAt: remoteRead.modifiedAt)
        try coordinatedWrite(data: localData, to: remote.logicalURL, modifiedAt: local.modifiedAt)
        return (1, 0, 1)
      } else {
        try writeLocalFile(data: localData, to: conflictLocalURL, modifiedAt: local.modifiedAt)
        try coordinatedWrite(data: localData, to: conflictRemoteURL, modifiedAt: local.modifiedAt)
        try writeLocalFile(data: remoteRead.data, to: local.url, modifiedAt: remoteRead.modifiedAt)
        return (0, 1, 1)
      }
    }

    if delta > Self.conflictWindowSeconds {
      let localData = try Data(contentsOf: local.url)
      try coordinatedWrite(data: localData, to: remote.logicalURL, modifiedAt: local.modifiedAt)
      return (1, 0, 0)
    } else {
      let remoteRead = try readRemoteEntry(remote)
      try writeLocalFile(data: remoteRead.data, to: local.url, modifiedAt: remoteRead.modifiedAt)
      return (0, 1, 0)
    }
  }

  private func preserveSystemConflicts(
    at remoteURL: URL,
    relativePath: String,
    localRootURL: URL,
    documentsURL: URL
  ) -> Int {
    guard let conflicts = NSFileVersion.unresolvedConflictVersionsOfItem(at: remoteURL),
          !conflicts.isEmpty else {
      return 0
    }

    var preserved = 0
    for version in conflicts {
      guard let conflictData = try? Data(contentsOf: version.url) else {
        version.isResolved = true
        continue
      }
      let backupRelPath = uniqueConflictRelativePath(
        for: relativePath,
        localRootURL: localRootURL,
        documentsURL: documentsURL
      )
      let backupDate = version.modificationDate ?? Date()
      let backupLocalURL = localRootURL.appendingPathComponent(backupRelPath, isDirectory: false)
      let backupRemoteURL = documentsURL.appendingPathComponent(backupRelPath, isDirectory: false)
      try? writeLocalFile(data: conflictData, to: backupLocalURL, modifiedAt: backupDate)
      try? coordinatedWrite(data: conflictData, to: backupRemoteURL, modifiedAt: backupDate)
      version.isResolved = true
      preserved += 1
    }

    let coordinator = NSFileCoordinator(filePresenter: nil)
    var coordinatorError: NSError?
    coordinator.coordinate(writingItemAt: remoteURL, options: [], error: &coordinatorError) { url in
      try? NSFileVersion.removeOtherVersionsOfItem(at: url)
    }
    return preserved
  }

  private func uniqueConflictRelativePath(
    for relativePath: String,
    localRootURL: URL,
    documentsURL: URL
  ) -> String {
    let baseConflict = Self.conflictRelativePath(for: relativePath, suffix: nil)
    let localCandidate = localRootURL.appendingPathComponent(baseConflict, isDirectory: false)
    let remoteCandidate = documentsURL.appendingPathComponent(baseConflict, isDirectory: false)
    if !FileManager.default.fileExists(atPath: localCandidate.path)
      && !FileManager.default.fileExists(atPath: remoteCandidate.path) {
      return baseConflict
    }

    let stamp = Self.compactUtcTimestamp(Date())
    return Self.conflictRelativePath(for: relativePath, suffix: stamp)
  }

  private func readRemoteEntry(_ entry: RemoteFileEntry) throws -> (data: Data, modifiedAt: Date) {
    if entry.downloadStatus != "current" {
      try? FileManager.default.startDownloadingUbiquitousItem(at: entry.diskURL)
    }
    return try coordinatedRead(from: entry.logicalURL)
  }

  private func resolveLocalRootURL(_ localRootPath: String) -> URL? {
    let targetURL: URL
    if !localRootPath.isEmpty {
      targetURL = URL(fileURLWithPath: localRootPath, isDirectory: true).standardizedFileURL
    } else if let fallback = FileManager.default.urls(
      for: .documentDirectory,
      in: .userDomainMask
    ).first {
      targetURL = fallback.standardizedFileURL
    } else {
      return nil
    }

    if !FileManager.default.fileExists(atPath: targetURL.path) {
      do {
        try FileManager.default.createDirectory(
          at: targetURL,
          withIntermediateDirectories: true,
          attributes: nil
        )
      } catch {
        return nil
      }
    }
    return targetURL
  }

  private func syncFailurePayload(message: String) -> Payload {
    return [
      "ok": false,
      "uploadedCount": 0,
      "downloadedCount": 0,
      "conflictCount": 0,
      "syncedAt": Self.isoDate(Date()),
      "errorMessage": message,
    ]
  }

  // MARK: - Coordinated file I/O

  private func coordinatedWrite(data: Data, to destinationURL: URL, modifiedAt: Date) throws {
    let parentDir = destinationURL.deletingLastPathComponent()
    if !FileManager.default.fileExists(atPath: parentDir.path) {
      try FileManager.default.createDirectory(
        at: parentDir,
        withIntermediateDirectories: true,
        attributes: nil
      )
    }

    let coordinator = NSFileCoordinator(filePresenter: nil)
    var coordinatorError: NSError?
    var writeError: Error?

    coordinator.coordinate(
      writingItemAt: destinationURL,
      options: .forReplacing,
      error: &coordinatorError
    ) { coordinatedURL in
      do {
        try data.write(to: coordinatedURL, options: .atomic)
        try? FileManager.default.setAttributes(
          [.modificationDate: modifiedAt],
          ofItemAtPath: coordinatedURL.path
        )
      } catch {
        writeError = error
      }
    }

    if let error = coordinatorError ?? writeError {
      throw error
    }
  }

  private func coordinatedRead(from sourceURL: URL) throws -> (data: Data, modifiedAt: Date) {
    let coordinator = NSFileCoordinator(filePresenter: nil)
    var coordinatorError: NSError?
    var readError: Error?
    var resultData: Data?
    var resultDate: Date?

    coordinator.coordinate(
      readingItemAt: sourceURL,
      options: [],
      error: &coordinatorError
    ) { coordinatedURL in
      do {
        resultData = try Data(contentsOf: coordinatedURL)
        resultDate = Self.modificationDate(of: coordinatedURL) ?? Date()
      } catch {
        readError = error
      }
    }

    if let error = coordinatorError ?? readError {
      throw error
    }
    guard let data = resultData else {
      throw SyncError.missingSourceFile(sourceURL.lastPathComponent)
    }
    return (data, resultDate ?? Date())
  }

  private func coordinatedDelete(at targetURL: URL) throws {
    let coordinator = NSFileCoordinator(filePresenter: nil)
    var coordinatorError: NSError?
    var deleteError: Error?

    coordinator.coordinate(
      writingItemAt: targetURL,
      options: .forDeleting,
      error: &coordinatorError
    ) { coordinatedURL in
      do {
        if FileManager.default.fileExists(atPath: coordinatedURL.path) {
          try FileManager.default.removeItem(at: coordinatedURL)
        }
      } catch {
        deleteError = error
      }
    }

    if let error = coordinatorError ?? deleteError {
      throw error
    }
  }

  private func writeLocalFile(data: Data, to localURL: URL, modifiedAt: Date) throws {
    let parentDir = localURL.deletingLastPathComponent()
    if !FileManager.default.fileExists(atPath: parentDir.path) {
      try FileManager.default.createDirectory(
        at: parentDir,
        withIntermediateDirectories: true,
        attributes: nil
      )
    }
    try data.write(to: localURL, options: .atomic)
    try? FileManager.default.setAttributes(
      [.modificationDate: modifiedAt],
      ofItemAtPath: localURL.path
    )
  }

  // MARK: - Path & formatting helpers

  private static func sanitizeRelativePath(_ rawPath: String) -> String? {
    let normalized = rawPath
      .replacingOccurrences(of: "\\", with: "/")
      .trimmingCharacters(in: CharacterSet(charactersIn: "/ "))
    guard !normalized.isEmpty else { return nil }
    let components = normalized.split(separator: "/").map(String.init)
    guard !components.isEmpty else { return nil }
    for component in components {
      if component.isEmpty || component == "." || component == ".." {
        return nil
      }
    }
    return components.joined(separator: "/")
  }

  private static func relativePath(of fileURL: URL, under rootURL: URL) -> String? {
    let rootPath = rootURL.resolvingSymlinksInPath().standardizedFileURL.path
    let filePath = fileURL.resolvingSymlinksInPath().standardizedFileURL.path
    let prefix = rootPath.hasSuffix("/") ? rootPath : rootPath + "/"
    guard filePath.hasPrefix(prefix) else { return nil }
    let relative = String(filePath.dropFirst(prefix.count))
    return relative.isEmpty ? nil : relative
  }

  private static func unwrapICloudPlaceholder(
    filename: String
  ) -> (logicalName: String, isPlaceholder: Bool) {
    guard filename.hasPrefix("."), filename.hasSuffix(".icloud"), filename.count > 8 else {
      return (filename, false)
    }
    let stripped = String(filename.dropFirst().dropLast(7))
    return (stripped, true)
  }

  private static func placeholderURL(for logicalURL: URL) -> URL {
    let parent = logicalURL.deletingLastPathComponent()
    let hiddenName = ".\(logicalURL.lastPathComponent).icloud"
    return parent.appendingPathComponent(hiddenName, isDirectory: false)
  }

  private static func conflictRelativePath(for relativePath: String, suffix: String?) -> String {
    let nsPath = relativePath as NSString
    let dir = nsPath.deletingLastPathComponent
    let fileName = nsPath.lastPathComponent as NSString
    let ext = fileName.pathExtension
    let stem = fileName.deletingPathExtension
    let tag = suffix.map { "_conflict_\($0)" } ?? "_conflict"
    let conflictFileName = ext.isEmpty ? "\(stem)\(tag)" : "\(stem)\(tag).\(ext)"
    return dir.isEmpty ? conflictFileName : (dir as NSString).appendingPathComponent(conflictFileName)
  }

  private static func downloadStatusString(
    values: URLResourceValues,
    isPlaceholder: Bool
  ) -> String {
    if values.ubiquitousItemIsDownloading == true {
      return "downloading"
    }
    if isPlaceholder {
      return "notDownloaded"
    }
    if let status = values.ubiquitousItemDownloadingStatus {
      switch status {
      case .current:
        return "current"
      case .notDownloaded:
        return "notDownloaded"
      case .downloaded:
        return "current"
      default:
        return "notDownloaded"
      }
    }
    return "current"
  }

  private static func modificationDate(of url: URL) -> Date? {
    let values = try? url.resourceValues(forKeys: [.contentModificationDateKey])
    return values?.contentModificationDate
  }

  private static func isoDate(_ date: Date) -> String {
    isoLock.lock()
    defer { isoLock.unlock() }
    return isoFormatter.string(from: date)
  }

  private static func compactUtcTimestamp(_ date: Date) -> String {
    isoLock.lock()
    defer { isoLock.unlock() }
    return compactTimestampFormatter.string(from: date)
  }

  private static func orNull(_ value: Any?) -> Any {
    guard let value = value else { return NSNull() }
    return value
  }
}
