// 🤖 Generated wholely or partially with Claude Opus 4.5; Google Antigravity
import Flutter
import StoreKit
import UIKit

/// Native StoreKit 2 bridge serving the `com.opennote.app/storekit` MethodChannel.
///
/// Dart -> native: `queryProducts`, `purchase`, `restorePurchases`,
/// `getActiveEntitlements`, `showManageSubscriptions`,
/// `presentOfferCodeRedeemSheet`, `requestAppReview`, `canMakePayments`.
/// Native -> Dart: `onEntitlementsChanged` (full snapshot) and
/// `onTransactionUpdated` (single purchase-shaped transaction).
///
/// The legacy `com.opennote.app/monetization` channel is also served with the
/// `StoreKitPlayBillingBridge` method names so both Dart gateways work on iOS.
@available(iOS 15.0, *)
final class StoreKitManager {
  static let channelName = "com.opennote.app/storekit"
  static let legacyChannelName = "com.opennote.app/monetization"

  private typealias Payload = [String: Any]

  private static let isoFormatter: ISO8601DateFormatter = {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter
  }()

  private static let tierBySku: [String: String] = [
    "com.opennote.pro.monthly": "pro_monthly",
    "com.opennote.pro.annual": "pro_annual",
    "com.opennote.pro.student.annual": "pro_student_annual",
    "com.opennote.pro.lifetime": "pro_lifetime",
  ]

  private static let skuPriority: [String] = [
    "com.opennote.pro.lifetime",
    "com.opennote.pro.annual",
    "com.opennote.pro.student.annual",
    "com.opennote.pro.monthly",
  ]

  private var channel: FlutterMethodChannel?
  private var legacyChannel: FlutterMethodChannel?
  private var updatesTask: Task<Void, Never>?

  deinit {
    updatesTask?.cancel()
  }

  // MARK: - Lifecycle

  /// Starts listening to `Transaction.updates` as early as possible at launch so
  /// renewals, refunds, Ask to Buy approvals and offer code redemptions are never missed.
  func startTransactionListener() {
    guard updatesTask == nil else { return }
    updatesTask = Task.detached(priority: .background) { [weak self] in
      for await update in Transaction.updates {
        await self?.handleTransactionUpdate(update)
      }
    }
  }

  /// Binds both MethodChannels to the Flutter engine messenger and pushes the
  /// current entitlement snapshot so Dart starts from verified store state.
  func attach(messenger: FlutterBinaryMessenger) {
    guard channel == nil else { return }
    let primary = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    primary.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    let legacy = FlutterMethodChannel(name: Self.legacyChannelName, binaryMessenger: messenger)
    legacy.setMethodCallHandler { [weak self] call, result in
      self?.handleLegacy(call, result: result)
    }
    channel = primary
    legacyChannel = legacy
    Task { await self.pushEntitlementSnapshot() }
  }

