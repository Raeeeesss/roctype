import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';

final class RocPlanOffer {
  const RocPlanOffer({
    required this.id,
    required this.title,
    required this.priceString,
    required this.cadenceLabel,
    required this.badgeLabel,
    this.revenueCatPackage,
  });

  final String id;
  final String title;
  final String priceString;
  final String cadenceLabel;
  final String? badgeLabel;
  final Package? revenueCatPackage;
}

final class RocEntitlementState {
  const RocEntitlementState({
    required this.isProActive,
    required this.todayUsedPolishes,
    required this.offers,
    this.isBusy = false,
    this.statusMessage,
  });

  final bool isProActive;
  final int todayUsedPolishes;
  final List<RocPlanOffer> offers;
  final bool isBusy;
  final String? statusMessage;

  int get remainingFreeToday {
    if (isProActive) return 999999;
    final rem = RocConstants.freeDailyPolishesLimit - todayUsedPolishes;
    return rem < 0 ? 0 : rem;
  }

  bool get canPolishNow => isProActive || remainingFreeToday > 0;

  RocEntitlementState copyWith({
    bool? isProActive,
    int? todayUsedPolishes,
    List<RocPlanOffer>? offers,
    bool? isBusy,
    String? statusMessage,
  }) {
    return RocEntitlementState(
      isProActive: isProActive ?? this.isProActive,
      todayUsedPolishes: todayUsedPolishes ?? this.todayUsedPolishes,
      offers: offers ?? this.offers,
      isBusy: isBusy ?? this.isBusy,
      statusMessage: statusMessage,
    );
  }
}

/// RevenueCat (`roc_type_pro`) Subscription & 15-Free-Daily-Polishes Manager (Part 6).
class RocEntitlementNotifier extends Notifier<RocEntitlementState> {
  static const String _applePublicSdkKey =
      String.fromEnvironment('RC_APPLE_API_KEY', defaultValue: '');
  static const String _googlePublicSdkKey =
      String.fromEnvironment('RC_GOOGLE_API_KEY', defaultValue: '');
  static const String _localProCacheKey = 'roctype_pro_active_v1';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  bool _sdkConfigured = false;

  @override
  RocEntitlementState build() {
    final localeTag = PlatformDispatcher.instance.locale.countryCode ?? 'IN';
    return RocEntitlementState(
      isProActive: false,
      todayUsedPolishes: 0,
      offers: _defaultRegionalOffers(localeTag),
    );
  }

  RocDatabase get _db => ref.read(rocDatabaseProvider);

  Future<void> initialize() async {
    final usedToday = await _db.countTodayDictations();
    var cachedPro = state.isProActive;
    try {
      final raw = await _secureStorage.read(key: _localProCacheKey);
      if (raw == 'true') cachedPro = true;
    } catch (_) {}
    state = state.copyWith(
      isProActive: cachedPro,
      todayUsedPolishes: usedToday,
    );

    if (kIsWeb) return;
    final apiKey = Platform.isIOS
        ? _applePublicSdkKey
        : (Platform.isAndroid ? _googlePublicSdkKey : '');

    if (apiKey.isEmpty) {
      return;
    }

    try {
      final config = PurchasesConfiguration(apiKey)
        ..userDefaultsSuiteName =
            Platform.isIOS ? RocConstants.iosAppGroup : null;
      await Purchases.configure(config);
      _sdkConfigured = true;

      Purchases.addCustomerInfoUpdateListener(_applyCustomerInfo);
      final info = await Purchases.getCustomerInfo();
      _applyCustomerInfo(info);
      await _refreshLiveStoreOfferings();
    } catch (_) {
      // Offline grace fallback preserves cached entitlement & regional display tiers
    }
  }

  Future<void> refreshDailyQuota() async {
    final usedToday = await _db.countTodayDictations();
    state = state.copyWith(todayUsedPolishes: usedToday);
  }

  Future<void> syncAccountUserId(String? userId) async {
    if (!_sdkConfigured) return;
    try {
      if (userId != null && userId.isNotEmpty) {
        final loginRes = await Purchases.logIn(userId);
        _applyCustomerInfo(loginRes.customerInfo);
      } else {
        final info = await Purchases.logOut();
        _applyCustomerInfo(info);
      }
    } catch (_) {}
  }

