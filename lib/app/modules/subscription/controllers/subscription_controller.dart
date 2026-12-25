import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:which_win/core/services/revenuecat_service.dart';
import 'package:which_win/core/services/user_service.dart';
import 'package:which_win/data/models/subscription_model.dart';

class SubscriptionController extends GetxController {
  final plans = <SubscriptionPlanModel>[].obs;
  final isLoading = false.obs;
  final selectedPlanIndex = 0.obs;
  final errorMessage = ''.obs;

  // Active Subscription State
  final isSubscribed = false.obs;
  final activePlanName = ''.obs;
  final activeProductId = ''.obs;

  // RevenueCat packages backing the plans
  final List<Package> _rcPackages = [];
  final isStoreLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _syncActiveState();
    ever(UserService.to.isPremium, (_) => _syncActiveState());
    ever(RevenueCatService.to.customerInfo, (_) => _syncActiveState());
    fetchPlans();
  }

  void _syncActiveState() {
    final rc = RevenueCatService.to;
    final userService = UserService.to;
    final ent = rc.activeEntitlement;

    if (ent != null && ent.isActive) {
      isSubscribed.value = true;
      activeProductId.value = ent.productIdentifier;
      final prodId = ent.productIdentifier.toLowerCase();
      activePlanName.value = prodId.contains('year')
          ? '1 Year'
          : prodId.contains('month')
              ? '1 Month'
              : '1 Week';
    } else if (userService.isPremium.value && !userService.isTrial) {
      isSubscribed.value = true;
      activeProductId.value = userService.subscriptionId.value;
      activePlanName.value = userService.subscriptionPlan.value.isNotEmpty
          ? userService.subscriptionPlan.value
          : 'Premium';
    } else {
      isSubscribed.value = false;
      activePlanName.value = '';
      activeProductId.value = '';
    }
  }

  Future<void> fetchPlans() async {
    isLoading.value = true;
    isStoreLoading.value = true;
    errorMessage.value = '';
    try {
      final rc = RevenueCatService.to;
      await rc.refreshCustomerInfo();
      final packages = await rc.fetchOfferings();

      _rcPackages
        ..clear()
        ..addAll(packages);

      final localPlans = <SubscriptionPlanModel>[];
      for (final pkg in packages) {
        final product = pkg.storeProduct;
        final String duration;
        final String name;
        switch (pkg.packageType) {
          case PackageType.weekly:
            duration = 'WEEKLY';
            name = '1 Week';
            break;
          case PackageType.monthly:
            duration = 'MONTHLY';
            name = '1 Month';
            break;
          case PackageType.annual:
            duration = 'YEARLY';
            name = '1 Year';
            break;
          default:
            final idLower = product.identifier.toLowerCase();
            if (idLower.contains('year')) {
              duration = 'YEARLY';
              name = '1 Year';
            } else if (idLower.contains('month')) {
              duration = 'MONTHLY';
              name = '1 Month';
            } else {
              duration = 'WEEKLY';
              name = '1 Week';
            }
        }

        localPlans.add(
          SubscriptionPlanModel(
            id: pkg.identifier,
            name: name,
            description: product.description.isNotEmpty
                ? product.description
                : '$name Subscription',
            price: product.price,
            currency: product.currencyCode.isNotEmpty
                ? product.currencyCode
                : 'USD',
            duration: duration,
            productId: product.identifier,
          ),
        );
      }

      if (localPlans.isEmpty) {
        errorMessage.value = rc.lastError.value.isNotEmpty
            ? rc.lastError.value
            : 'no_product_found'.tr;
      }

      plans.assignAll(localPlans);

      if (activeProductId.value.isNotEmpty) {
        final activeIndex = plans.indexWhere(
          (p) =>
              p.productId == activeProductId.value ||
              p.id == activeProductId.value,
        );
        if (activeIndex != -1) {
          selectedPlanIndex.value = activeIndex;
        }
      }
    } catch (e) {
      errorMessage.value = e.toString();
      debugPrint('[SubscriptionController] fetchPlans error: $e');
    } finally {
      isStoreLoading.value = false;
      isLoading.value = false;
    }
  }

  String getPlanPriceString(SubscriptionPlanModel plan, int index) {
    if (index >= 0 && index < _rcPackages.length) {
      return _rcPackages[index].storeProduct.priceString;
    }
    final price = plan.price ?? 0.0;
    final curr = plan.currency ?? 'USD';
    return '$curr ${price.toStringAsFixed(2)}';
  }

  String getLocalizedPlanName(SubscriptionPlanModel plan, int index) {
    final dur = plan.duration?.toUpperCase() ?? '';
    if (dur.contains('WEEK')) return 'plan_1_week'.tr;
    if (dur.contains('MONTH')) return 'plan_1_month'.tr;
    if (dur.contains('YEAR')) return 'plan_1_year'.tr;
    return plan.name ?? 'Premium';
  }

  String getWeeklySubtitle(SubscriptionPlanModel plan, int index) {
    final dur = plan.duration?.toUpperCase() ?? '';
    final price = (index >= 0 && index < _rcPackages.length)
        ? _rcPackages[index].storeProduct.price
        : (plan.price ?? 0.0);
    final curr = (index >= 0 && index < _rcPackages.length)
        ? _rcPackages[index].storeProduct.currencyCode
        : (plan.currency ?? 'USD');
    if (dur.contains('MONTH') && price > 0) {
      return '$curr ${(price / 4.33).toStringAsFixed(2)} ${'per_week'.tr}';
    }
    if (dur.contains('YEAR') && price > 0) {
      return '$curr ${(price / 52).toStringAsFixed(2)} ${'per_week'.tr}';
    }
    return '';
  }

  String getNextBillingDate() {
    final ent = RevenueCatService.to.activeEntitlement;
    if (ent != null && ent.isActive && ent.expirationDate != null) {
      final parsed = DateTime.tryParse(ent.expirationDate!);
      if (parsed != null) {
        return DateFormat('dd MMM, yyyy').format(parsed.toLocal());
      }
    }

    if (plans.isEmpty ||
        selectedPlanIndex.value < 0 ||
        selectedPlanIndex.value >= plans.length) {
      return '';
    }

    final plan = plans[selectedPlanIndex.value];
    final duration = plan.duration?.toUpperCase() ?? '';
    final id = plan.id?.toLowerCase() ?? '';
    final now = DateTime.now();

    DateTime nextDate;
    if (duration.contains('WEEK') || id.contains('weekly')) {
      nextDate = now.add(const Duration(days: 7));
    } else if (duration.contains('MONTH') || id.contains('monthly')) {
      nextDate = DateTime(now.year, now.month + 1, now.day);
    } else if (duration.contains('YEAR') || id.contains('yearly')) {
      nextDate = DateTime(now.year + 1, now.month, now.day);
    } else {
      nextDate = DateTime(now.year, now.month + 1, now.day);
    }

    return DateFormat('dd MMM, yyyy').format(nextDate);
  }

  void selectPlan(int index) {
    selectedPlanIndex.value = index;
  }

  Future<void> subscribe() async {
    if (plans.isEmpty ||
        selectedPlanIndex.value < 0 ||
        selectedPlanIndex.value >= _rcPackages.length) {
      return;
    }

    final pkg = _rcPackages[selectedPlanIndex.value];
    isLoading.value = true;
    try {
      final success = await RevenueCatService.to.purchasePackage(pkg);
      _syncActiveState();
      if (success) {
        Get.snackbar(
          'Success',
          'Subscription activated successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
      }
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        Get.snackbar(
          'Cancelled',
          'Purchase was cancelled by user.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Error',
          e.message ?? 'Purchase failed. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> restorePurchases() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final restored = await RevenueCatService.to.restorePurchases();
      _syncActiveState();
      if (restored) {
        Get.snackbar(
          'Restore Purchases',
          'Subscription restored successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Restore Purchases',
          'no_active_subscription_found'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Restore failed: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> manageSubscription() async {
    try {
      final Uri uri = GetPlatform.isIOS
          ? Uri.parse('https://apps.apple.com/account/subscriptions')
          : Uri.parse('https://play.google.com/store/account/subscriptions');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar('Error', 'Unable to open store subscriptions page.');
      }
    } catch (e) {
      Get.snackbar('Error', 'Could not open subscriptions: $e');
    }
  }
}
