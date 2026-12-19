/// 🤖 Generated wholely or partially with Google Antigravity (storekit-dart-bridge agent)
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/prefs/stow_helpers.dart';
import 'package:stow_plain/stow_plain.dart';

/// Lifecycle state of personal iCloud Drive synchronization.
enum ICloudSyncStatus {
  /// Device is non-Apple, native plugin unavailable, or iCloud signed out.
  unavailable,

  /// iCloud Drive is available on this device, but sync is turned off.
  disabled,

  /// iCloud sync is enabled and waiting for changes or the next sync.
  idle,

  /// Synchronization with iCloud Drive is currently running.
  syncing,

  /// Last synchronization completed cleanly.
  synced,

  /// Most recent synchronization attempt failed; [ICloudSyncSnapshot.errorMessage]
  /// contains calm user-facing context.
  error,
}

/// Apple account / container availability reported by `ICloudSyncManager.swift`.
enum ICloudAccountStatus {
  available('available'),
  signedOut('signed_out'),
  restricted('restricted'),
  unavailable('unavailable');

  const ICloudAccountStatus(this.wireValue);

  /// Canonical string received over the `com.opennote.app/icloud_sync` channel.
  final String wireValue;

  /// Parses [ICloudAccountStatus] from native wire representation.
  static ICloudAccountStatus fromWire(String? value) {
    for (final status in values) {
      if (status.wireValue == value) return status;
    }
    return ICloudAccountStatus.unavailable;
  }
}

/// Download state of an individual file inside the user's iCloud container.
enum ICloudDownloadStatus {
  current('current'),
  notDownloaded('notDownloaded'),
  downloading('downloading');

  const ICloudDownloadStatus(this.wireValue);

  /// Canonical string received over `listRemoteFiles`.
  final String wireValue;

  /// Parses [ICloudDownloadStatus] from native wire representation.
  static ICloudDownloadStatus fromWire(String? value) {
    for (final status in values) {
      if (status.wireValue == value) return status;
    }
    return ICloudDownloadStatus.notDownloaded;
  }
}

/// Immutable status snapshot exposed by [ICloudSyncService].
@immutable
class ICloudSyncSnapshot {
  const ICloudSyncSnapshot({
    required this.status,
    required this.isEnabled,
    this.accountStatus = ICloudAccountStatus.unavailable,
    this.containerPath,
    this.lastSyncedAt,
    this.syncedFileCount = 0,
    this.lastConflictCount = 0,
    this.errorMessage,
  });

  /// High-level sync state for Settings cards and Home status pills.
  final ICloudSyncStatus status;

  /// Whether the user opted into iCloud Drive sync (`icloudSyncEnabled` stow).
  final bool isEnabled;

  /// Underlying Apple iCloud account status.
  final ICloudAccountStatus accountStatus;

  /// Resolved native ubiquity container URL path, when available.
  final String? containerPath;

  /// UTC timestamp of the most recent completed sync, if any.
  final DateTime? lastSyncedAt;

  /// Number of tracked files in the user's iCloud Documents container.
  final int syncedFileCount;

  /// Number of files saved as conflict backups during the most recent sync.
  final int lastConflictCount;

  /// Reassuring error description when [status] is [ICloudSyncStatus.error].
  final String? errorMessage;

  /// Convenience getter for when [status] is [ICloudSyncStatus.syncing].
  bool get isSyncing => status == ICloudSyncStatus.syncing;

  /// Convenience getter for when the user needs to sign in to iCloud.
  bool get needsICloudSignIn => accountStatus == ICloudAccountStatus.signedOut;

