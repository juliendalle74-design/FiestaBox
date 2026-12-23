import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VipPurchaseService {
  static const String kWeeklyId = 'fiestabox_vip_weekly';
  static const String kMonthlyId = 'fiestabox_vip_monthly';
  static const String kYearlyId = 'fiestabox_vip_yearly';
  static const String kLifetimeId = 'fiestabox_vip_lifetime';

  static const Set<String> kAllProductIds = {
    kWeeklyId,
    kMonthlyId,
    kYearlyId,
    kLifetimeId,
  };

  static const String _kPremiumKey = 'is_premium';
  static const String _kPremiumExpiryKey = 'vip_expiry_ms';

  final InAppPurchase _iap = InAppPurchase.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Timer? _expiryTimer;

  void Function(bool isVip)? onVipStatusChanged;
  void Function(String message)? onMessage;

  User? get currentUser => _auth.currentUser;
  bool get isSignedIn => _auth.currentUser != null;

  Future<void> initialize({
    required void Function(bool isVip) onVipStatusChanged,
    void Function(String message)? onMessage,
  }) async {
    this.onVipStatusChanged = onVipStatusChanged;
    this.onMessage = onMessage;

    // Si l'utilisateur est déjà connecté sur Firebase, on synchronise son statut VIP depuis le serveur
    if (isSignedIn) {
      await syncVipFromServer();
    } else {
      await checkExpiration();
    }

    if (kIsWeb) return;

    final available = await _iap.isAvailable();
    if (!available) return;

    _subscription?.cancel();
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (_) => onMessage?.call('Erreur lors de la vérification du compte.'),
    );
  }

  /// Connexion Google (sur le Web, ouvre une popup native sans package supplémentaire)
  Future<bool> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        await _auth.signInWithPopup(provider);
      } else {
        onMessage?.call('Utilise la connexion par email sur mobile.');
        return false;
      }
      await syncVipFromServer();
      return _auth.currentUser != null;
    } catch (_) {
      onMessage?.call('Connexion Google annulée ou échouée.');
      return false;
    }
  }

  /// Connexion ou création de compte par Email / Mot de passe
  Future<bool> signInOrCreateWithEmail(String email, String password) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || password.length < 6) {
      onMessage?.call('Email valide et mot de passe (6 car. min.) requis.');
      return false;
    }
    try {
      await _auth.signInWithEmailAndPassword(email: cleanEmail, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        try {
          await _auth.createUserWithEmailAndPassword(email: cleanEmail, password: password);
        } on FirebaseAuthException catch (e2) {
          onMessage?.call(e2.message ?? 'Impossible de créer le compte.');
          return false;
        }
      } else {
        onMessage?.call(e.message ?? 'Erreur de connexion.');
        return false;
      }
    }
    await syncVipFromServer();
    return _auth.currentUser != null;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _saveVip(false, expiryMs: 0);
    onVipStatusChanged?.call(false);
  }

  /// Lit le statut VIP depuis Firestore pour le compte connecté
  Future<bool> syncVipFromServer() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      final snap = await _firestore.collection('users').doc(user.uid).get();
      if (!snap.exists) {
        await _saveVip(false, expiryMs: 0);
        onVipStatusChanged?.call(false);
        return false;
      }

      final data = snap.data() ?? <String, dynamic>{};
      final bool isVip = data['isVip'] == true;
      final rawExpiry = data['vipExpiryMs'];
      final int expiryMs = rawExpiry is num ? rawExpiry.toInt() : 0;

      if (!isVip || (expiryMs > 0 && DateTime.now().millisecondsSinceEpoch >= expiryMs)) {
        await _saveVip(false, expiryMs: 0);
        onVipStatusChanged?.call(false);
        return false;
      }

      await _saveVip(true, expiryMs: expiryMs);
      onVipStatusChanged?.call(true);
      return true;
    } catch (_) {
      return checkExpiration();
    }
  }

  /// Programme le retrait automatique du VIP en direct à la date exacte d'expiration.
  void _scheduleExpiryTimer(int expiryMs) {
    _expiryTimer?.cancel();
    if (expiryMs <= 0) return;

    final remainingMs = expiryMs - DateTime.now().millisecondsSinceEpoch;
    if (remainingMs <= 0) {
      checkExpiration();
      return;
    }

    // Limite de sécurité pour éviter un dépassement sur des durées très longues (ex: 30 jours)
    const int maxDelayMs = 2147483647;
    if (remainingMs <= maxDelayMs) {
      _expiryTimer = Timer(Duration(milliseconds: remainingMs), () {
        checkExpiration();
      });
    }
  }

  /// Vérifie la date d'expiration enregistrée localement.
  /// - expiryMs == 0 ou absent => à vie (ne retire jamais le VIP)
  /// - expiryMs > 0 et dépassé => retire automatiquement le VIP
  Future<bool> checkExpiration() async {
    final prefs = await SharedPreferences.getInstance();
    final isPremium = prefs.getBool(_kPremiumKey) ?? false;
    if (!isPremium) return false;

    final expiryMs = prefs.getInt(_kPremiumExpiryKey) ?? 0;
    if (expiryMs > 0 && DateTime.now().millisecondsSinceEpoch >= expiryMs) {
      _expiryTimer?.cancel();
      await prefs.setBool(_kPremiumKey, false);
      await prefs.remove(_kPremiumExpiryKey);
      onVipStatusChanged?.call(false);
      onMessage?.call('Ton accès VIP temporaire a expiré.');
      return false;
    }

    if (expiryMs > 0) {
      _scheduleExpiryTimer(expiryMs);
    }
    return true;
  }

  Future<List<ProductDetails>> loadProducts() async {
    if (kIsWeb) return [];
    final available = await _iap.isAvailable();
    if (!available) return [];
    final response = await _iap.queryProductDetails(kAllProductIds);
    return response.productDetails;
  }

  Future<bool> buyByProductId(String productId) async {
    if (kIsWeb) {
      onMessage?.call('Sur la version web, utilise un code VIP.');
      return false;
    }

    final products = await loadProducts();
    final match = products.where((p) => p.id == productId).toList();
    if (match.isEmpty) {
      onMessage?.call('Offre indisponible sur le store pour le moment.');
      return false;
    }

    final param = PurchaseParam(productDetails: match.first);
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<bool> restorePurchases() async {
    if (kIsWeb) {
      onMessage?.call('La restauration est disponible sur mobile uniquement.');
      return false;
    }
    final available = await _iap.isAvailable();
    if (!available) {
      onMessage?.call('Boutique indisponible pour le moment.');
      return false;
    }
    await _iap.restorePurchases();
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kPremiumKey) ?? false;
  }

  /// Valide un code VIP à usage unique via Firebase Firestore et le lie au compte connecté.
  /// Dans Firestore -> collection "vip_codes" -> document ID = CODE en MAJUSCULES :
  ///   - days (number)    : 1, 7, 30, ou 0 pour à vie
  ///   - seconds (number) : optionnel, pour les tests (ex: 30)
  ///   - used (bool)      : false
  Future<bool> redeemVipCode(String rawCode) async {
    final user = _auth.currentUser;
    if (user == null) {
      onMessage?.call('Connecte-toi d’abord pour sauvegarder ton code VIP.');
      return false;
    }

    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      onMessage?.call('Entre un code VIP valide.');
      return false;
    }

    try {
      final docRef = _firestore.collection('vip_codes').doc(code);
      final snap = await docRef.get();

      if (!snap.exists) {
        onMessage?.call('Code VIP introuvable.');
        return false;
      }

      final Map<String, dynamic> data = snap.data() ?? <String, dynamic>{};
      if (data['used'] == true) {
        onMessage?.call('Ce code VIP a déjà été utilisé.');
        return false;
      }

      final rawDays = data['days'];
      final rawSeconds = data['seconds'];
      final int days = rawDays is num ? rawDays.toInt() : 0;
      final int seconds = rawSeconds is num ? rawSeconds.toInt() : 0;

      int expiryMs = 0;
      if (seconds > 0) {
        expiryMs = DateTime.now()
            .add(Duration(seconds: seconds))
            .millisecondsSinceEpoch;
      } else if (days > 0) {
        expiryMs = DateTime.now()
            .add(Duration(days: days))
            .millisecondsSinceEpoch;
      }

      // 1. Marque le code comme utilisé par ce compte
      await docRef.update({
        'used': true,
        'usedAt': FieldValue.serverTimestamp(),
        'usedBy': user.uid,
      });

      // 2. Sauvegarde le VIP sur le compte Firebase (récupérable sur tous les appareils)
      await _firestore.collection('users').doc(user.uid).set({
        'isVip': true,
        'vipExpiryMs': expiryMs,
        'email': user.email,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await _saveVip(true, expiryMs: expiryMs);

      if (seconds > 0) {
        onMessage?.call('Code activé : VIP valable $seconds secondes (test) ✨');
      } else if (days <= 0) {
        onMessage?.call('Code activé : VIP à vie lié à ton compte ✨');
      } else {
        onMessage?.call(
          'Code activé : VIP valable $days jour${days > 1 ? 's' : ''} ✨',
        );
      }

      onVipStatusChanged?.call(true);
      return true;
    } catch (_) {
      onMessage?.call('Erreur lors de la vérification du code.');
      return false;
    }
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        if (kAllProductIds.contains(purchase.productID)) {
          await _saveVip(true, expiryMs: 0);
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

  Future<void> _saveVip(bool value, {int expiryMs = 0}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPremiumKey, value);
    if (value && expiryMs > 0) {
      await prefs.setInt(_kPremiumExpiryKey, expiryMs);
      _scheduleExpiryTimer(expiryMs);
    } else {
      _expiryTimer?.cancel();
      await prefs.remove(_kPremiumExpiryKey);
    }
  }

  void dispose() {
    _expiryTimer?.cancel();
    _subscription?.cancel();
  }
}