  // MARK: - Method dispatch

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "queryProducts":
      reply(result) { await self.queryProducts(productIds: Self.productIds(from: args)) }
    case "purchase":
      reply(result) { await self.purchase(productId: Self.productId(from: args)) }
    case "restorePurchases":
      reply(result) { await self.restorePurchases() }
    case "getActiveEntitlements":
      reply(result) { await self.activeEntitlements() }
    case "showManageSubscriptions":
      reply(result) { await self.showManageSubscriptions() }
    case "presentOfferCodeRedeemSheet":
      reply(result) { await self.presentOfferCodeRedeemSheet() }
    case "requestAppReview":
      reply(result) { await self.requestAppReview() }
    case "canMakePayments":
      result(AppStore.canMakePayments)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func handleLegacy(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "fetchCatalog":
      reply(result) { await self.queryProducts(productIds: Self.productIds(from: args)) }
    case "restorePurchases":
      reply(result) { await self.legacyRestorePurchases() }
    case "verifyEntitlement":
      reply(result) { await self.legacyVerifyEntitlement() }
    case "openManageSubscriptions":
      reply(result) { await self.showManageSubscriptions() }
    default:
      handle(call, result: result)
    }
  }

  private func reply(_ result: @escaping FlutterResult, _ work: @escaping () async -> Any?) {
    Task {
      let value = await work()
      DispatchQueue.main.async { result(value) }
    }
  }

  // MARK: - Products

  /// Loads localized StoreKit products, including introductory free trial details.
  private func queryProducts(productIds: [String]) async -> Any? {
    do {
      let products = try await Product.products(for: productIds)
      var payloads: [Payload] = []
      for product in products {
        payloads.append(await productPayload(product))
      }
      return payloads
    } catch {
      return FlutterError(
        code: Self.errorCode(for: error),
        message: "Unable to load App Store products.",
        details: error.localizedDescription
      )
    }
  }

  private func productPayload(_ product: Product) async -> Payload {
    let subscription = product.subscription
    let introOffer = subscription?.introductoryOffer
    var isEligible = false
    if let subscription = subscription {
      isEligible = await subscription.isEligibleForIntroOffer
    }
    var payload: Payload = [
      "productId": product.id,
      "skuId": product.id,
      "tier": Self.tier(for: product.id),
      "displayName": product.displayName,
      "description": product.description,
      "price": NSDecimalNumber(decimal: product.price).doubleValue,
      "displayPrice": product.displayPrice,
      "localizedPrice": product.displayPrice,
      "currencyCode": product.priceFormatStyle.currencyCode,
      "currencySymbol": product.priceFormatStyle.locale.currencySymbol ?? "",
      "type": Self.productTypeName(product.type),
      "trialDays": Self.trialDays(for: introOffer),
      "isEligibleForIntroOffer": isEligible,
      "isFamilyShareable": product.isFamilyShareable,
    ]
    payload["period"] = Self.orNull(subscription.map { Self.isoPeriod($0.subscriptionPeriod) })
    payload["subscriptionGroupId"] = Self.orNull(subscription?.subscriptionGroupID)
    payload["introOffer"] = Self.orNull(introOffer.map { Self.offerPayload($0) })
    return payload
  }

  private static func offerPayload(_ offer: Product.SubscriptionOffer) -> Payload {
    return [
      "paymentMode": paymentModeName(offer.paymentMode),
      "period": isoPeriod(offer.period),
      "periodCount": offer.periodCount,
      "price": NSDecimalNumber(decimal: offer.price).doubleValue,
      "displayPrice": offer.displayPrice,
    ]
  }

  // MARK: - Purchase

  /// Runs the native purchase sheet; cancellation and Ask to Buy are returned as statuses.
  private func purchase(productId: String?) async -> Any? {
    guard let productId = productId, !productId.isEmpty else {
      return Self.failurePayload(skuId: "", code: "unknown_product", message: "A productId is required.")
    }
    guard AppStore.canMakePayments else {
      return Self.failurePayload(
        skuId: productId,
        code: "store_unavailable",
        message: "In-app purchases are restricted on this device."
      )
    }
    do {
      guard let product = try await Product.products(for: [productId]).first else {
        return Self.failurePayload(
          skuId: productId,
          code: "unknown_product",
          message: "This plan is not available in your App Store region."
        )
      }
      let outcome = try await runPurchase(product)
      return await purchasePayload(for: outcome, skuId: productId)
    } catch {
      return Self.failurePayload(
        skuId: productId,
        code: Self.errorCode(for: error),
        message: error.localizedDescription
      )
    }
  }

  private func runPurchase(_ product: Product) async throws -> Product.PurchaseResult {
    if #available(iOS 17.0, *), let scene = await activeWindowScene() {
      return try await product.purchase(confirmIn: scene)
    }
    return try await product.purchase()
  }

  private func purchasePayload(for outcome: Product.PurchaseResult, skuId: String) async -> Payload {
    switch outcome {
    case .success(let verification):
      return await completeVerifiedPurchase(verification, skuId: skuId)
    case .userCancelled:
      return ["status": "cancelled", "skuId": skuId]
    case .pending:
      return ["status": "pending", "skuId": skuId]
    @unknown default:
      return Self.failurePayload(
        skuId: skuId,
        code: "purchase_failed",
        message: "Unknown App Store purchase result."
      )
    }
  }

  private func completeVerifiedPurchase(
    _ verification: VerificationResult<Transaction>,
    skuId: String
  ) async -> Payload {
    guard case .verified(let transaction) = verification else {
      return Self.failurePayload(
        skuId: skuId,
        code: "verification_failed",
        message: "The App Store could not verify this purchase."
      )
    }
    await transaction.finish()
    await pushEntitlementSnapshot()
    return Self.transactionPayload(transaction, status: "purchased")
  }

  // MARK: - Restore & entitlements

  /// Syncs with the App Store and returns verified active entitlements.
  private func restorePurchases() async -> Payload {
    do {
      try await AppStore.sync()
    } catch {
      let failure: Payload = [
        "status": "failed",
        "purchases": [Payload](),
        "errorCode": Self.errorCode(for: error),
        "errorMessage": error.localizedDescription,
      ]
      return failure
    }
    let transactions = await verifiedEntitlementTransactions()
    await pushEntitlementSnapshot()
    let purchases: [Payload] = transactions.map { Self.transactionPayload($0, status: "restored") }
    let restored: Payload = [
      "status": transactions.isEmpty ? "none_found" : "restored",
      "purchases": purchases,
    ]
    return restored
  }

  /// Returns the full snapshot of verified, non-revoked current entitlements.
  private func activeEntitlements() async -> [Payload] {
    let transactions = await verifiedEntitlementTransactions()
    var payloads: [Payload] = []
    for transaction in transactions {
      payloads.append(await entitlementPayload(transaction))
    }
    return payloads
  }

  private func verifiedEntitlementTransactions() async -> [Transaction] {
    var transactions: [Transaction] = []
    for await entitlement in Transaction.currentEntitlements {
      guard case .verified(let transaction) = entitlement else { continue }
      guard transaction.revocationDate == nil, !transaction.isUpgraded else { continue }
      transactions.append(transaction)
    }
    return transactions
  }

  private func entitlementPayload(_ transaction: Transaction) async -> Payload {
    let renewal = await renewalSnapshot(for: transaction)
    var payload = Self.transactionPayload(transaction, status: "active")
    payload["willAutoRenew"] = renewal.willAutoRenew
    payload["renewalState"] = Self.orNull(renewal.state)
    payload["productType"] = Self.productTypeName(transaction.productType)
    payload["verifiedAt"] = Self.isoDate(Date())
    return payload
  }

  private func renewalSnapshot(for transaction: Transaction) async -> (willAutoRenew: Bool, state: String?) {
    guard transaction.productType == .autoRenewable else { return (false, nil) }
    guard let product = try? await Product.products(for: [transaction.productID]).first,
          let subscription = product.subscription,
          let statuses = try? await subscription.status,
          let status = Self.matchingStatus(in: statuses, for: transaction) else {
      return (false, nil)
    }
    let state = Self.renewalStateName(status.state)
    guard case .verified(let renewalInfo) = status.renewalInfo else { return (false, state) }
    return (renewalInfo.willAutoRenew, state)
  }

  private static func matchingStatus(
    in statuses: [Product.SubscriptionInfo.Status],
    for transaction: Transaction
  ) -> Product.SubscriptionInfo.Status? {
    let match = statuses.first { status in
      guard case .verified(let statusTransaction) = status.transaction else { return false }
      return statusTransaction.originalID == transaction.originalID
    }
    return match ?? statuses.first
  }

  // MARK: - Transaction updates

  private func handleTransactionUpdate(_ update: VerificationResult<Transaction>) async {
    guard case .verified(let transaction) = update else { return }
    await transaction.finish()
    let payload = Self.updatePayload(for: transaction)
    invokeOnMain(channel: \.channel, method: "onTransactionUpdated", arguments: payload)
    invokeOnMain(channel: \.legacyChannel, method: "onEntitlementUpdated", arguments: payload)
    await pushEntitlementSnapshot()
  }

  private func pushEntitlementSnapshot() async {
    let entitlements = await activeEntitlements()
    let arguments: Payload = ["entitlements": entitlements]
    invokeOnMain(channel: \.channel, method: "onEntitlementsChanged", arguments: arguments)
  }

  private func invokeOnMain(
    channel keyPath: KeyPath<StoreKitManager, FlutterMethodChannel?>,
    method: String,
    arguments: Any?
  ) {
    DispatchQueue.main.async { [weak self] in
      self?[keyPath: keyPath]?.invokeMethod(method, arguments: arguments)
    }
  }

  // MARK: - System sheets

  /// Presents Apple's native subscription management sheet.
  @MainActor
  private func showManageSubscriptions() async -> Bool {
    guard let scene = activeWindowScene() else { return false }
    do {
      try await AppStore.showManageSubscriptions(in: scene)
      return true
    } catch {
      return false
    }
  }

  /// Presents Apple's offer code redemption sheet.
  @MainActor
  private func presentOfferCodeRedeemSheet() async -> Bool {
    guard #available(iOS 16.0, *) else {
      SKPaymentQueue.default().presentCodeRedemptionSheet()
      return true
    }
    guard let scene = activeWindowScene() else { return false }
    do {
      try await AppStore.presentOfferCodeRedeemSheet(in: scene)
      return true
    } catch {
      return false
    }
  }

  /// Asks StoreKit to show the rating prompt; the system enforces its own yearly quota.
  @MainActor
  private func requestAppReview() async -> Bool {
    guard let scene = activeWindowScene() else { return false }
    if #available(iOS 16.0, *) {
      AppStore.requestReview(in: scene)
    } else {
      SKStoreReviewController.requestReview(in: scene)
    }
    return true
  }

  @MainActor
  private func activeWindowScene() -> UIWindowScene? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    return scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
  }

  // MARK: - Legacy contract adapters

  private func legacyRestorePurchases() async -> Any? {
    let payload = await restorePurchases()
    guard payload["status"] as? String == "failed" else {
      return payload["purchases"]
    }
    return FlutterError(
      code: payload["errorCode"] as? String ?? "restore_failed",
      message: payload["errorMessage"] as? String,
      details: nil
    )
  }

  private func legacyVerifyEntitlement() async -> Any? {
    let entitlements = await activeEntitlements()
    guard let best = Self.bestEntitlement(in: entitlements) else { return nil }
    var payload = best
    payload["activeSkuId"] = best["skuId"]
    return payload
  }

  private static func bestEntitlement(in entitlements: [Payload]) -> Payload? {
    for sku in skuPriority {
      if let match = entitlements.first(where: { $0["skuId"] as? String == sku }) {
        return match
      }
    }
    return entitlements.first
  }

  // MARK: - Payload helpers

  private static func transactionPayload(_ transaction: Transaction, status: String) -> Payload {
    return [
      "status": status,
      "skuId": transaction.productID,
      "productId": transaction.productID,
      "tier": tier(for: transaction.productID),
      "transactionId": String(transaction.id),
      "originalTransactionId": String(transaction.originalID),
      "purchasedAt": isoDate(transaction.purchaseDate),
      "expiresAt": orNull(transaction.expirationDate.map { isoDate($0) }),
      "isInTrial": isInTrial(transaction),
      "revokedAt": orNull(transaction.revocationDate.map { isoDate($0) }),
    ]
  }

  private static func updatePayload(for transaction: Transaction) -> Payload {
    guard transaction.revocationDate != nil else {
      return transactionPayload(transaction, status: "purchased")
    }
    var payload = transactionPayload(transaction, status: "failed")
    payload["errorCode"] = "revoked"
    payload["errorMessage"] = "This purchase was refunded or revoked by the App Store."
    return payload
  }

  private static func failurePayload(skuId: String, code: String, message: String) -> Payload {
    return [
      "status": "failed",
      "skuId": skuId,
      "errorCode": code,
      "errorMessage": message,
    ]
  }

  private static func orNull(_ value: Any?) -> Any {
    guard let value = value else { return NSNull() }
    return value
  }

  private static func errorCode(for error: Error) -> String {
    if let storeError = error as? StoreKitError {
      return storeKitErrorCode(storeError)
    }
    if let purchaseError = error as? Product.PurchaseError {
      return purchaseErrorCode(purchaseError)
    }
    if error is URLError {
      return "network_error"
    }
    return "purchase_failed"
  }

  private static func storeKitErrorCode(_ error: StoreKitError) -> String {
    switch error {
    case .userCancelled:
      return "user_cancelled"
    case .networkError:
      return "network_error"
    case .notAvailableInStorefront:
      return "unknown_product"
    default:
      return "store_unavailable"
    }
  }

  private static func purchaseErrorCode(_ error: Product.PurchaseError) -> String {
    switch error {
    case .productUnavailable:
      return "unknown_product"
    case .purchaseNotAllowed:
      return "store_unavailable"
    default:
      return "purchase_failed"
    }
  }

  private static func productIds(from args: [String: Any]) -> [String] {
    let ids = args["productIds"] as? [String] ?? args["skuIds"] as? [String] ?? []
    return ids.isEmpty ? skuPriority : ids
  }

  private static func productId(from args: [String: Any]) -> String? {
    return args["productId"] as? String ?? args["skuId"] as? String
  }

  private static func tier(for productId: String) -> String {
    return tierBySku[productId] ?? "free"
  }

  private static func isInTrial(_ transaction: Transaction) -> Bool {
    guard transaction.offerType == .introductory else { return false }
    guard let expiration = transaction.expirationDate else { return false }
    return expiration > Date()
  }

  private static func isoDate(_ date: Date) -> String {
    return isoFormatter.string(from: date)
  }

  private static func isoPeriod(_ period: Product.SubscriptionPeriod) -> String {
    switch period.unit {
    case .day:
      return "P\(period.value)D"
    case .week:
      return "P\(period.value)W"
    case .month:
      return "P\(period.value)M"
    case .year:
      return "P\(period.value)Y"
    @unknown default:
      return "P\(period.value)D"
    }
  }

  private static func periodDays(_ period: Product.SubscriptionPeriod) -> Int {
    switch period.unit {
    case .day:
      return period.value
    case .week:
      return period.value * 7
    case .month:
      return period.value * 30
    case .year:
      return period.value * 365
    @unknown default:
      return period.value
    }
  }

  private static func trialDays(for offer: Product.SubscriptionOffer?) -> Int {
    guard let offer = offer, offer.paymentMode == .freeTrial else { return 0 }
    return periodDays(offer.period) * max(offer.periodCount, 1)
  }

  private static func paymentModeName(_ mode: Product.SubscriptionOffer.PaymentMode) -> String {
    switch mode {
    case .freeTrial:
      return "freeTrial"
    case .payAsYouGo:
      return "payAsYouGo"
    case .payUpFront:
      return "payUpFront"
    default:
      return "unknown"
    }
  }

  private static func productTypeName(_ type: Product.ProductType) -> String {
    switch type {
    case .autoRenewable:
      return "autoRenewable"
    case .nonConsumable:
      return "nonConsumable"
    case .consumable:
      return "consumable"
    case .nonRenewable:
      return "nonRenewable"
    default:
      return "unknown"
    }
  }

  private static func renewalStateName(_ state: Product.SubscriptionInfo.RenewalState) -> String {
    switch state {
    case .subscribed:
      return "subscribed"
    case .expired:
      return "expired"
    case .inBillingRetryPeriod:
      return "inBillingRetryPeriod"
    case .inGracePeriod:
      return "inGracePeriod"
    case .revoked:
      return "revoked"
    default:
      return "unknown"
    }
  }
}