  /// Returns a copy with selectively updated fields.
  ICloudSyncSnapshot copyWith({
    ICloudSyncStatus? status,
    bool? isEnabled,
    ICloudAccountStatus? accountStatus,
    String? containerPath,
    bool clearContainerPath = false,
    DateTime? lastSyncedAt,
    int? syncedFileCount,
    int? lastConflictCount,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ICloudSyncSnapshot(
      status: status ?? this.status,
      isEnabled: isEnabled ?? this.isEnabled,
      accountStatus: accountStatus ?? this.accountStatus,
      containerPath: clearContainerPath
          ? null
          : (containerPath ?? this.containerPath),
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      syncedFileCount: syncedFileCount ?? this.syncedFileCount,
      lastConflictCount: lastConflictCount ?? this.lastConflictCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ICloudSyncSnapshot &&
        other.status == status &&
        other.isEnabled == isEnabled &&
        other.accountStatus == accountStatus &&
        other.containerPath == containerPath &&
        other.lastSyncedAt == lastSyncedAt &&
        other.syncedFileCount == syncedFileCount &&
        other.lastConflictCount == lastConflictCount &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(
    status,
    isEnabled,
    accountStatus,
    containerPath,
    lastSyncedAt,
    syncedFileCount,
    lastConflictCount,
    errorMessage,
  );
}

/// Result returned by `isAvailable` over the iCloud channel.
@immutable
class ICloudAvailability {
  const ICloudAvailability({
    required this.available,
    required this.accountStatus,
    this.containerPath,
  });

  /// Unavailable fallback used off-Apple or when native plugin is missing.
  const ICloudAvailability.unavailable([
    this.accountStatus = ICloudAccountStatus.unavailable,
  ]) : available = false,
       containerPath = null;

  /// Parses an `isAvailable` channel payload.
  factory ICloudAvailability.fromMap(Map<Object?, Object?> map) {
    final available = map['available'] as bool? ?? false;
    final rawStatus = map['accountStatus'] as String?;
    final accountStatus = rawStatus != null
        ? ICloudAccountStatus.fromWire(rawStatus)
        : (available
              ? ICloudAccountStatus.available
              : ICloudAccountStatus.unavailable);
    return ICloudAvailability(
      available: available,
      accountStatus: accountStatus,
      containerPath: map['containerPath'] as String?,
    );
  }

  /// Whether the ubiquity container is signed in and ready.
  final bool available;

  /// Detailed Apple account status (`available`, `signed_out`, `restricted`, `unavailable`).
  final ICloudAccountStatus accountStatus;

  /// Local filesystem path to the ubiquity container, if available.
  final String? containerPath;
}

/// Metadata for a remote note or asset stored in iCloud Drive.
@immutable
class ICloudRemoteFile {
  const ICloudRemoteFile({
    required this.relativePath,
    required this.modifiedAt,
    required this.sizeBytes,
    required this.downloadStatus,
  });

  /// Parses a single entry returned by `listRemoteFiles`.
  factory ICloudRemoteFile.fromMap(Map<Object?, Object?> map) {
    return ICloudRemoteFile(
      relativePath: map['relativePath'] as String? ?? '',
      modifiedAt: _parseIsoDate(map['modifiedAt']) ?? DateTime.utc(1970),
      sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
      downloadStatus: ICloudDownloadStatus.fromWire(
        map['downloadStatus'] as String?,
      ),
    );
  }

  /// Path relative to Opennote's iCloud Documents directory.
  final String relativePath;

  /// UTC modification timestamp reported by iCloud.
  final DateTime modifiedAt;

  /// File size in bytes.
  final int sizeBytes;

  /// Whether the file is downloaded locally or needs eviction download.
  final ICloudDownloadStatus downloadStatus;
}

/// Outcome of a full `syncNow` reconciliation pass.
@immutable
class ICloudSyncResult {
  const ICloudSyncResult({
    required this.ok,
    this.uploadedCount = 0,
    this.downloadedCount = 0,
    this.conflictCount = 0,
    this.syncedAt,
    this.errorMessage,
  });

  /// Parses a native `syncNow` payload.
  factory ICloudSyncResult.fromMap(Map<Object?, Object?> map) {
    return ICloudSyncResult(
      ok: map['ok'] as bool? ?? false,
      uploadedCount: (map['uploadedCount'] as num?)?.toInt() ?? 0,
      downloadedCount: (map['downloadedCount'] as num?)?.toInt() ?? 0,
      conflictCount: (map['conflictCount'] as num?)?.toInt() ?? 0,
      syncedAt: _parseIsoDate(map['syncedAt']),
      errorMessage: map['errorMessage'] as String?,
    );
  }

  /// Whether the sync completed without errors.
  final bool ok;

  /// Number of local notes uploaded to iCloud Drive.
  final int uploadedCount;

  /// Number of remote notes downloaded from iCloud Drive.
  final int downloadedCount;

  /// Number of near-simultaneous edits preserved as `*_conflict.sbn2` backups.
  final int conflictCount;

  /// UTC completion timestamp reported by the native manager.
  final DateTime? syncedAt;

  /// Calm error explanation if [ok] is false.
  final String? errorMessage;
}

/// Outcome of a single-file `uploadFile`, `downloadFile`, or `deleteFile` call.
@immutable
class ICloudFileOpResult {
  const ICloudFileOpResult({
    required this.ok,
    this.modifiedAt,
    this.localPath,
    this.errorMessage,
  });

  /// Parses a native file operation map.
  factory ICloudFileOpResult.fromMap(Map<Object?, Object?> map) {
    return ICloudFileOpResult(
      ok: map['ok'] as bool? ?? false,
      modifiedAt: _parseIsoDate(map['modifiedAt']),
      localPath: map['localPath'] as String?,
      errorMessage: map['errorMessage'] as String?,
    );
  }

  /// Whether the operation succeeded.
  final bool ok;

  /// Updated UTC modification timestamp when returned by `uploadFile`.
  final DateTime? modifiedAt;

  /// Destination path when returned by `downloadFile`.
  final String? localPath;

  /// Calm error message when [ok] is false.
  final String? errorMessage;
}

/// Push event emitted when native `NSMetadataQuery` observes iCloud updates.
@immutable
class ICloudFilesChangedEvent {
  const ICloudFilesChangedEvent({
    required this.changedPaths,
    required this.timestamp,
  });

  /// Parses an `onICloudFilesChanged` payload.
  factory ICloudFilesChangedEvent.fromMap(Map<Object?, Object?> map) {
    final rawPaths = map['changedPaths'];
    final paths = rawPaths is List
        ? rawPaths.whereType<String>().toList(growable: false)
        : const <String>[];
    return ICloudFilesChangedEvent(
      changedPaths: paths,
      timestamp: _parseIsoDate(map['timestamp']) ?? DateTime.now().toUtc(),
    );
  }

  /// Relative paths that changed remotely in iCloud Drive.
  final List<String> changedPaths;

  /// UTC timestamp when the change notification was emitted.
  final DateTime timestamp;
}

/// Dart-side iCloud Drive sync controller bridging `com.opennote.app/icloud_sync`
/// to Settings, Home status pills, and note save hooks.
class ICloudSyncService extends ValueNotifier<ICloudSyncSnapshot> {
  ICloudSyncService({
    MethodChannel? channel,
    PlainStow<bool>? enabledStow,
    bool? isApplePlatform,
    String? Function()? localRootPathProvider,
    DateTime Function()? clock,
    bool registerMethodCallHandler = true,
  }) : _channel = channel ?? const MethodChannel(channelName),
       _enabledStow = enabledStow ?? _createEnabledStow(),
       _isApplePlatform = isApplePlatform ?? _defaultIsApplePlatform(),
       _localRootPathProvider =
           localRootPathProvider ?? _defaultLocalRootPathProvider,
       _clock = clock ?? _utcNow,
       super(
         _initialSnapshot(
           isApplePlatform: isApplePlatform ?? _defaultIsApplePlatform(),
           isEnabled: (enabledStow ?? _createEnabledStow()).value,
         ),
       ) {
    // Re-sync initial snapshot against the actual stow we retained above when
    // no custom stow was passed.
    value = _initialSnapshot(
      isApplePlatform: _isApplePlatform,
      isEnabled: _enabledStow.value,
    );
    if (registerMethodCallHandler && _isApplePlatform) {
      _channel.setMethodCallHandler(_handleNativeCall);
    }
  }

  /// Canonical MethodChannel bound by `ICloudSyncManager.swift`.
  static const channelName = 'com.opennote.app/icloud_sync';

  /// Canonical Apple ubiquity container identifier.
  static const containerId = 'iCloud.com.opennote.app';

  static final PlainStow<bool> _sharedEnabledStow = _createEnabledStow();

  static ICloudSyncService? _instance;

  /// Shared application-wide [ICloudSyncService] singleton.
  static ICloudSyncService get instance =>
      _instance ??= ICloudSyncService(enabledStow: _sharedEnabledStow);

  /// Replaces [instance] during widget or unit tests.
  @visibleForTesting
  static void setInstanceForTesting(ICloudSyncService service) {
    _instance = service;
  }

  /// Resets [instance] so tests start cleanly.
  @visibleForTesting
  static void resetInstanceForTesting() {
    _instance = null;
  }

  static PlainStow<bool> _createEnabledStow() => PlainStow<bool>(
    'icloudSyncEnabled',
    false,
    volatile: StowIsolate.isVolatile,
  );

  final MethodChannel _channel;
  final PlainStow<bool> _enabledStow;
  final bool _isApplePlatform;
  final String? Function() _localRootPathProvider;
  final DateTime Function() _clock;

  final _remoteChangesController =
      StreamController<ICloudFilesChangedEvent>.broadcast();

  var _disposed = false;
  var _isSyncing = false;
  void Function(ICloudFilesChangedEvent event)? _remoteChangeListener;

  /// Persistent preference backing whether iCloud Drive sync is turned on.
  PlainStow<bool> get enabledStow => _enabledStow;

  /// Convenience alias for `value.isEnabled`.
  bool get isEnabled => value.isEnabled;

  /// Whether this runtime targets iOS or macOS.
  bool get isSupportedPlatform => _isApplePlatform;

  /// Broadcast stream of remote file change notifications pushed by native
  /// `NSMetadataQuery` (`onICloudFilesChanged`).
  Stream<ICloudFilesChangedEvent> get remoteChanges =>
      _remoteChangesController.stream;

  /// Registers a direct callback invoked whenever native pushes
  /// `onICloudFilesChanged`.
  void setRemoteChangeListener(
    void Function(ICloudFilesChangedEvent event)? listener,
  ) {
    _remoteChangeListener = listener;
  }

  /// Loads the `icloudSyncEnabled` stow and queries native availability.
  Future<void> initialize() async {
    if (!_enabledStow.volatile && !_enabledStow.loaded) {
      await _enabledStow.waitUntilRead();
    }
    if (_disposed) return;
    await checkAvailability();
  }

  /// Queries whether iCloud Drive is signed in and accessible on this device.
  Future<ICloudAvailability> checkAvailability() async {
    if (!_isApplePlatform) {
      _setSnapshot(
        value.copyWith(
          status: ICloudSyncStatus.unavailable,
          isEnabled: false,
          accountStatus: ICloudAccountStatus.unavailable,
          clearContainerPath: true,
          clearError: true,
        ),
      );
      return const ICloudAvailability.unavailable();
    }

    try {
      final response = await _channel.invokeMethod<Map<Object?, Object?>>(
        'isAvailable',
      );
      if (_disposed) return const ICloudAvailability.unavailable();
      if (response == null) {
        _setUnavailable(ICloudAccountStatus.unavailable);
        return const ICloudAvailability.unavailable();
      }
      final availability = ICloudAvailability.fromMap(response);
      if (!availability.available) {
        _setSnapshot(
          value.copyWith(
            status: ICloudSyncStatus.unavailable,
            isEnabled: _enabledStow.value,
            accountStatus: availability.accountStatus,
            containerPath: availability.containerPath,
            clearContainerPath: availability.containerPath == null,
            clearError: true,
          ),
        );
        return availability;
      }

      final enabled = _enabledStow.value;
      final nextStatus = enabled
          ? (value.status == ICloudSyncStatus.synced
                ? ICloudSyncStatus.synced
                : ICloudSyncStatus.idle)
          : ICloudSyncStatus.disabled;
      _setSnapshot(
        value.copyWith(
          status: nextStatus,
          isEnabled: enabled,
          accountStatus: availability.accountStatus,
          containerPath: availability.containerPath,
          clearError: true,
        ),
      );
      return availability;
    } on MissingPluginException {
      _setUnavailable(ICloudAccountStatus.unavailable);
      return const ICloudAvailability.unavailable();
    } on PlatformException catch (error) {
      _setSnapshot(
        value.copyWith(
          status: ICloudSyncStatus.error,
          errorMessage: error.message ?? 'Could not check iCloud Drive status.',
        ),
      );
      return const ICloudAvailability.unavailable();
    }
  }

  /// Enables or disables iCloud Drive sync and updates [enabledStow].
  ///
  /// Returns `false` if enabling was requested while iCloud Drive is unavailable
  /// or signed out.
  Future<bool> setEnabled(bool enabled, {bool syncImmediately = false}) async {
    if (!_isApplePlatform) {
      _enabledStow.value = false;
      _setUnavailable(ICloudAccountStatus.unavailable, clearEnabled: true);
      return false;
    }

    if (!enabled) {
      _enabledStow.value = false;
      final nextStatus = value.accountStatus == ICloudAccountStatus.available
          ? ICloudSyncStatus.disabled
          : ICloudSyncStatus.unavailable;
      _setSnapshot(
        value.copyWith(status: nextStatus, isEnabled: false, clearError: true),
      );
      return true;
    }

    final availability = await checkAvailability();
    if (_disposed) return false;
    if (!availability.available) {
      _enabledStow.value = false;
      _setSnapshot(
        value.copyWith(
          status: ICloudSyncStatus.unavailable,
          isEnabled: false,
          accountStatus: availability.accountStatus,
          clearError: true,
        ),
      );
      return false;
    }

    _enabledStow.value = true;
    _setSnapshot(
      value.copyWith(
        status: ICloudSyncStatus.idle,
        isEnabled: true,
        accountStatus: availability.accountStatus,
        containerPath: availability.containerPath,
        clearError: true,
      ),
    );
    if (syncImmediately) {
      final result = await syncNow();
      return result.ok;
    }
    return true;
  }

  /// Runs a full bidirectional reconciliation pass between [localRootPath]
  /// (defaulting to [FileManager.documentsDirectory]) and iCloud Drive.
  Future<ICloudSyncResult> syncNow({String? localRootPath}) async {
    if (!_isApplePlatform) {
      return const ICloudSyncResult(
        ok: false,
        errorMessage: 'iCloud Drive is only available on Apple devices.',
      );
    }
    if (!_enabledStow.value) {
      return const ICloudSyncResult(
        ok: false,
        errorMessage: 'iCloud Drive sync is turned off.',
      );
    }
    if (_isSyncing) {
      return const ICloudSyncResult(
        ok: false,
        errorMessage: 'Sync is already in progress.',
      );
    }

    _isSyncing = true;
    _setSnapshot(
      value.copyWith(status: ICloudSyncStatus.syncing, clearError: true),
    );

    try {
      final resolvedRoot = localRootPath ?? _localRootPathProvider() ?? '';
      final response = await _channel.invokeMethod<Map<Object?, Object?>>(
        'syncNow',
        {'localRootPath': resolvedRoot},
      );
      if (_disposed) return const ICloudSyncResult(ok: false);
      if (response == null) {
        _setError('Could not complete iCloud Drive sync.');
        return const ICloudSyncResult(
          ok: false,
          errorMessage: 'Could not complete iCloud Drive sync.',
        );
      }

      final result = ICloudSyncResult.fromMap(response);
      if (!result.ok) {
        final message =
            result.errorMessage ?? 'Could not complete iCloud Drive sync.';
        _setError(message);
        return result;
      }

      final remoteCount = await _resolveSyncedFileCount(
        fallbackCount: result.uploadedCount + result.downloadedCount,
      );
      _setSnapshot(
        value.copyWith(
          status: ICloudSyncStatus.synced,
          isEnabled: true,
          accountStatus: ICloudAccountStatus.available,
          lastSyncedAt: result.syncedAt ?? _clock().toUtc(),
          syncedFileCount: remoteCount ?? value.syncedFileCount,
          lastConflictCount: result.conflictCount,
          clearError: true,
        ),
      );
      return result;
    } on MissingPluginException {
      _setUnavailable(ICloudAccountStatus.unavailable);
      return const ICloudSyncResult(
        ok: false,
        errorMessage: 'iCloud Drive is unavailable on this platform.',
      );
    } on PlatformException catch (error) {
      final message = error.message ?? 'Could not sync with iCloud Drive.';
      _setError(message);
      return ICloudSyncResult(ok: false, errorMessage: message);
    } finally {
      _isSyncing = false;
    }
  }

  /// Uploads a local note file at [localPath] to [relativePath] in iCloud Drive.
  Future<ICloudFileOpResult> uploadNote(
    String localPath,
    String relativePath,
  ) async {
    if (!_isApplePlatform || !_enabledStow.value) {
      return const ICloudFileOpResult(ok: false);
    }
    try {
      final response = await _channel.invokeMethod<Map<Object?, Object?>>(
        'uploadFile',
        {'localPath': localPath, 'relativePath': relativePath},
      );
      if (response == null) return const ICloudFileOpResult(ok: false);
      final result = ICloudFileOpResult.fromMap(response);
      if (result.ok) {
        _setSnapshot(
          value.copyWith(
            status: ICloudSyncStatus.synced,
            lastSyncedAt: result.modifiedAt ?? _clock().toUtc(),
            clearError: true,
          ),
        );
      } else if (result.errorMessage != null) {
        _setError(result.errorMessage!);
      }
      return result;
    } on MissingPluginException {
      return const ICloudFileOpResult(ok: false);
    } on PlatformException catch (error) {
      final message = error.message ?? 'Could not upload note to iCloud Drive.';
      _setError(message);
      return ICloudFileOpResult(ok: false, errorMessage: message);
    }
  }

  /// Downloads [relativePath] from iCloud Drive to [localPath].
  Future<ICloudFileOpResult> downloadFile(
    String relativePath,
    String localPath,
  ) async {
    if (!_isApplePlatform || !_enabledStow.value) {
      return const ICloudFileOpResult(ok: false);
    }
    try {
      final response = await _channel.invokeMethod<Map<Object?, Object?>>(
        'downloadFile',
        {'relativePath': relativePath, 'localPath': localPath},
      );
      if (response == null) return const ICloudFileOpResult(ok: false);
      return ICloudFileOpResult.fromMap(response);
    } on MissingPluginException {
      return const ICloudFileOpResult(ok: false);
    } on PlatformException catch (error) {
      return ICloudFileOpResult(ok: false, errorMessage: error.message);
    }
  }

  /// Deletes [relativePath] from the user's iCloud Drive container.
  Future<ICloudFileOpResult> deleteFile(String relativePath) async {
    if (!_isApplePlatform || !_enabledStow.value) {
      return const ICloudFileOpResult(ok: false);
    }
    try {
      final response = await _channel.invokeMethod<Map<Object?, Object?>>(
        'deleteFile',
        {'relativePath': relativePath},
      );
      if (response == null) return const ICloudFileOpResult(ok: false);
      return ICloudFileOpResult.fromMap(response);
    } on MissingPluginException {
      return const ICloudFileOpResult(ok: false);
    } on PlatformException catch (error) {
      return ICloudFileOpResult(ok: false, errorMessage: error.message);
    }
  }

  /// Lists all files currently visible in the user's iCloud Documents folder.
  Future<List<ICloudRemoteFile>> listRemoteFiles() async {
    if (!_isApplePlatform) return const [];
    try {
      final response = await _channel.invokeMethod<List<Object?>>(
        'listRemoteFiles',
      );
      if (response == null) return const [];
      return response
          .whereType<Map<Object?, Object?>>()
          .map(ICloudRemoteFile.fromMap)
          .toList(growable: false);
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  Future<int?> _resolveSyncedFileCount({required int fallbackCount}) async {
    try {
      final response = await _channel.invokeMethod<List<Object?>>(
        'listRemoteFiles',
      );
      if (response != null) {
        return response.whereType<Map<Object?, Object?>>().length;
      }
    } on MissingPluginException {
      return fallbackCount > 0 ? fallbackCount : null;
    } on PlatformException {
      return fallbackCount > 0 ? fallbackCount : null;
    }
    return fallbackCount > 0 ? fallbackCount : null;
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    if (_disposed || call.method != 'onICloudFilesChanged') return;
    final args = call.arguments;
    if (args is! Map<Object?, Object?>) return;
    final event = ICloudFilesChangedEvent.fromMap(args);
    if (!_remoteChangesController.isClosed) {
      _remoteChangesController.add(event);
    }
    _remoteChangeListener?.call(event);
  }

  void _setUnavailable(
    ICloudAccountStatus accountStatus, {
    bool clearEnabled = false,
  }) {
    _setSnapshot(
      value.copyWith(
        status: ICloudSyncStatus.unavailable,
        isEnabled: clearEnabled ? false : value.isEnabled,
        accountStatus: accountStatus,
        clearContainerPath: true,
        clearError: true,
      ),
    );
  }

  void _setError(String message) {
    _setSnapshot(
      value.copyWith(status: ICloudSyncStatus.error, errorMessage: message),
    );
  }

  void _setSnapshot(ICloudSyncSnapshot next) {
    if (_disposed) return;
    value = next;
  }

  @override
  void dispose() {
    _disposed = true;
    _remoteChangeListener = null;
    if (_isApplePlatform) {
      _channel.setMethodCallHandler(null);
    }
    unawaited(_remoteChangesController.close());
    super.dispose();
  }

  static ICloudSyncSnapshot _initialSnapshot({
    required bool isApplePlatform,
    required bool isEnabled,
  }) {
    if (!isApplePlatform) {
      return const ICloudSyncSnapshot(
        status: ICloudSyncStatus.unavailable,
        isEnabled: false,
      );
    }
    return ICloudSyncSnapshot(
      status: isEnabled ? ICloudSyncStatus.idle : ICloudSyncStatus.disabled,
      isEnabled: isEnabled,
      accountStatus: isEnabled
          ? ICloudAccountStatus.available
          : ICloudAccountStatus.unavailable,
    );
  }

  static bool _defaultIsApplePlatform() =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  static String? _defaultLocalRootPathProvider() {
    try {
      return FileManager.documentsDirectory;
    } on Error {
      return null;
    }
  }
}

DateTime _utcNow() => DateTime.now().toUtc();

DateTime? _parseIsoDate(Object? value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value)?.toUtc();
  }
  return null;
}