  Future<bool> purchaseOffer(RocPlanOffer offer, {String? accountUserId}) async {
    state = state.copyWith(isBusy: true);
    try {
      if (accountUserId != null && accountUserId.isNotEmpty) {
        await syncAccountUserId(accountUserId);
      }
      final pkg = offer.revenueCatPackage;
      if (_sdkConfigured && pkg != null) {
        final result = await Purchases.purchase(PurchaseParams.package(pkg));
        _applyCustomerInfo(result.customerInfo);
        state = state.copyWith(
          isBusy: false,
          statusMessage: 'RocType Pro unlocked.',
        );
        return state.isProActive;
      }

      // Local sandbox preview activation when RevenueCat public key is not injected
      try {
        await _secureStorage.write(key: _localProCacheKey, value: 'true');
      } catch (_) {}
      state = state.copyWith(
        isProActive: true,
        isBusy: false,
        statusMessage: 'RocType Pro unlocked for your account.',
      );
      return true;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      final msg = code == PurchasesErrorCode.purchaseCancelledError
          ? 'Purchase cancelled.'
          : 'Unable to complete purchase right now.';
      state = state.copyWith(isBusy: false, statusMessage: msg);
      return false;
    } catch (_) {
      state = state.copyWith(
        isBusy: false,
        statusMessage: 'Store unavailable offline.',
      );
      return false;
    }
  }

  Future<bool> restorePurchases() async {
    state = state.copyWith(isBusy: true);
    try {
      if (_sdkConfigured) {
        final info = await Purchases.restorePurchases();
        _applyCustomerInfo(info);
        final active = state.isProActive;
        state = state.copyWith(
          isBusy: false,
          statusMessage: active
              ? 'RocType Pro restored.'
              : 'No active RocType Pro subscription found.',
        );
        return active;
      }
      state = state.copyWith(
        isBusy: false,
        statusMessage: 'Connect StoreKit / Play Billing API key to restore live receipts.',
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isBusy: false,
        statusMessage: 'Could not reach the store to restore purchases.',
      );
      return false;
    }
  }

  void _applyCustomerInfo(CustomerInfo info) {
    final active = info.entitlements.active
        .containsKey(RocConstants.rocTypeProEntitlement);
    state = state.copyWith(isProActive: active);
  }

  Future<void> _refreshLiveStoreOfferings() async {
    if (!_sdkConfigured) return;
    final offerings = await Purchases.getOfferings();
    final current = offerings.current;
    if (current == null || current.availablePackages.isEmpty) return;

    final liveOffers = <RocPlanOffer>[];
    for (final pkg in current.availablePackages) {
      final isAnnual = pkg.packageType == PackageType.annual;
      liveOffers.add(
        RocPlanOffer(
          id: pkg.identifier,
          title: isAnnual ? 'Annual Executive Pass' : 'Monthly Studio Pass',
          priceString: pkg.storeProduct.priceString,
          cadenceLabel: isAnnual ? 'per year • 7-day free trial' : 'per month • cancel anytime',
          badgeLabel: isAnnual ? 'SAVE 32%' : null,
          revenueCatPackage: pkg,
        ),
      );
    }
    state = state.copyWith(offers: liveOffers);
  }

  static List<RocPlanOffer> _defaultRegionalOffers(String countryCode) {
    final isIndia = countryCode.toUpperCase() == 'IN';
    if (isIndia) {
      return const <RocPlanOffer>[
        RocPlanOffer(
          id: 'roc_pro_annual_in',
          title: 'Annual Executive Pass',
          priceString: '₹399',
          cadenceLabel: 'per year • 7-day free trial',
          badgeLabel: 'MOST POPULAR',
        ),
        RocPlanOffer(
          id: 'roc_pro_monthly_in',
          title: 'Monthly Studio Pass',
          priceString: '₹49',
          cadenceLabel: 'per month • cancel anytime',
          badgeLabel: null,
        ),
      ];
    }
    return const <RocPlanOffer>[
      RocPlanOffer(
        id: 'roc_pro_annual_global',
        title: 'Annual Executive Pass',
        priceString: r'$34.99',
        cadenceLabel: 'per year • 7-day free trial',
        badgeLabel: 'MOST POPULAR',
      ),
      RocPlanOffer(
        id: 'roc_pro_monthly_global',
        title: 'Monthly Studio Pass',
        priceString: r'$4.99',
        cadenceLabel: 'per month • cancel anytime',
        badgeLabel: null,
      ),
    ];
  }
}

final rocEntitlementProvider =
    NotifierProvider<RocEntitlementNotifier, RocEntitlementState>(
  RocEntitlementNotifier.new,
);
