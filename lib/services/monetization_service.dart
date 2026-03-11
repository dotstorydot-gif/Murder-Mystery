import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// MonetizationService
/// Handles In-App Purchases (IAP) and persistence for owned content.
class MonetizationService {
  static final MonetizationService _instance = MonetizationService._internal();
  factory MonetizationService() => _instance;
  MonetizationService._internal();

  bool _isInitialized = false;
  late SharedPreferences _prefs;
  final Set<String> _ownedEpisodes = {};
  bool _isPremiumOwned = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    _prefs = await SharedPreferences.getInstance();
    
    // Load existing purchases
    final episodes = _prefs.getStringList('owned_episodes') ?? [];
    _ownedEpisodes.addAll(episodes);
    _isPremiumOwned = _prefs.getBool('is_premium_owned') ?? false;

    // TODO: Initialize real App Store/Play Store SDKs here (RevenueCat, etc.)
    
    _isInitialized = true;
    debugPrint('[MonetizationService] Initialized. Owned episodes: $_ownedEpisodes, Premium: $_isPremiumOwned');
  }

  // ─── Purchase Getters ───────────────────────────────────────────────────
  bool isEpisodeOwned(String id) => _ownedEpisodes.contains(id);
  bool get isPremiumOwned => _isPremiumOwned;

  // ─── Rewarded Ads ──────────────────────────────────────────────────────
  /// Show a rewarded ad. Returns true if the reward was granted.
  Future<bool> showRewardedAd({required VoidCallback onRewarded}) async {
    debugPrint('[MonetizationService] Showing rewarded ad (simulated)');
    await Future.delayed(const Duration(milliseconds: 1500));
    onRewarded();
    return true;
  }

  // ─── IAP Logic ─────────────────────────────────────────────────────────

  /// Purchase a hint pack.
  Future<bool> purchaseHintPack(int count) async {
    debugPrint('[MonetizationService] Purchase $count hints (simulated)');
    await Future.delayed(const Duration(milliseconds: 800));
    return true;
  }

  /// Purchase energy refill.
  Future<bool> purchaseEnergyRefill() async {
    debugPrint('[MonetizationService] Purchase energy refill (simulated)');
    await Future.delayed(const Duration(milliseconds: 800));
    return true;
  }

  /// Purchase premium feature (e.g., decryptor).
  Future<bool> purchasePremium() async {
    debugPrint('[MonetizationService] Purchasing premium feature (simulated)');
    await Future.delayed(const Duration(milliseconds: 1500));
    return true;
  }

  // ─── Analytics ─────────────────────────────────────────────────────────
  void trackEvent(String eventName, {Map<String, dynamic>? params}) {
    debugPrint('[Analytics] $eventName ${params ?? ''}');
  }
}

// ─── Production IAP Implementation (Instructional) ──────────────────────
/*
TO IMPLEMENT REAL PURCHASES:
1. Add 'purchases_flutter' (RevenueCat) or 'in_app_purchase' to pubspec.yaml.
2. For RevenueCat, swap the code in initialize() with:
   await Purchases.configure(PurchasesConfiguration("YOUR_APPLE_API_KEY"));
3. Swap purchaseHintPack with:
   final offerings = await Purchases.getOfferings();
   final package = offerings.current?.getPackage("com.murder.os.hints.small");
   if (package != null) await Purchases.purchasePackage(package);
*/

// Singleton global accessor
final monetization = MonetizationService();

// Singleton global accessor
final monetization = MonetizationService();
