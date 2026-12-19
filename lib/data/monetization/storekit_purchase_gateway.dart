/// 🤖 Generated wholely or partially with Google Antigravity (storekit-dart-bridge agent)
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:saber/data/monetization/purchase_gateway.dart';
import 'package:saber/data/monetization/subscription_plan.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens an external [Uri]; injectable so tests never hit `url_launcher`.
typedef StoreUrlOpener = Future<bool> Function(Uri uri);

/// Reassuring, jargon-free copy shown for StoreKit outcomes.
abstract final class StoreKitCopy {
  static const pending =
      'Waiting for approval. Once your family organizer approves, '
      'Opennote Pro unlocks automatically — no need to do anything else.';
  static const network =
      "We couldn't reach the App Store. You haven't been charged — "
      'please check your connection and try again.';
  static const unavailable =
      "The App Store isn't available right now. You haven't been charged.";
  static const verification =
      "We couldn't verify that purchase with Apple. If you were charged, "
      'tap Restore Purchases and Pro will unlock.';
  static const generic =
      "Something went wrong, and you haven't been charged. "
      'Please try again in a moment.';

  /// Maps a native [errorCode] to calm user-facing copy.
  static String forErrorCode(String? errorCode) => switch (errorCode) {
    'network_error' => network,
    'store_unavailable' => unavailable,
    'verification_failed' => verification,
    'user_cancelled' || 'cancelled' => 'Canceled. Nothing was changed.',
    _ => generic,
  };
}

/// A StoreKit product merged with its catalog [plan] and offer eligibility.
@immutable
class StoreKitProduct {
  const StoreKitProduct({
    required this.plan,
    required this.isEligibleForIntroOffer,
    this.isLive = false,
    this.description,
  });

  /// Plan with live localized pricing applied when [isLive].
  final SubscriptionPlan plan;

  /// Whether this Apple Account may still redeem the free-trial offer.
  final bool isEligibleForIntroOffer;

  /// True when values came from StoreKit; false for offline catalog defaults.
  final bool isLive;

  /// Optional App Store product description.
  final String? description;
}

