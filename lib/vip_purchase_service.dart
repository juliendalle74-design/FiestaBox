import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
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

  // Optionnel : sur Web, si vide, on utilise automatiquement l'origine du site (/api/log-vip).
  // Sur mobile/desktop, passe --dart-define=VIP_LOG_ENDPOINT=https://ton-domaine.vercel.app/api/log-vip
  static const String _kVipLogEndpoint = String.fromEnvironment(
    'VIP_LOG_ENDPOINT',
    defaultValue: '',
  );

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

    // Force les e-mails Firebase Auth (vérification, reset mot de passe) en français
    await _auth.setLanguageCode('fr');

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

  /// Connexion avec Email + Mot de passe (vérifie que l'adresse e-mail est confirmée)
  Future<bool> signInWithEmail(String email, String password) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || password.isEmpty) {
      onMessage?.call('Entre ton email et ton mot de passe.');
      return false;
    }

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        await user.reload();
        final refreshed = _auth.currentUser;
        if (refreshed != null && !refreshed.emailVerified) {
          await _auth.setLanguageCode('fr');
          await refreshed.sendEmailVerification();
          onMessage?.call(
            'Email non vérifié. Un nouveau lien vient d’être envoyé à $cleanEmail 📩',
          );
          return false;
        }
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        onMessage?.call('Email ou mot de passe incorrect.');
      } else {
        onMessage?.call(e.message ?? 'Erreur de connexion.');
      }
      return false;
    }

    await syncVipFromServer();
    return _auth.currentUser != null;
  }

  /// Inscription avec Nom, Prénom, Email et double mot de passe + envoi du mail de vérification
  Future<bool> registerWithEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final cleanFirst = firstName.trim();
    final cleanLast = lastName.trim();
    final cleanEmail = email.trim();

    if (cleanFirst.isEmpty || cleanLast.isEmpty) {
      onMessage?.call('Merci de renseigner ton prénom et ton nom.');
      return false;
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      onMessage?.call('Entre une adresse email valide.');
      return false;
    }
    if (password.length < 6) {
      onMessage?.call('Le mot de passe doit contenir au moins 6 caractères.');
      return false;
    }
    if (password != confirmPassword) {
      onMessage?.call('Les deux mots de passe ne correspondent pas.');
      return false;
    }

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        await user.updateDisplayName('$cleanFirst $cleanLast');
        await _firestore.collection('users').doc(user.uid).set({
          'firstName': cleanFirst,
          'lastName': cleanLast,
          'email': cleanEmail,
          'isVip': false,
          'vipExpiryMs': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        await _auth.setLanguageCode('fr');
        await user.sendEmailVerification();
      }
      onMessage?.call(
        'Compte créé ! Vérifie ta boîte mail (et tes spams) pour confirmer $cleanEmail avant de te connecter 📩',
      );
      return false; // On attend que l'e-mail soit vérifié
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        onMessage?.call('Cette adresse email est déjà utilisée. Connecte-toi.');
      } else {
        onMessage?.call(e.message ?? 'Impossible de créer le compte.');
      }
      return false;
    } catch (e) {
      onMessage?.call('Erreur : $e');
      return false;
    }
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

      if (!isVip ||
          (expiryMs > 0 && DateTime.now().millisecondsSinceEpoch >= expiryMs)) {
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

  void _scheduleExpiryTimer(int expiryMs) {
    _expiryTimer?.cancel();
    if (expiryMs <= 0) return;

    final remainingMs = expiryMs - DateTime.now().millisecondsSinceEpoch;
    if (remainingMs <= 0) {
      checkExpiration();
      return;
    }

    const int maxDelayMs = 2147483647;
    if (remainingMs <= maxDelayMs) {
      _expiryTimer = Timer(Duration(milliseconds: remainingMs), () {
        checkExpiration();
      });
    }
  }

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

  Uri? _resolveLogEndpoint() {
    final configured = _kVipLogEndpoint.trim();
    if (configured.isNotEmpty) {
      return Uri.tryParse(configured);
    }
    if (kIsWeb) {
      return Uri.base.resolve('/api/log-vip');
    }
    return null;
  }

  Future<void> _sendDiscordLog({
    required String title,
    required String description,
    int color = 0x1EC45C,
  }) async {
    final endpoint = _resolveLogEndpoint();
    if (endpoint == null) return;

    try {
      final user = _auth.currentUser;
      final idToken = user != null ? await user.getIdToken() : null;

      await http.post(
        endpoint,
        headers: {
          'Content-Type': 'application/json',
          if (idToken != null) 'Authorization': 'Bearer $idToken',
        },
        body: jsonEncode({
          'title': title,
          'description': description,
          'color': color,
        }),
      );
    } catch (_) {
      // On n'empêche jamais l'activation VIP si le log échoue
    }
  }

  /// Valide un code VIP à usage unique via Firebase Firestore et le lie au compte vérifié.
  Future<bool> redeemVipCode(String rawCode) async {
    final user = _auth.currentUser;
    if (user == null) {
      onMessage?.call('Connecte-toi d’abord pour sauvegarder ton code VIP.');
      return false;
    }

    await user.reload();
    final refreshedUser = _auth.currentUser;
    if (refreshedUser == null || !refreshedUser.emailVerified) {
      onMessage?.call(
        'Vérifie d’abord ton adresse email via le lien reçu dans ta boîte mail 📩',
      );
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
        'usedBy': refreshedUser.uid,
      });

      // 2. Sauvegarde le VIP sur le compte Firebase
      await _firestore.collection('users').doc(refreshedUser.uid).set({
        'isVip': true,
        'vipExpiryMs': expiryMs,
        'email': refreshedUser.email,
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

      final durationLabel = seconds > 0
          ? '$seconds s (test)'
          : (days <= 0 ? 'À vie' : '$days jour${days > 1 ? 's' : ''}');

      unawaited(
        _sendDiscordLog(
          title: '🔑 Code VIP activé',
          description:
              'Code : `$code`\n'
              'Durée : **$durationLabel**\n'
              'Utilisateur : `${refreshedUser.email ?? refreshedUser.uid}`',
        ),
      );

      return true;
    } catch (e) {
      onMessage?.call('Erreur : $e');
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