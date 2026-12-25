import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:which_win/core/services/user_service.dart';

class RevenueCatService extends GetxService {
  static RevenueCatService get to => Get.find<RevenueCatService>();

  static const String androidApiKey = 'goog_bpsJxJTbZWmxpkdGuqFTbHYQpwB';
  static const String iosApiKey = 'appl_mdBFuxhoWwCTxsPkENakUTWfHSt';
  static const String entitlementId = 'which_win_horse_racing_premium';

  final Rx<CustomerInfo?> customerInfo = Rx<CustomerInfo?>(null);
  final RxList<Package> availablePackages = <Package>[].obs;
  final RxBool isConfigured = false.obs;
  final RxString lastError = ''.obs;

  EntitlementInfo? get activeEntitlement {
    final info = customerInfo.value;
    if (info == null) return null;
    final ent = info.entitlements.all[entitlementId];
    if (ent != null && ent.isActive) return ent;
    return info.entitlements.active.values.isNotEmpty
        ? info.entitlements.active.values.first
        : null;
  }

  bool get hasActiveStoreSubscription => activeEntitlement?.isActive == true;

  @override
  void onInit() {
    super.onInit();
    unawaited(init());
  }

  Future<void> init() async {
    if (isConfigured.value) return;
    try {
      final apiKey = defaultTargetPlatform == TargetPlatform.android
          ? androidApiKey
          : iosApiKey;
      await Purchases.configure(PurchasesConfiguration(apiKey));
      isConfigured.value = true;
      Purchases.addCustomerInfoUpdateListener(_onCustomerInfoUpdated);
      await refreshCustomerInfo();
      await fetchOfferings();
    } catch (e) {
      lastError.value = e.toString();
      debugPrint('[RevenueCat] Init failed: $e');
    }
  }

  Future<void> refreshCustomerInfo({bool force = false}) async {
    if (!isConfigured.value) await init();
    if (!isConfigured.value) return;
    try {
      if (force) await Purchases.invalidateCustomerInfoCache();
      final info = await Purchases.getCustomerInfo();
      _onCustomerInfoUpdated(info);
    } catch (e) {
      debugPrint('[RevenueCat] refreshCustomerInfo error: $e');
    }
  }

  Future<List<Package>> fetchOfferings() async {
    if (!isConfigured.value) await init();
    if (!isConfigured.value) return [];
    try {
      final offerings = await Purchases.getOfferings();
      final current = offerings.current;
      final pkgs = current?.availablePackages ?? <Package>[];
      final ordered = <Package>[];
      for (final type in [
        PackageType.weekly,
        PackageType.monthly,
        PackageType.annual,
      ]) {
        final match = pkgs.where((p) => p.packageType == type);
        ordered.addAll(match);
      }
      for (final p in pkgs) {
        if (!ordered.contains(p)) ordered.add(p);
      }
      availablePackages.assignAll(ordered);
      lastError.value = '';
      return ordered;
    } catch (e) {
      lastError.value = e.toString();
      debugPrint('[RevenueCat] fetchOfferings error: $e');
      return [];
    }
  }

  Future<bool> purchasePackage(Package package) async {
    if (!isConfigured.value) await init();
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _onCustomerInfoUpdated(result.customerInfo);
      return hasActiveStoreSubscription;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        lastError.value = 'cancelled';
      } else {
        lastError.value = e.message ?? 'Purchase failed';
      }
      rethrow;
    }
  }

  Future<bool> restorePurchases() async {
    if (!isConfigured.value) await init();
    final info = await Purchases.restorePurchases();
    _onCustomerInfoUpdated(info);
    return hasActiveStoreSubscription;
  }

  void _onCustomerInfoUpdated(CustomerInfo info) {
    customerInfo.value = info;
    final ent = activeEntitlement;
    if (!Get.isRegistered<UserService>()) return;
    final userService = UserService.to;

    if (ent != null && ent.isActive) {
      final prodId = ent.productIdentifier.toLowerCase();
      final planLabel = prodId.contains('year')
          ? '1 Year'
          : prodId.contains('month')
              ? '1 Month'
              : '1 Week';
      unawaited(
        userService.updateSubscriptionData(
          active: true,
          plan: planLabel,
          endDate: ent.expirationDate ?? '',
          startDate: ent.latestPurchaseDate,
          id: ent.productIdentifier,
        ),
      );
    } else if (!userService.isTrial && userService.remainingDays <= 0) {
      // Only clear if user has no active server-side trial/bonus days
      if (userService.isPremium.value) {
        unawaited(userService.updateSubscriptionData(active: false));
      }
    }
  }

  @override
  void onClose() {
    if (isConfigured.value) {
      Purchases.removeCustomerInfoUpdateListener(_onCustomerInfoUpdated);
    }
    super.onClose();
  }
}