/// iOS StoreKit 2 [PurchaseGateway] speaking over [defaultChannelName].
///
/// Contract: queryProducts, purchase, restorePurchases, getActiveEntitlements,
/// showManageSubscriptions, presentOfferCodeRedeemSheet, requestAppReview;
/// native pushes `onEntitlementsChanged` / `onTransactionUpdated`.
class StoreKitPurchaseGateway
    implements PurchaseGateway, PurchaseUpdateSource, StoreKitActions {
  StoreKitPurchaseGateway({
    MethodChannel? channel,
    List<SubscriptionPlan> fallbackCatalog =
        OpennoteSubscriptionCatalog.defaultPlans,
    StoreUrlOpener? urlOpener,
  }) : _channel = channel ?? const MethodChannel(defaultChannelName),
       _fallbackCatalog = List.unmodifiable(fallbackCatalog),
       _urlOpener = urlOpener ?? _launchExternally;

  /// Channel bound by `StoreKitManager.swift`.
  static const defaultChannelName = 'com.opennote.app/storekit';

  /// Apple's account-level subscription page, used if the sheet is unavailable.
  static final manageSubscriptionsFallbackUrl = Uri.parse(
    'https://apps.apple.com/account/subscriptions',
  );

  final MethodChannel _channel;
  final List<SubscriptionPlan> _fallbackCatalog;
  final StoreUrlOpener _urlOpener;

  void Function(PurchaseResult result)? _purchaseListener;
  void Function(List<VerifiedEntitlement> entitlements)? _snapshotListener;

  /// Loads live localized prices, currency and intro-trial eligibility.
  ///
  /// Falls back to catalog defaults when offline or off-iOS.
  Future<List<StoreKitProduct>> loadProducts() async {
    final fallback = [
      for (final plan in _fallbackCatalog)
        StoreKitProduct(plan: plan, isEligibleForIntroOffer: plan.hasFreeTrial),
    ];
    try {
      final response = await _channel.invokeMethod<List<Object?>>(
        'queryProducts',
        {'productIds': _fallbackCatalog.map((p) => p.skuId).toList()},
      );
      if (response == null || response.isEmpty) return fallback;

      final bySku = <String, Map<Object?, Object?>>{
        for (final item in response.whereType<Map<Object?, Object?>>())
          if (item['productId'] is String) item['productId']! as String: item,
      };
      return [for (final plan in _fallbackCatalog) _merge(plan, bySku)];
    } on MissingPluginException {
      return fallback;
    } on PlatformException {
      return fallback;
    }
  }

  StoreKitProduct _merge(
    SubscriptionPlan fallback,
    Map<String, Map<Object?, Object?>> bySku,
  ) {
    final item = bySku[fallback.skuId];
    if (item == null) {
      return StoreKitProduct(
        plan: fallback,
        isEligibleForIntroOffer: fallback.hasFreeTrial,
      );
    }
    final offeredDays = (item['trialDays'] as num?)?.toInt() ?? 0;
    final eligible =
        (item['isEligibleForIntroOffer'] as bool? ?? offeredDays > 0) &&
        offeredDays > 0;
    return StoreKitProduct(
      plan: fallback.copyWith(
        displayName: item['displayName'] as String?,
        priceUsd: (item['price'] as num?)?.toDouble(),
        currencyCode: item['currencyCode'] as String?,
        localizedPrice: item['displayPrice'] as String?,
        trialDays: eligible ? offeredDays : 0,
      ),
      isEligibleForIntroOffer: eligible,
      isLive: true,
      description: item['description'] as String?,
    );
  }

  @override
  Future<List<SubscriptionPlan>> fetchCatalog() async => List.unmodifiable([
    for (final product in await loadProducts()) product.plan,
  ]);

  /// Purchases [plan]; equivalent to `purchase(plan.skuId)`.
  Future<PurchaseResult> purchasePlan(SubscriptionPlan plan) =>
      purchase(plan.skuId);

  @override
  Future<PurchaseResult> purchase(String skuId) async {
    try {
      final response = await _channel.invokeMethod<Map<Object?, Object?>>(
        'purchase',
        {'productId': skuId},
      );
      if (response == null) return _failed(skuId, 'purchase_failed');
      return _normalizePurchase(skuId, PurchaseResult.fromMap(response));
    } on MissingPluginException {
      return _failed(skuId, 'store_unavailable');
    } on PlatformException catch (error) {
      if (error.code == 'user_cancelled' || error.code == 'cancelled') {
        return PurchaseResult.cancelled(skuId: skuId);
      }
      return _failed(skuId, error.code);
    }
  }

  PurchaseResult _normalizePurchase(String skuId, PurchaseResult result) {
    final resolvedSku = result.skuId.isEmpty ? skuId : result.skuId;
    switch (result.status) {
      case PurchaseStatus.cancelled:
        return PurchaseResult.cancelled(skuId: resolvedSku);
      case PurchaseStatus.pending:
        return PurchaseResult(
          status: PurchaseStatus.pending,
          skuId: resolvedSku,
          tier: SubscriptionTier.free,
          errorMessage: StoreKitCopy.pending,
        );
      case PurchaseStatus.failed:
        return _failed(resolvedSku, result.errorCode ?? 'purchase_failed');
      case PurchaseStatus.purchased || PurchaseStatus.restored:
        if (result.tier.isPro) return result;
        final tier = OpennoteSubscriptionCatalog.planForSku(resolvedSku)?.tier;
        if (tier == null) return _failed(resolvedSku, 'unknown_product');
        return PurchaseResult(
          status: result.status,
          skuId: resolvedSku,
          tier: tier,
          transactionId: result.transactionId,
          purchasedAt: result.purchasedAt,
          expiresAt: result.expiresAt,
          isInTrial: result.isInTrial,
        );
    }
  }

  PurchaseResult _failed(String skuId, String code) => PurchaseResult.failed(
    skuId: skuId,
    errorCode: code,
    errorMessage: StoreKitCopy.forErrorCode(code),
  );

  @override
  Future<List<PurchaseResult>> restorePurchases() async {
    try {
      final response = await _channel.invokeMethod<Object?>('restorePurchases');
      return _parseRestore(response);
    } on MissingPluginException {
      return [_failed('', 'store_unavailable')];
    } on PlatformException catch (error) {
      return [_failed('', error.code)];
    }
  }

  List<PurchaseResult> _parseRestore(Object? response) {
    if (response is List) {
      return response
          .whereType<Map<Object?, Object?>>()
          .map(PurchaseResult.fromMap)
          .toList(growable: false);
    }
    if (response is! Map) return const [];
    if (response['status'] == 'failed') {
      return [_failed('', response['errorCode'] as String? ?? 'network_error')];
    }
    final purchases = response['purchases'];
    if (purchases is! List) return const [];
    return [
      for (final item in purchases.whereType<Map<Object?, Object?>>())
        _asRestored(PurchaseResult.fromMap(item)),
    ];
  }

  PurchaseResult _asRestored(PurchaseResult result) {
    if (result.status == PurchaseStatus.restored || !result.isSuccess) {
      return result;
    }
    return PurchaseResult(
      status: PurchaseStatus.restored,
      skuId: result.skuId,
      tier: result.tier,
      transactionId: result.transactionId,
      purchasedAt: result.purchasedAt,
      expiresAt: result.expiresAt,
      isInTrial: result.isInTrial,
    );
  }

  /// Syncs with the App Store and classifies the result for UI copy.
  Future<RestoreOutcome> restore() async =>
      RestoreOutcome.fromResults(await restorePurchases());

  @override
  Future<VerifiedEntitlement?> verifyEntitlement() async {
    try {
      final response = await _channel.invokeMethod<List<Object?>>(
        'getActiveEntitlements',
      );
      return bestEntitlement(parseEntitlementSnapshot(response));
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Picks the highest-value non-expired entitlement, or null for none.
  static VerifiedEntitlement? bestEntitlement(
    List<VerifiedEntitlement> entitlements, {
    DateTime? now,
  }) {
    final reference = (now ?? DateTime.now()).toUtc();
    VerifiedEntitlement? best;
    for (final entitlement in entitlements) {
      if (!entitlement.tier.isPro) continue;
      final expiry = entitlement.expiresAt;
      if (!entitlement.tier.isLifetime &&
          expiry != null &&
          !expiry.isAfter(reference)) {
        continue;
      }
      if (best == null || _priority(entitlement.tier) > _priority(best.tier)) {
        best = entitlement;
      }
    }
    return best;
  }

  static int _priority(SubscriptionTier tier) => switch (tier) {
    SubscriptionTier.proLifetime => 4,
    SubscriptionTier.proAnnual => 3,
    SubscriptionTier.proStudentAnnual => 2,
    SubscriptionTier.proMonthly => 1,
    SubscriptionTier.free => 0,
  };

  @override
  Future<bool> openManageSubscriptions() async {
    try {
      if (await _channel.invokeMethod<bool>('showManageSubscriptions') ??
          false) {
        return true;
      }
    } on MissingPluginException {
      // Fall through to the App Store URL.
    } on PlatformException {
      // Fall through to the App Store URL.
    }
    return _openFallbackUrl();
  }

  Future<bool> _openFallbackUrl() async {
    try {
      return await _urlOpener(manageSubscriptionsFallbackUrl);
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> presentOfferCodeRedeemSheet() =>
      _invokeBool('presentOfferCodeRedeemSheet');

  @override
  Future<bool> requestAppReview() => _invokeBool('requestAppReview');

  Future<bool> _invokeBool(String method) async {
    try {
      return await _channel.invokeMethod<bool>(method) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  void setPurchaseUpdateListener(
    void Function(PurchaseResult result)? listener,
  ) {
    _purchaseListener = listener;
    _syncHandler();
  }

  @override
  void setEntitlementsSnapshotListener(
    void Function(List<VerifiedEntitlement> entitlements)? listener,
  ) {
    _snapshotListener = listener;
    _syncHandler();
  }

  void _syncHandler() {
    if (_purchaseListener == null && _snapshotListener == null) {
      _channel.setMethodCallHandler(null);
      return;
    }
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    final args = call.arguments;
    switch (call.method) {
      case 'onEntitlementsChanged':
        _snapshotListener?.call(parseEntitlementSnapshot(args));
      case 'onTransactionUpdated' || 'onEntitlementUpdated':
        if (args is Map<Object?, Object?>) {
          _purchaseListener?.call(
            _normalizePurchase('', PurchaseResult.fromMap(args)),
          );
        }
    }
  }

  /// Whether the StoreKit gateway should be the default on this platform.
  static bool get isSupportedPlatform =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
}

Future<bool> _launchExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Chooses StoreKit 2 on Apple platforms and the Play Billing bridge elsewhere.
PurchaseGateway createDefaultPurchaseGateway() =>
    StoreKitPurchaseGateway.isSupportedPlatform
    ? StoreKitPurchaseGateway()
    : StoreKitPlayBillingBridge();
