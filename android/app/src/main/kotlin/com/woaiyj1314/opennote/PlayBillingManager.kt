// 🤖 Generated wholely or partially with Gemini 4 Neon (High); Google Antigravity
package com.woaiyj1314.opennote

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.android.billingclient.api.AcknowledgePurchaseParams
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.text.SimpleDateFormat
import java.util.Currency
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

/**
 * Native Google Play Billing Library v8 bridge for Opennote Pro monetization.
 *
 * Implements the `com.opennote.app/monetization` MethodChannel contract consumed by
 * `StoreKitPlayBillingBridge` in Dart:
 * - `fetchCatalog`
 * - `purchase`
 * - `restorePurchases`
 * - `verifyEntitlement`
 * - `openManageSubscriptions`
 *
 * Supports both Play Console's unified subscription + base-plan architecture
 * (`opennote_pro` with `pro-annual`, `pro-monthly`, `pro-student-annual`) and
 * standalone subscription product IDs, plus the non-consumable `com.opennote.pro.lifetime`
 * one-time unlock.
 */
class PlayBillingManager(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, PurchasesUpdatedListener {

    companion object {
        private const val TAG = "PlayBillingManager"
        const val CHANNEL_NAME = "com.opennote.app/monetization"

        private const val PREFS_NAME = "opennote_play_billing"
        private const val KEY_LAST_SUB_SKU = "last_sub_sku"
        private const val KEY_LAST_TRIAL_DAYS = "last_trial_days"
        private const val KEY_PENDING_SUB_SKU = "pending_sub_sku"
        private const val KEY_PENDING_TRIAL_DAYS = "pending_trial_days"

        const val PLAY_SUBSCRIPTION_ID = "opennote_pro"
        const val SKU_ANNUAL = "com.opennote.pro.annual"
        const val SKU_MONTHLY = "com.opennote.pro.monthly"
        const val SKU_STUDENT_ANNUAL = "com.opennote.pro.student.annual"
        const val SKU_LIFETIME = "com.opennote.pro.lifetime"
        private const val LEGACY_LIFETIME_ID = "opennote_pro_lifetime"

        private val SUBSCRIPTION_SPECS = listOf(
            SubscriptionSpec(
                canonicalSku = SKU_ANNUAL,
                tierKey = "pro_annual",
                basePlanId = "pro-annual",
                preferredOfferId = "pro-annual-7d-trial",
                defaultDisplayName = "Pro Annual",
            ),
            SubscriptionSpec(
                canonicalSku = SKU_MONTHLY,
                tierKey = "pro_monthly",
                basePlanId = "pro-monthly",
                preferredOfferId = null,
                defaultDisplayName = "Pro Monthly",
            ),
            SubscriptionSpec(
                canonicalSku = SKU_STUDENT_ANNUAL,
                tierKey = "pro_student_annual",
                basePlanId = "pro-student-annual",
                preferredOfferId = "pro-student-7d-trial",
                defaultDisplayName = "Student Annual",
            ),
        )

        private val SUBS_PRODUCT_IDS = listOf(
            PLAY_SUBSCRIPTION_ID,
            SKU_ANNUAL,
            SKU_MONTHLY,
            SKU_STUDENT_ANNUAL,
        )

        private val INAPP_PRODUCT_IDS = listOf(
            SKU_LIFETIME,
            LEGACY_LIFETIME_ID,
        )
    }

    private data class SubscriptionSpec(
        val canonicalSku: String,
        val tierKey: String,
        val basePlanId: String,
        val preferredOfferId: String?,
        val defaultDisplayName: String,
    )

    private data class ResolvedOffer(
        val canonicalSku: String,
        val productDetails: ProductDetails,
        val offerToken: String?,
        val formattedPrice: String,
        val priceAmountMicros: Long,
        val currencyCode: String,
        val trialDays: Int,
        val displayName: String,
    )

    private data class PendingPurchaseRequest(
        val skuId: String,
        val trialDays: Int,
        val result: MethodChannel.Result,
        val replied: AtomicBoolean = AtomicBoolean(false),
    )

    private val mainHandler = Handler(Looper.getMainLooper())
    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private val prefs = activity.applicationContext.getSharedPreferences(
        PREFS_NAME,
        Context.MODE_PRIVATE,
    )

    private val billingClient: BillingClient = BillingClient.newBuilder(activity.applicationContext)
        .setListener(this)
        .enablePendingPurchases(
            PendingPurchasesParams.newBuilder()
                .enableOneTimeProducts()
                .enablePrepaidPlans()
                .build(),
        )
        .enableAutoServiceReconnection()
        .build()

    private val pendingConnectionCallbacks = mutableListOf<(Boolean, String?) -> Unit>()
    private var isConnecting = false
    private var isDisposed = false
    private var isPurchaseLaunchInFlight = false

    private val cachedOffers = mutableMapOf<String, ResolvedOffer>()
    private var activePurchaseRequest: PendingPurchaseRequest? = null

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        isDisposed = true
        isPurchaseLaunchInFlight = false
        channel.setMethodCallHandler(null)
        pendingConnectionCallbacks.clear()
        activePurchaseRequest = null
        if (billingClient.isReady) {
            billingClient.endConnection()
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "fetchCatalog" -> handleFetchCatalog(result)
            "purchase" -> handlePurchase(call, result)
            "restorePurchases" -> handleRestorePurchases(result)
            "verifyEntitlement" -> handleVerifyEntitlement(result)
            "openManageSubscriptions" -> handleOpenManageSubscriptions(result)
            else -> result.notImplemented()
        }
    }

    private fun ensureConnected(callback: (connected: Boolean, errorMessage: String?) -> Unit) {
        if (isDisposed) {
            callback(false, "Billing manager has been disposed.")
            return
        }
        if (billingClient.isReady) {
            callback(true, null)
            return
        }

        mainHandler.post {
            if (isDisposed) {
                callback(false, "Billing manager has been disposed.")
                return@post
            }
            if (billingClient.isReady) {
                callback(true, null)
                return@post
            }
            pendingConnectionCallbacks.add(callback)
            if (isConnecting) return@post

            isConnecting = true
            billingClient.startConnection(object : BillingClientStateListener {
                override fun onBillingSetupFinished(billingResult: BillingResult) {
                    mainHandler.post {
                        isConnecting = false
                        if (isDisposed) {
                            pendingConnectionCallbacks.clear()
                            return@post
                        }
                        val ok = billingResult.responseCode == BillingClient.BillingResponseCode.OK
                        val message = if (ok) {
                            null
                        } else {
                            "Google Play Billing unavailable (${billingResult.responseCode}): ${billingResult.debugMessage}"
                        }
                        val callbacks = pendingConnectionCallbacks.toList()
                        pendingConnectionCallbacks.clear()
                        callbacks.forEach { it(ok, message) }
                    }
                }

                override fun onBillingServiceDisconnected() {
                    mainHandler.post {
                        isConnecting = false
                        if (pendingConnectionCallbacks.isNotEmpty()) {
                            val callbacks = pendingConnectionCallbacks.toList()
                            pendingConnectionCallbacks.clear()
                            callbacks.forEach { it(false, "Google Play Billing service disconnected.") }
                        }
                    }
                }
            })
        }
    }

    private fun handleFetchCatalog(result: MethodChannel.Result) {
        ensureConnected { connected, errorMessage ->
            if (!connected) {
                replyError(result, "billing_unavailable", errorMessage ?: "Google Play unavailable.")
                return@ensureConnected
            }
            queryAllProducts { offers ->
                val payload = offers.values.map { offer ->
                    mapOf(
                        "skuId" to offer.canonicalSku,
                        "displayName" to offer.displayName,
                        "price" to (offer.priceAmountMicros / 1_000_000.0),
                        "currencyCode" to offer.currencyCode,
                        "currencySymbol" to currencySymbolFor(offer.currencyCode),
                        "localizedPrice" to offer.formattedPrice,
                        "trialDays" to offer.trialDays,
                    )
                }
                replySuccess(result, payload)
            }
        }
    }

    private fun queryAllProducts(onComplete: (Map<String, ResolvedOffer>) -> Unit) {
        val remaining = AtomicInteger(2)
        val collected = mutableMapOf<String, ResolvedOffer>()
        val lock = Any()

        fun finishOne() {
            if (remaining.decrementAndGet() == 0) {
                mainHandler.post {
                    cachedOffers.clear()
                    cachedOffers.putAll(collected)
                    onComplete(cachedOffers.toMap())
                }
            }
        }

        val subsParams = QueryProductDetailsParams.newBuilder()
            .setProductList(
                SUBS_PRODUCT_IDS.map { productId ->
                    QueryProductDetailsParams.Product.newBuilder()
                        .setProductId(productId)
                        .setProductType(BillingClient.ProductType.SUBS)
                        .build()
                },
            )
            .build()

        billingClient.queryProductDetailsAsync(subsParams) { billingResult, productDetailsResult ->
            if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                synchronized(lock) {
                    extractSubscriptionOffers(productDetailsResult.productDetailsList).forEach { (sku, offer) ->
                        collected[sku] = offer
                    }
                }
            } else {
                Log.w(TAG, "SUBS query failed: ${billingResult.responseCode} ${billingResult.debugMessage}")
            }
            finishOne()
        }

        val inAppParams = QueryProductDetailsParams.newBuilder()
            .setProductList(
                INAPP_PRODUCT_IDS.map { productId ->
                    QueryProductDetailsParams.Product.newBuilder()
                        .setProductId(productId)
                        .setProductType(BillingClient.ProductType.INAPP)
                        .build()
                },
            )
            .build()

        billingClient.queryProductDetailsAsync(inAppParams) { billingResult, productDetailsResult ->
            if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                synchronized(lock) {
                    extractLifetimeOffer(productDetailsResult.productDetailsList)?.let { offer ->
                        collected[SKU_LIFETIME] = offer
                    }
                }
            } else {
                Log.w(TAG, "INAPP query failed: ${billingResult.responseCode} ${billingResult.debugMessage}")
            }
            finishOne()
        }
    }

    private fun extractSubscriptionOffers(
        detailsList: List<ProductDetails>,
    ): Map<String, ResolvedOffer> {
        val resolved = mutableMapOf<String, ResolvedOffer>()

        // 1. Unified Google Play subscription (`opennote_pro`) with base plans.
        val unifiedDetails = detailsList.firstOrNull { it.productId == PLAY_SUBSCRIPTION_ID }
        val unifiedOffers = unifiedDetails?.subscriptionOfferDetails.orEmpty()
        if (unifiedDetails != null && unifiedOffers.isNotEmpty()) {
            for (spec in SUBSCRIPTION_SPECS) {
                val matchingBasePlanOffers = unifiedOffers.filter { it.basePlanId == spec.basePlanId }
                val selectedOffer = selectBestOffer(matchingBasePlanOffers, spec.preferredOfferId)
                if (selectedOffer != null) {
                    buildResolvedSubscriptionOffer(
                        spec = spec,
                        details = unifiedDetails,
                        offer = selectedOffer,
                    )?.let { resolved[spec.canonicalSku] = it }
                }
            }
        }

        // 2. Fallback for standalone subscription product IDs (`com.opennote.pro.*`).
        for (spec in SUBSCRIPTION_SPECS) {
            if (resolved.containsKey(spec.canonicalSku)) continue
            val standaloneDetails = detailsList.firstOrNull { it.productId == spec.canonicalSku }
                ?: continue
            val selectedOffer = selectBestOffer(
                standaloneDetails.subscriptionOfferDetails.orEmpty(),
                spec.preferredOfferId,
            ) ?: continue
            buildResolvedSubscriptionOffer(
                spec = spec,
                details = standaloneDetails,
                offer = selectedOffer,
            )?.let { resolved[spec.canonicalSku] = it }
        }

        return resolved
    }

    private fun selectBestOffer(
        offers: List<ProductDetails.SubscriptionOfferDetails>,
        preferredOfferId: String?,
    ): ProductDetails.SubscriptionOfferDetails? {
        if (offers.isEmpty()) return null
        if (preferredOfferId != null) {
            offers.firstOrNull { it.offerId == preferredOfferId }?.let { return it }
        }
        // Prefer any eligible free-trial offer, then fall back to the base plan (offerId == null).
        offers.firstOrNull { offer ->
            offer.pricingPhases.pricingPhaseList.any { it.priceAmountMicros == 0L }
        }?.let { return it }
        return offers.firstOrNull { it.offerId == null } ?: offers.first()
    }

    private fun buildResolvedSubscriptionOffer(
        spec: SubscriptionSpec,
        details: ProductDetails,
        offer: ProductDetails.SubscriptionOfferDetails,
    ): ResolvedOffer? {
        val phases = offer.pricingPhases.pricingPhaseList
        if (phases.isEmpty()) return null

        val trialPhase = phases.firstOrNull { it.priceAmountMicros == 0L }
        val paidPhase = phases.lastOrNull { it.priceAmountMicros > 0L } ?: phases.last()
        val trialDays = trialPhase?.let { parseIsoPeriodToDays(it.billingPeriod) } ?: 0
        val displayName = if (details.productId == PLAY_SUBSCRIPTION_ID) {
            spec.defaultDisplayName
        } else {
            details.name.ifBlank { details.title }.ifBlank { spec.defaultDisplayName }
        }

        return ResolvedOffer(
            canonicalSku = spec.canonicalSku,
            productDetails = details,
            offerToken = offer.offerToken,
            formattedPrice = paidPhase.formattedPrice,
            priceAmountMicros = paidPhase.priceAmountMicros,
            currencyCode = paidPhase.priceCurrencyCode,
            trialDays = trialDays,
            displayName = displayName,
        )
    }

    private fun extractLifetimeOffer(detailsList: List<ProductDetails>): ResolvedOffer? {
        val details = detailsList.firstOrNull { it.productId == SKU_LIFETIME }
            ?: detailsList.firstOrNull { it.productId == LEGACY_LIFETIME_ID }
            ?: return null
        val oneTime = details.oneTimePurchaseOfferDetailsList?.firstOrNull()
            ?: details.oneTimePurchaseOfferDetails
            ?: return null

        return ResolvedOffer(
            canonicalSku = SKU_LIFETIME,
            productDetails = details,
            offerToken = oneTime.offerToken?.takeIf { it.isNotBlank() },
            formattedPrice = oneTime.formattedPrice,
            priceAmountMicros = oneTime.priceAmountMicros,
            currencyCode = oneTime.priceCurrencyCode,
            trialDays = 0,
            displayName = details.name.ifBlank { details.title }.ifBlank { "Pro Lifetime" },
        )
    }

    private fun handlePurchase(call: MethodCall, result: MethodChannel.Result) {
        val skuId = call.argument<String>("skuId")
        if (skuId.isNullOrBlank()) {
            replyError(result, "invalid_sku", "A valid skuId is required to start a purchase.")
            return
        }
        if (isPurchaseLaunchInFlight || activePurchaseRequest != null) {
            replyError(result, "purchase_in_progress", "Another purchase is already in progress.")
            return
        }
        if (activity.isFinishing || activity.isDestroyed) {
            replySuccess(
                result,
                mapOf(
                    "status" to "failed",
                    "skuId" to skuId,
                    "errorCode" to "activity_unavailable",
                    "errorMessage" to "Activity is no longer active to launch Google Play checkout.",
                ),
            )
            return
        }

        isPurchaseLaunchInFlight = true
        ensureConnected { connected, errorMessage ->
            if (!connected) {
                isPurchaseLaunchInFlight = false
                replyError(result, "billing_unavailable", errorMessage ?: "Google Play unavailable.")
                return@ensureConnected
            }

            val cached = cachedOffers[skuId]
            if (cached != null) {
                launchBillingFlow(cached, result)
            } else {
                queryAllProducts { offers ->
                    val refreshed = offers[skuId]
                    if (refreshed == null) {
                        isPurchaseLaunchInFlight = false
                        replySuccess(
                            result,
                            mapOf(
                                "status" to "failed",
                                "skuId" to skuId,
                                "errorCode" to "product_not_found",
                                "errorMessage" to "Product '$skuId' is not configured or active in Google Play Console.",
                            ),
                        )
                    } else {
                        launchBillingFlow(refreshed, result)
                    }
                }
            }
        }
    }

    private fun launchBillingFlow(offer: ResolvedOffer, result: MethodChannel.Result) {
        if (isDisposed || activity.isFinishing || activity.isDestroyed) {
            isPurchaseLaunchInFlight = false
            replySuccess(
                result,
                mapOf(
                    "status" to "failed",
                    "skuId" to offer.canonicalSku,
                    "errorCode" to "activity_unavailable",
                    "errorMessage" to "Activity is no longer active to launch Google Play checkout.",
                ),
            )
            return
        }

        val productParamsBuilder = BillingFlowParams.ProductDetailsParams.newBuilder()
            .setProductDetails(offer.productDetails)
        if (!offer.offerToken.isNullOrBlank()) {
            productParamsBuilder.setOfferToken(offer.offerToken)
        }

        val flowParams = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(listOf(productParamsBuilder.build()))
            .build()

        if (offer.canonicalSku != SKU_LIFETIME) {
            prefs.edit()
                .putString(KEY_PENDING_SUB_SKU, offer.canonicalSku)
                .putInt(KEY_PENDING_TRIAL_DAYS, offer.trialDays)
                .apply()
        }

        val request = PendingPurchaseRequest(
            skuId = offer.canonicalSku,
            trialDays = offer.trialDays,
            result = result,
        )
        activePurchaseRequest = request
        isPurchaseLaunchInFlight = false

        val launchResult = billingClient.launchBillingFlow(activity, flowParams)
        if (launchResult.responseCode != BillingClient.BillingResponseCode.OK) {
            activePurchaseRequest = null
            if (launchResult.responseCode == BillingClient.BillingResponseCode.USER_CANCELED) {
                clearPendingSubPrefs()
                completePendingRequest(
                    request,
                    mapOf("status" to "cancelled", "skuId" to offer.canonicalSku),
                )
            } else if (launchResult.responseCode == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) {
                clearPendingSubPrefs()
                resolveAlreadyOwnedPurchase(request)
            } else {
                clearPendingSubPrefs()
                completePendingRequest(
                    request,
                    mapOf(
                        "status" to "failed",
                        "skuId" to offer.canonicalSku,
                        "errorCode" to "billing_${launchResult.responseCode}",
                        "errorMessage" to launchResult.debugMessage.ifBlank {
                            "Unable to launch Google Play checkout."
                        },
                    ),
                )
            }
        }
    }

    override fun onPurchasesUpdated(
        billingResult: BillingResult,
        purchases: MutableList<Purchase>?,
    ) {
        val request = activePurchaseRequest
        when (billingResult.responseCode) {
            BillingClient.BillingResponseCode.OK -> {
                val list = purchases.orEmpty()
                if (list.isEmpty()) {
                    if (request != null) {
                        activePurchaseRequest = null
                        clearPendingSubPrefs()
                        completePendingRequest(
                            request,
                            mapOf(
                                "status" to "failed",
                                "skuId" to request.skuId,
                                "errorCode" to "empty_purchases",
                                "errorMessage" to "Google Play returned no purchase details.",
                            ),
                        )
                    }
                    return
                }
                handleUpdatedPurchases(list, request)
            }

            BillingClient.BillingResponseCode.USER_CANCELED -> {
                if (request != null) {
                    activePurchaseRequest = null
                    clearPendingSubPrefs()
                    completePendingRequest(
                        request,
                        mapOf("status" to "cancelled", "skuId" to request.skuId),
                    )
                }
            }

            BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED -> {
                if (request != null) {
                    activePurchaseRequest = null
                    clearPendingSubPrefs()
                    resolveAlreadyOwnedPurchase(request)
                }
            }

            else -> {
                if (request != null) {
                    activePurchaseRequest = null
                    clearPendingSubPrefs()
                    completePendingRequest(
                        request,
                        mapOf(
                            "status" to "failed",
                            "skuId" to request.skuId,
                            "errorCode" to "billing_${billingResult.responseCode}",
                            "errorMessage" to billingResult.debugMessage.ifBlank {
                                "Google Play purchase failed (code ${billingResult.responseCode})."
                            },
                        ),
                    )
                }
            }
        }
    }

    private fun handleUpdatedPurchases(
        purchases: List<Purchase>,
        request: PendingPurchaseRequest?,
    ) {
        activePurchaseRequest = null
        val primary = selectPrimaryUpdatedPurchase(purchases, request)
        val pendingFallbackSku = request?.skuId ?: prefs.getString(KEY_PENDING_SUB_SKU, null)
        val canonicalSku = resolveCanonicalSku(primary, fallbackSku = pendingFallbackSku)
        val trialDays = request?.trialDays
            ?: if (canonicalSku == prefs.getString(KEY_PENDING_SUB_SKU, null)) {
                prefs.getInt(KEY_PENDING_TRIAL_DAYS, 0)
            } else {
                0
            }

        if (primary.purchaseState == Purchase.PurchaseState.PENDING) {
            if (canonicalSku != SKU_LIFETIME) {
                prefs.edit()
                    .putString(KEY_PENDING_SUB_SKU, canonicalSku)
                    .putInt(KEY_PENDING_TRIAL_DAYS, trialDays)
                    .apply()
            }
            val pendingPayload = mapOf(
                "status" to "pending",
                "skuId" to canonicalSku,
                "tier" to tierKeyForSku(canonicalSku),
                "transactionId" to primary.orderId,
                "purchasedAt" to formatIsoUtc(primary.purchaseTime),
                "errorMessage" to "Purchase is pending approval in Google Play.",
            )
            if (request != null) {
                completePendingRequest(request, pendingPayload)
            }
            return
        }

        if (primary.purchaseState != Purchase.PurchaseState.PURCHASED) {
            if (request != null) {
                completePendingRequest(
                    request,
                    mapOf(
                        "status" to "failed",
                        "skuId" to canonicalSku,
                        "errorCode" to "unspecified_state",
                        "errorMessage" to "Purchase did not complete.",
                    ),
                )
            }
            return
        }

        if (canonicalSku != SKU_LIFETIME) {
            prefs.edit()
                .putString(KEY_LAST_SUB_SKU, canonicalSku)
                .putInt(KEY_LAST_TRIAL_DAYS, trialDays)
                .remove(KEY_PENDING_SUB_SKU)
                .remove(KEY_PENDING_TRIAL_DAYS)
                .apply()
        } else {
            clearPendingSubPrefs()
        }

        acknowledgeIfNeeded(primary) { ackOk, ackError ->
            if (!ackOk) {
                if (request != null) {
                    completePendingRequest(
                        request,
                        mapOf(
                            "status" to "failed",
                            "skuId" to canonicalSku,
                            "errorCode" to "acknowledge_failed",
                            "errorMessage" to (ackError ?: "Failed to acknowledge purchase with Google Play."),
                        ),
                    )
                }
                return@acknowledgeIfNeeded
            }

            val others = purchases.filter { it != primary }
            if (others.isNotEmpty()) {
                acknowledgeAllIfNeeded(others) {}
            }

            val inTrial = isWithinTrialWindow(
                canonicalSku = canonicalSku,
                purchaseTimeMs = primary.purchaseTime,
                explicitTrialDays = trialDays,
            )
            val payload = purchaseToMap(
                purchase = primary,
                status = "purchased",
                canonicalSku = canonicalSku,
                isInTrial = inTrial,
            )
            if (request != null) {
                completePendingRequest(request, payload)
            } else {
                notifyEntitlementUpdated(payload)
            }
        }
    }

    private fun resolveAlreadyOwnedPurchase(request: PendingPurchaseRequest) {
        queryActivePurchases { allOk, purchases ->
            if ((!allOk && purchases.isEmpty()) || purchases.isEmpty()) {
                completePendingRequest(
                    request,
                    mapOf(
                        "status" to "failed",
                        "skuId" to request.skuId,
                        "errorCode" to "item_already_owned",
                        "errorMessage" to "Item is already owned on this Google Play account. Tap Restore Purchases.",
                    ),
                )
                return@queryActivePurchases
            }

            acknowledgeAllIfNeeded(purchases) {
                val purchased = purchases.filter { it.purchaseState == Purchase.PurchaseState.PURCHASED }
                val matched = purchased.firstOrNull {
                    resolveCanonicalSku(it, fallbackSku = request.skuId) == request.skuId
                } ?: selectHighestPriorityPurchase(purchased)
                if (matched == null) {
                    completePendingRequest(
                        request,
                        mapOf(
                            "status" to "failed",
                            "skuId" to request.skuId,
                            "errorCode" to "item_already_owned",
                            "errorMessage" to "Active purchase could not be matched.",
                        ),
                    )
                } else {
                    val sku = resolveCanonicalSku(matched, fallbackSku = request.skuId)
                    val inTrial = isWithinTrialWindow(sku, matched.purchaseTime)
                    completePendingRequest(
                        request,
                        purchaseToMap(matched, status = "restored", canonicalSku = sku, isInTrial = inTrial),
                    )
                }
            }
        }
    }

    private fun handleRestorePurchases(result: MethodChannel.Result) {
        ensureConnected { connected, errorMessage ->
            if (!connected) {
                replyError(result, "billing_unavailable", errorMessage ?: "Google Play unavailable.")
                return@ensureConnected
            }

            queryActivePurchases { allOk, purchases ->
                if (!allOk && purchases.isEmpty()) {
                    replyError(result, "restore_failed", "Unable to query Google Play purchases.")
                    return@queryActivePurchases
                }
                acknowledgeAllIfNeeded(purchases) {
                    val restored = purchases
                        .filter { it.purchaseState == Purchase.PurchaseState.PURCHASED }
                        .map { purchase ->
                            val sku = resolveCanonicalSku(purchase)
                            val inTrial = isWithinTrialWindow(sku, purchase.purchaseTime)
                            purchaseToMap(purchase, status = "restored", canonicalSku = sku, isInTrial = inTrial)
                        }
                    replySuccess(result, restored)
                }
            }
        }
    }

    private fun handleVerifyEntitlement(result: MethodChannel.Result) {
        ensureConnected { connected, _ ->
            if (!connected) {
                // Returning null preserves offline cached entitlement when Play Store is unreachable.
                replySuccess(result, null)
                return@ensureConnected
            }

            queryActivePurchases { allOk, purchases ->
                val activePurchased = purchases.filter {
                    it.purchaseState == Purchase.PurchaseState.PURCHASED
                }
                if (!allOk && activePurchased.isEmpty()) {
                    // Partial query failure with no confirmed purchases: preserve cached entitlement.
                    replySuccess(result, null)
                    return@queryActivePurchases
                }

                acknowledgeAllIfNeeded(purchases) {
                    val best = selectHighestPriorityPurchase(activePurchased)
                    if (best == null) {
                        // Both SUBS and INAPP succeeded with zero active purchases -> revoke expired/refunded Pro.
                        replySuccess(
                            result,
                            mapOf(
                                "tier" to "free",
                                "activeSkuId" to "",
                                "verifiedAt" to formatIsoUtc(System.currentTimeMillis()),
                                "isInTrial" to false,
                            ),
                        )
                        return@acknowledgeAllIfNeeded
                    }

                    val canonicalSku = resolveCanonicalSku(best)
                    val isStillInTrialWindow = isWithinTrialWindow(canonicalSku, best.purchaseTime)

                    replySuccess(
                        result,
                        mapOf(
                            "tier" to tierKeyForSku(canonicalSku),
                            "activeSkuId" to canonicalSku,
                            "verifiedAt" to formatIsoUtc(System.currentTimeMillis()),
                            "expiresAt" to null,
                            "isInTrial" to isStillInTrialWindow,
                            "originalTransactionId" to best.orderId,
                        ),
                    )
                }
            }
        }
    }

    private fun handleOpenManageSubscriptions(result: MethodChannel.Result) {
        val packageName = activity.packageName
        val subscriptionProductId = resolveManageSubscriptionProductId()
        val deepLink = Uri.parse(
            "https://play.google.com/store/account/subscriptions?sku=$subscriptionProductId&package=$packageName",
        )
        val fallbackLink = Uri.parse("https://play.google.com/store/account/subscriptions")

        try {
            val playIntent = Intent(Intent.ACTION_VIEW, deepLink).apply {
                setPackage("com.android.vending")
            }
            activity.startActivity(playIntent)
            replySuccess(result, true)
        } catch (_: Exception) {
            try {
                activity.startActivity(Intent(Intent.ACTION_VIEW, deepLink))
                replySuccess(result, true)
            } catch (_: Exception) {
                try {
                    activity.startActivity(Intent(Intent.ACTION_VIEW, fallbackLink))
                    replySuccess(result, true)
                } catch (_: Exception) {
                    replySuccess(result, false)
                }
            }
        }
    }

    private fun queryActivePurchases(onComplete: (allOk: Boolean, List<Purchase>) -> Unit) {
        val remaining = AtomicInteger(2)
        val allPurchases = mutableListOf<Purchase>()
        val subsOk = AtomicBoolean(false)
        val inAppOk = AtomicBoolean(false)
        val lock = Any()

        fun finishOne() {
            if (remaining.decrementAndGet() == 0) {
                mainHandler.post {
                    onComplete(subsOk.get() && inAppOk.get(), allPurchases.toList())
                }
            }
        }

        val subsParams = QueryPurchasesParams.newBuilder()
            .setProductType(BillingClient.ProductType.SUBS)
            .build()
        billingClient.queryPurchasesAsync(subsParams) { billingResult, purchases ->
            if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                subsOk.set(true)
                synchronized(lock) { allPurchases.addAll(purchases) }
            } else {
                Log.w(TAG, "SUBS queryPurchases failed: ${billingResult.responseCode} ${billingResult.debugMessage}")
            }
            finishOne()
        }

        val inAppParams = QueryPurchasesParams.newBuilder()
            .setProductType(BillingClient.ProductType.INAPP)
            .build()
        billingClient.queryPurchasesAsync(inAppParams) { billingResult, purchases ->
            if (billingResult.responseCode == BillingClient.BillingResponseCode.OK) {
                inAppOk.set(true)
                synchronized(lock) { allPurchases.addAll(purchases) }
            } else {
                Log.w(TAG, "INAPP queryPurchases failed: ${billingResult.responseCode} ${billingResult.debugMessage}")
            }
            finishOne()
        }
    }

    private fun acknowledgeAllIfNeeded(purchases: List<Purchase>, onDone: () -> Unit) {
        val unacknowledged = purchases.filter {
            it.purchaseState == Purchase.PurchaseState.PURCHASED && !it.isAcknowledged
        }
        if (unacknowledged.isEmpty()) {
            onDone()
            return
        }
        val remaining = AtomicInteger(unacknowledged.size)
        for (purchase in unacknowledged) {
            acknowledgeIfNeeded(purchase) { _, _ ->
                if (remaining.decrementAndGet() == 0) {
                    mainHandler.post(onDone)
                }
            }
        }
    }

    private fun acknowledgeIfNeeded(
        purchase: Purchase,
        onComplete: (Boolean, String?) -> Unit,
    ) {
        if (purchase.isAcknowledged) {
            onComplete(true, null)
            return
        }
        val params = AcknowledgePurchaseParams.newBuilder()
            .setPurchaseToken(purchase.purchaseToken)
            .build()
        billingClient.acknowledgePurchase(params) { billingResult ->
            val ok = billingResult.responseCode == BillingClient.BillingResponseCode.OK
            if (!ok) {
                Log.e(TAG, "Failed to acknowledge purchase: ${billingResult.responseCode} ${billingResult.debugMessage}")
            }
            mainHandler.post {
                onComplete(ok, if (ok) null else billingResult.debugMessage)
            }
        }
    }

    private fun selectPrimaryUpdatedPurchase(
        purchases: List<Purchase>,
        request: PendingPurchaseRequest?,
    ): Purchase {
        if (request != null) {
            purchases.firstOrNull {
                resolveCanonicalSku(it, fallbackSku = request.skuId) == request.skuId
            }?.let { return it }
        }
        val unacknowledgedPurchased = purchases.filter {
            it.purchaseState == Purchase.PurchaseState.PURCHASED && !it.isAcknowledged
        }
        if (unacknowledgedPurchased.isNotEmpty()) {
            return selectHighestPriorityPurchase(unacknowledgedPurchased) ?: unacknowledgedPurchased.first()
        }
        val purchased = purchases.filter { it.purchaseState == Purchase.PurchaseState.PURCHASED }
        if (purchased.isNotEmpty()) {
            return selectHighestPriorityPurchase(purchased) ?: purchased.first()
        }
        return purchases.first()
    }

    private fun clearPendingSubPrefs() {
        prefs.edit()
            .remove(KEY_PENDING_SUB_SKU)
            .remove(KEY_PENDING_TRIAL_DAYS)
            .apply()
    }

    private fun resolveManageSubscriptionProductId(): String {
        val lastSku = prefs.getString(KEY_LAST_SUB_SKU, null)
        if (!lastSku.isNullOrBlank()) {
            val cachedProductId = cachedOffers[lastSku]?.productDetails?.productId
            if (!cachedProductId.isNullOrBlank()) {
                return cachedProductId
            }
        }
        return PLAY_SUBSCRIPTION_ID
    }

    private fun isWithinTrialWindow(
        canonicalSku: String,
        purchaseTimeMs: Long,
        explicitTrialDays: Int? = null,
    ): Boolean {
        if (canonicalSku == SKU_LIFETIME) return false
        val trialDays = explicitTrialDays ?: prefs.getInt(KEY_LAST_TRIAL_DAYS, 0)
        if (trialDays <= 0) return false
        return System.currentTimeMillis() < (purchaseTimeMs + trialDays * 86_400_000L)
    }

    private fun selectHighestPriorityPurchase(purchases: List<Purchase>): Purchase? {
        return purchases.maxByOrNull { purchase ->
            when (tierKeyForSku(resolveCanonicalSku(purchase))) {
                "pro_lifetime" -> 4
                "pro_annual" -> 3
                "pro_student_annual" -> 2
                "pro_monthly" -> 1
                else -> 0
            }
        }
    }

    private fun resolveCanonicalSku(purchase: Purchase, fallbackSku: String? = null): String {
        val products = purchase.products
        if (products.contains(SKU_LIFETIME) || products.contains(LEGACY_LIFETIME_ID)) {
            return SKU_LIFETIME
        }
        if (products.contains(SKU_ANNUAL)) return SKU_ANNUAL
        if (products.contains(SKU_MONTHLY)) return SKU_MONTHLY
        if (products.contains(SKU_STUDENT_ANNUAL)) return SKU_STUDENT_ANNUAL
        if (products.contains(PLAY_SUBSCRIPTION_ID)) {
            if (!fallbackSku.isNullOrBlank() && fallbackSku != SKU_LIFETIME) {
                return fallbackSku
            }
            val saved = prefs.getString(KEY_LAST_SUB_SKU, null)
                ?: prefs.getString(KEY_PENDING_SUB_SKU, null)
            if (!saved.isNullOrBlank()) return saved
            return SKU_ANNUAL
        }
        return fallbackSku ?: products.firstOrNull() ?: SKU_ANNUAL
    }

    private fun tierKeyForSku(skuId: String): String = when (skuId) {
        SKU_LIFETIME, LEGACY_LIFETIME_ID -> "pro_lifetime"
        SKU_ANNUAL -> "pro_annual"
        SKU_STUDENT_ANNUAL -> "pro_student_annual"
        SKU_MONTHLY -> "pro_monthly"
        else -> "pro_annual"
    }

    private fun purchaseToMap(
        purchase: Purchase,
        status: String,
        canonicalSku: String,
        isInTrial: Boolean,
    ): Map<String, Any?> {
        return mapOf(
            "status" to status,
            "skuId" to canonicalSku,
            "tier" to tierKeyForSku(canonicalSku),
            "transactionId" to purchase.orderId,
            "purchasedAt" to formatIsoUtc(purchase.purchaseTime),
            "expiresAt" to null,
            "isInTrial" to (canonicalSku != SKU_LIFETIME && isInTrial),
        )
    }

    private fun notifyEntitlementUpdated(payload: Map<String, Any?>) {
        if (isDisposed) return
        mainHandler.post {
            if (!isDisposed) {
                channel.invokeMethod("onEntitlementUpdated", payload)
            }
        }
    }

    private fun completePendingRequest(
        request: PendingPurchaseRequest,
        payload: Map<String, Any?>,
    ) {
        if (request.replied.compareAndSet(false, true)) {
            replySuccess(request.result, payload)
        }
    }

    private fun replySuccess(result: MethodChannel.Result, value: Any?) {
        mainHandler.post {
            try {
                result.success(value)
            } catch (e: IllegalStateException) {
                Log.w(TAG, "Ignored duplicate success reply: ${e.message}")
            }
        }
    }

    private fun replyError(result: MethodChannel.Result, code: String, message: String) {
        mainHandler.post {
            try {
                result.error(code, message, null)
            } catch (e: IllegalStateException) {
                Log.w(TAG, "Ignored duplicate error reply: ${e.message}")
            }
        }
    }

    private fun parseIsoPeriodToDays(isoPeriod: String): Int {
        val normalized = isoPeriod.trim().uppercase(Locale.US)
        val match = Regex("^P(\\d+)([DWMY])$").find(normalized) ?: return 0
        val count = match.groupValues[1].toIntOrNull() ?: return 0
        return when (match.groupValues[2]) {
            "D" -> count
            "W" -> count * 7
            "M" -> count * 30
            "Y" -> count * 365
            else -> 0
        }
    }

    private fun currencySymbolFor(currencyCode: String): String {
        return try {
            Currency.getInstance(currencyCode).symbol
        } catch (_: Exception) {
            currencyCode
        }
    }

    private fun formatIsoUtc(epochMs: Long): String {
        val formatter = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.US)
        formatter.timeZone = TimeZone.getTimeZone("UTC")
        return formatter.format(Date(epochMs))
    }
}
