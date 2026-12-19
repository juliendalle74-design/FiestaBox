import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VipPurchaseService {
  static const String kWeeklyId = 'fiestabox_vip_weekly';
  static const String kMonthlyId = 'fiestabox_vip_monthly';
  static const String kYearlyId = 'fiestabox_vip_yearly';

  static const Set<String> kAllProductIds = {
    kWeeklyId,
    kMonthlyId,
    kYearlyId,
  };

  static const String _kPremiumKey = 'is_premium';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  void Function(bool isVip)? onVipStatusChanged;
  void Function(String message)? onMessage;

  Future<void> initialize({
    required void Function(bool isVip) onVipStatusChanged,
    void Function(String message)? onMessage,
  }) async {
    this.onVipStatusChanged = onVipStatusChanged;
    this.onMessage = onMessage;

    final available = await _iap.isAvailable();
    if (!available) return;

    _subscription?.cancel();
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (_) => onMessage?.call('Erreur lors de la vérification du compte.'),
    );
  }

  Future<List<ProductDetails>> loadProducts() async {
    final available = await _iap.isAvailable();
    if (!available) return [];
    final response = await _iap.queryProductDetails(kAllProductIds);
    return response.productDetails;
  }

  Future<bool> buyProduct(ProductDetails product) async {
    final param = PurchaseParam(productDetails: product);
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restorePurchases() async {
    final available = await _iap.isAvailable();
    if (!available) {
      onMessage?.call('Boutique indisponible pour le moment.');
      return;
    }
    await _iap.restorePurchases();
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        if (kAllProductIds.contains(purchase.productID)) {
          await _saveVip(true);
          onVipStatusChanged?.call(true);
          onMessage?.call(
            purchase.status == PurchaseStatus.restored
                ? 'Accès VIP restauré !'
                : 'Bienvenue dans FiestaBox VIP ✨',
          );
        }
      } else if (purchase.status == PurchaseStatus.error) {
        onMessage?.call('Achat annulé ou échoué.');
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  Future<void> _saveVip(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPremiumKey, value);
  }

  void dispose() {
    _subscription?.cancel();
  }
}