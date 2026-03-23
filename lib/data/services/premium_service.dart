import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class PremiumService {
  InAppPurchase? _inAppPurchase;
  final SharedPreferences _prefs;
  bool _isAvailable = false;
  final List<ProductDetails> _products = [];

  PremiumService(this._prefs) {
    try {
      _inAppPurchase = InAppPurchase.instance;
    } catch (e) {
      debugPrint('InAppPurchase not available: $e');
    }
  }

  bool get isPremium => _prefs.getBool(AppConstants.isPremiumKey) ?? false;

  Future<void> initialize() async {
    if (_inAppPurchase == null) return;
    try {
      _isAvailable = await _inAppPurchase!.isAvailable();
      if (!_isAvailable) return;

      await _loadProducts();
      await _restorePurchases();
    } catch (e) {
      debugPrint('PremiumService initialization failed: $e');
      _isAvailable = false;
    }
  }

  Future<void> _loadProducts() async {
    const productIds = {
      'premium_monthly',
      'premium_annual',
    };

    try {
      final response = await _inAppPurchase!.queryProductDetails(productIds);
      _products.clear();
      _products.addAll(response.productDetails);
    } catch (e) {
      debugPrint('Failed to load products: $e');
    }
  }

  Future<void> _restorePurchases() async {
    try {
      await _inAppPurchase!.restorePurchases();
    } catch (e) {
      debugPrint('Failed to restore purchases: $e');
    }
  }

  Future<bool> purchasePremium(String productId) async {
    if (!_isAvailable || _inAppPurchase == null) return false;

    final productIndex = _products.indexWhere((p) => p.id == productId);
    if (productIndex == -1) return false;

    final purchaseParam = PurchaseParam(productDetails: _products[productIndex]);
    try {
      return await _inAppPurchase!.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      debugPrint('Purchase failed: $e');
      return false;
    }
  }

  Future<void> handlePurchaseUpdate(PurchaseDetails purchase) async {
    if (purchase.status == PurchaseStatus.purchased ||
        purchase.status == PurchaseStatus.restored) {
      await _prefs.setBool(AppConstants.isPremiumKey, true);
    }

    if (purchase.pendingCompletePurchase && _inAppPurchase != null) {
      try {
        await _inAppPurchase!.completePurchase(purchase);
      } catch (e) {
        debugPrint('Failed to complete purchase: $e');
      }
    }
  }

  List<ProductDetails> get availableProducts => _products;

  Stream<List<PurchaseDetails>> get purchaseStream =>
      _inAppPurchase?.purchaseStream ?? const Stream.empty();
}
