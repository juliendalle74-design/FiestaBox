import 'dart:async';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ad_helper.dart';
import 'fiesta_feedback.dart';
import 'fiesta_mix/fiesta_mix_manager.dart';
import 'fiesta_mix/fiesta_mix_screen.dart';
import 'game_config_service.dart';
import 'game_rules.dart';
import 'game_stats_service.dart';
import 'paywall_page.dart';
import 'season_theme.dart';
import 'settings_page.dart';
import 'saisons/season_event_game.dart';
import 'packs_vip/vip_packs.dart';
import 'undercover/undercover.dart';
import 'action_verite/action_verite.dart';
import 'tu_preferes/tu_preferes.dart';
import 'chrono/chrono.dart';
import 'tremie/tremie.dart';
import 'bizkit/bizkit.dart';
import 'pyramide/pyramide.dart';
import 'quitte_ou_double/quitte_ou_double.dart';
import 'autoroute/autoroute.dart';
import 'cercle_maudit/cercle_maudit.dart';
import 'defi_ou_lautre/defi_ou_lautre.dart';
import 'vip_purchase_service.dart';
import 'dealer/dealer.dart';
import 'noblp/noblp_screen.dart';
import 'blind_test/blind_test.dart';
import 'kinito/kinito_screen.dart';
import 'roulette/roulette_screen.dart';
import 'bombe/bombe_screen.dart';
import 'tribunal/tribunal_screen.dart';

Map<String, dynamic> _asStringMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((k, v) => MapEntry(k.toString(), v));
  }
  return <String, dynamic>{};
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDS18aQ_8X42LSp6gus8B0GGpZHaUBMs1s",
      authDomain: "fiestabox-bc427.firebaseapp.com",
      projectId: "fiestabox-bc427",
      storageBucket: "fiestabox-bc427.firebasestorage.app",
      messagingSenderId: "860310773314",
      appId: "1:860310773314:web:98812400ab88e05f1517db",
      measurementId: "G-HJKGXQGVHM",
    ),
  );
  if (!kIsWeb) {
    await MobileAds.instance.initialize();
  }
  await FiestaFeedback.applyWakelock();
  runApp(const FiestaBoxApp());
}

class FiestaBoxApp extends StatelessWidget {
  const FiestaBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    final season = SeasonManager.getCurrentSeason();

    return MaterialApp(
      title: 'FiestaBox',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: season.background,
        colorScheme: ColorScheme.dark(
          primary: season.primary,
          secondary: season.secondary,
          surface: season.surface,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  bool _isPremium = false;
  final VipPurchaseService _vipService = VipPurchaseService();
  SeasonConfig get _season => SeasonManager.getCurrentSeason();

  StreamSubscription<User?>? _authSub;
  String? _lastAuthUid;

  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  InterstitialAd? _interstitialAd;
  int _gamesLaunchedSinceAd = 0;

  late AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _loadPremiumStatus();
    _vipService.initialize(
      onVipStatusChanged: (isVip) {
        if (mounted) _setPremiumStatus(isVip);
      },
      onMessage: (msg) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w700)),
            backgroundColor: _season.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
    _authSub = FirebaseAuth.instance.authStateChanges().listen(_handleAuthChanged);
    if (!kIsWeb) {
      _loadAds();
    }
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  Future<void> _handleAuthChanged(User? user) async {
    if (!mounted) return;

    if (user == null) {
      _lastAuthUid = null;
      await _setPremiumStatus(false);
      return;
    }

    if (_lastAuthUid != null && _lastAuthUid != user.uid) {
      await _setPremiumStatus(false);
    }
    _lastAuthUid = user.uid;

    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (!mounted) return;

      final data = snap.data();
      final bool isVipFlag = data?['isVip'] == true;
      final int expiryMs = (data?['vipExpiryMs'] as num?)?.toInt() ?? 0;
      final bool hasActiveVip =
          isVipFlag && (expiryMs == 0 || expiryMs > DateTime.now().millisecondsSinceEpoch);

      await _setPremiumStatus(hasActiveVip);
    } catch (_) {
      // Garde l'état local si Firestore est temporairement indisponible.
    }
  }

  Future<void> _loadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();
    await GameStatsService.loadAll();
    await GameConfigService.loadAll();
    final currentUser = FirebaseAuth.instance.currentUser;
    _lastAuthUid = currentUser?.uid;
    if (mounted) {
      setState(() {
        _isPremium = currentUser != null && (prefs.getBool('is_premium') ?? false);
      });
    }
  }

  Future<void> _setPremiumStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_premium', value);
    if (mounted) {
      setState(() {
        _isPremium = value;
        if (_isPremium) {
          _bannerAd?.dispose();
          _bannerAd = null;
          _isBannerLoaded = false;
        } else if (!kIsWeb && _bannerAd == null) {
          _loadAds();
        }
      });
    }
  }

  void _loadAds() {
    if (_isPremium || kIsWeb) return;
    _bannerAd?.dispose();
    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted) setState(() => _isBannerLoaded = true);
        },
        onAdFailedToLoad: (ad, err) {
          ad.dispose();
          if (mounted) {
            _bannerAd = null;
            _isBannerLoaded = false;
          }
        },
      ),
    )..load();

    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  void _showInterstitialAd() {
    if (_isPremium || kIsWeb) return;

    _gamesLaunchedSinceAd++;
    if (_gamesLaunchedSinceAd < 2) return; // 1 pub toutes les 2 parties

    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
      _gamesLaunchedSinceAd = 0;
      _loadAds();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _vipService.dispose();
    _ambientController.dispose();
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          season: _season,
          isPremium: _isPremium,
          vipService: _vipService,
          onRequirePremium: () {
            Navigator.pop(context); // Ferme les paramètres
            _openPaywall(); // Ouvre le Paywall
          },
          onRestoreSuccess: () => _setPremiumStatus(true),
          onVipChanged: (isVip) => _setPremiumStatus(isVip),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<bool> _ensureSignedInForVipCode() async {
    if (_vipService.isSignedIn) return true;

    final firstNameCtrl = TextEditingController();
    final lastNameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    bool isRegisterMode = false;
    final s = _season;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: s.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isRegisterMode ? '📝 Créer un compte' : '🔐 Connexion FiestaBox',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isRegisterMode
                      ? 'Inscris-toi pour lier ton VIP à ton compte et le retrouver sur tous tes appareils.'
                      : 'Connecte-toi pour lier ou récupérer ton code VIP.',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 14),
                if (!isRegisterMode) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        final ok = await _vipService.signInWithGoogle();
                        if (ctx.mounted) Navigator.pop(ctx, ok);
                      },
                      icon: const Icon(Icons.login_rounded, size: 18),
                      label: const Text(
                        'Continuer avec Google',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (isRegisterMode) ...[
                  TextField(
                    controller: firstNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Prénom',
                      hintStyle: TextStyle(color: Colors.white38),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: lastNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Nom',
                      hintStyle: TextStyle(color: Colors.white38),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Email',
                    hintStyle: TextStyle(color: Colors.white38),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Mot de passe (6 car. min.)',
                    hintStyle: TextStyle(color: Colors.white38),
                  ),
                ),
                if (isRegisterMode) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: confirmPassCtrl,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Confirmer le mot de passe',
                      hintStyle: TextStyle(color: Colors.white38),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setDialogState(() => isRegisterMode = !isRegisterMode),
                  child: Text(
                    isRegisterMode
                        ? 'Déjà un compte ? Se connecter'
                        : 'Pas encore de compte ? S’inscrire',
                    style: TextStyle(color: s.accentText, fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: s.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final bool ok = isRegisterMode
                    ? await _vipService.registerWithEmail(
                        firstName: firstNameCtrl.text,
                        lastName: lastNameCtrl.text,
                        email: emailCtrl.text,
                        password: passCtrl.text,
                        confirmPassword: confirmPassCtrl.text,
                      )
                    : await _vipService.signInWithEmail(
                        emailCtrl.text,
                        passCtrl.text,
                      );
                if (ctx.mounted) Navigator.pop(ctx, ok);
              },
              child: Text(
                isRegisterMode ? 'S’inscrire' : 'Connexion',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      firstNameCtrl.dispose();
      lastNameCtrl.dispose();
      emailCtrl.dispose();
      passCtrl.dispose();
      confirmPassCtrl.dispose();
    });

    return result == true;
  }

  void _openPaywall() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaywallPage(
          season: _season,
          onPurchasePlan: (plan) {
            final productId = switch (plan) {
              SubscriptionPlanId.weekly => VipPurchaseService.kWeeklyId,
              SubscriptionPlanId.monthly => VipPurchaseService.kMonthlyId,
              SubscriptionPlanId.yearly => VipPurchaseService.kYearlyId,
              SubscriptionPlanId.lifetime => VipPurchaseService.kLifetimeId,
            };
            return _vipService.buyByProductId(productId);
          },
          onRestorePurchases: _vipService.restorePurchases,
          onRedeemCode: _vipService.redeemVipCode,
          onEnsureSignedIn: kIsWeb ? _ensureSignedInForVipCode : null,
          onSuccessUnlock: () {
            _setPremiumStatus(true);
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Bienvenue dans FiestaBox VIP ✨'),
                backgroundColor: _season.primary,
              ),
            );
          },
        ),
      ),
    );
  }

  void _openGameDetail(Map<String, dynamic> game) {
    final bool isLocked = game['isPro'] == true && !_isPremium;
    if (isLocked) {
      _openPaywall();
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameDetailPage(
          season: _season,
          game: game,
          onPlay: () async {
            await GameStatsService.incrementPlay(game['key']);
            _showInterstitialAd();
            if (!mounted) return;
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => game['screen']),
            );
            if (mounted) setState(() {});
          },
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _openFiestaMix(List<Map<String, dynamic>> visibleGames) async {
    final canPlay = await FiestaMixManager.canStartFreeMix(
      isPremium: _isPremium,
    );
    if (!canPlay) {
      final remaining = await FiestaMixManager.timeUntilNextFreeMix();
      final formatted = FiestaMixManager.formatRemainingDuration(remaining);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Essai gratuit déjà utilisé ! Libération dans $formatted. Passe VIP pour jouer en illimité 👑',
          ),
          backgroundColor: _season.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _openPaywall();
      return;
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: '/fiesta_mix'),
        builder: (_) => FiestaMixScreen(
          season: _season,
          allGames: visibleGames,
          isPremium: _isPremium,
          onRequirePremium: _openPaywall,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> games = [
      {
        'key': 'action_verite',
        'title': 'Action / Vérité',
        'subtitle': 'Défis épicés ou vérités sans filtre.',
        'icon': '🔥',
        'asset': 'assets/images/games/action_verite.png',
        'isPro': false,
        'players': '2+ joueurs',
        'category': 'Défis',
        'screen': const TruthOrDareSetupScreen(),
      },
      {
        'key': 'tu_preferes',
        'title': 'Tu préfères ?',
        'subtitle': 'La minorité doit boire ses gorgées.',
        'icon': '🤷‍♂️',
        'asset': 'assets/images/games/tu_preferes.png',
        'isPro': false,
        'players': '3+ joueurs',
        'category': 'Dilemmes',
        'screen': const TuPreferesScreen(),
      },
      {
        'key': 'chrono',
        'title': 'Le Chrono 5s',
        'subtitle': '3 réponses en 5 secondes top chrono.',
        'icon': '⏱️',
        'asset': 'assets/images/games/chrono.png',
        'isPro': false,
        'players': '2+ joueurs',
        'category': 'Rapidité',
        'screen': const ChronoScreen(),
      },
      {
        'key': 'undercover',
        'title': 'Undercover',
        'subtitle': 'Démasquez l’imposteur parmi vous.',
        'icon': '🕵️‍♂️',
        'asset': 'assets/images/games/undercover.png',
        'isPro': true,
        'players': '3-12 joueurs',
        'category': 'Bluff',
        'screen': const UndercoverSetupScreen(),
      },
      {
        'key': 'defi_ou_lautre',
        'title': 'Ce Défi ou L\'Autre',
        'subtitle': 'Accepte ou tente l’inconnu.',
        'icon': '🎭',
        'asset': 'assets/images/games/defi_ou_lautre.png',
        'isPro': true,
        'players': '2+ joueurs',
        'category': 'Défis',
        'screen': const DefiOuLautreSetupScreen(),
      },
      {
        'key': 'tremie',
        'title': 'Le Trémie',
        'subtitle': 'Le jeu de dés où la Trémie cumule.',
        'icon': '🎲',
        'asset': 'assets/images/games/tremie.png',
        'isPro': false,
        'players': '3+ joueurs',
        'category': 'Dés',
        'screen': const TremieSetupScreen(),
      },
      {
        'key': 'bizkit',
        'title': 'Le Bizkit',
        'subtitle': 'Dés, règles et créations libres.',
        'icon': '🍻',
        'asset': 'assets/images/games/bizkit.png',
        'isPro': true,
        'players': '3+ joueurs',
        'category': 'Dés',
        'screen': const BizkitSetupScreen(),
      },
      {
        'key': 'pyramide',
        'title': 'La Pyramide',
        'subtitle': '4 cartes en main et bluff pur.',
        'icon': '🃏',
        'asset': 'assets/images/games/pyramide.png',
        'isPro': true,
        'players': '3+ joueurs',
        'category': 'Cartes',
        'screen': const PyramideScreen(),
      },
      {
        'key': 'quitte_ou_double',
        'title': 'Quitte ou Double',
        'subtitle': 'Prends des risques pour doubler.',
        'icon': '💰',
        'asset': 'assets/images/games/quitte_ou_double.png',
        'isPro': true,
        'players': '2+ joueurs',
        'category': 'Défis',
        'screen': const QuitteOuDoubleScreen(),
      },
      {
        'key': 'autoroute',
        'title': 'L\'Autoroute',
        'subtitle': 'Plus haut ou plus bas sans crash.',
        'icon': '🚗',
        'asset': 'assets/images/games/autoroute.png',
        'isPro': true,
        'players': '2+ joueurs',
        'category': 'Cartes',
        'screen': const AutorouteScreen(),
      },
      {
        'key': 'cercle_maudit',
        'title': 'Cercle Maudit',
        'subtitle': '22 cartes en cercle : lance ton jeton !',
        'icon': '🔮',
        'asset': 'assets/images/games/cercle_maudit.png',
        'isPro': true,
        'players': '2+ joueurs',
        'category': 'Cartes',
        'screen': const CercleMauditScreen(),
      },
      {
        'key': 'dealer',
        'title': 'Le Dealer',
        'subtitle': 'Plus ou moins en 2 essais.',
        'icon': '🃏',
        'asset': 'assets/images/games/dealer.png',
        'isPro': false,
        'players': '2+ joueurs',
        'category': 'Cartes',
        'screen': const DealerScreen(),
      },
      {
        'key': 'paroles',
        'title': 'N’oubliez pas les paroles',
        'subtitle': 'Complète le refrain sans te tromper.',
        'icon': '🎤',
        'asset': 'assets/images/games/paroles.png',
        'isPro': false,
        'players': '2+ joueurs',
        'category': 'Musique',
        'screen': const ParolesScreen(),
      },
      {
        'key': 'blind_test',
        'title': 'Blind Test',
        'subtitle': 'Thèmes, chrono 10s et duel d’équipes ou individuel.',
        'icon': '🎧',
        'asset': 'assets/images/games/blind_test.png',
        'isPro': true,
        'players': '2+ joueurs',
        'category': 'Musique',
        'screen': const BlindTestScreen(),
      },
      {
        'key': 'kinito',
        'title': 'Kinito',
        'subtitle': '2 dés sous le gobelet : bluff ou vérité.',
        'icon': '🎲',
        'asset': 'assets/images/games/kinito.png',
        'isPro': true,
        'players': '2+ joueurs',
        'category': 'Bluff',
        'screen': const KinitoSetupScreen(),
      },
      {
        'key': 'roulette',
        'title': 'Roulette de la Malédiction',
        'subtitle': 'Tourne la roue : gages, duels et gorgées !',
        'icon': '🎡',
        'asset': 'assets/images/games/roulette_card.png',
        'isPro': false,
        'players': '2+ joueurs',
        'category': 'Gages',
        'screen': const RouletteScreen(),
      },
      {
        'key': 'bombe',
        'title': 'La Bombe',
        'subtitle': 'Réponds vite et passe le téléphone avant BOUM !',
        'icon': '💣',
        'asset': 'assets/images/games/bombe_card.png',
        'isPro': true,
        'players': '2+ joueurs',
        'category': 'Rapidité',
        'screen': const BombeScreen(),
      },
      {
        'key': 'tribunal',
        'title': 'Le Tribunal',
        'subtitle': 'Plaide ta cause 20s : coupable ou innocent ?',
        'icon': '⚖️',
        'asset': 'assets/images/games/tribunal_card.png',
        'isPro': true,
        'players': '3+ joueurs',
        'category': 'Vote',
        'screen': const TribunalScreen(),
      },
    ];

    final List<Map<String, dynamic>> visibleGames = games
        .where((g) => GameConfigService.isEnabled(g['key'] as String))
        .map((g) {
          final map = _asStringMap(g);
          return <String, dynamic>{
            ...map,
            'isPro': GameConfigService.resolveIsPro(
              map['key'] as String,
              map['isPro'] == true,
            ),
          };
        })
        .toList();

    final sortedGames = [...visibleGames]..sort((a, b) {
      if (!_isPremium) {
        final aLocked = a['isPro'] == true ? 1 : 0;
        final bLocked = b['isPro'] == true ? 1 : 0;
        if (aLocked != bLocked) return aLocked.compareTo(bLocked);
      }

      final aFeatured = _season.featuredGameKeys.contains(a['key']) ? 0 : 1;
      final bFeatured = _season.featuredGameKeys.contains(b['key']) ? 0 : 1;
      if (aFeatured != bFeatured) return aFeatured.compareTo(bFeatured);

      final aPlays = GameStatsService.getPlayCount(a['key']);
      final bPlays = GameStatsService.getPlayCount(b['key']);
      if (aPlays != bPlays) return bPlays.compareTo(aPlays);

      final aRating = GameStatsService.getAverageRating(a['key']);
      final bRating = GameStatsService.getAverageRating(b['key']);
      return bRating.compareTo(aRating);
    });

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_season.background, _season.backgroundBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                _season.backgroundAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.15),
                      _season.backgroundBottom.withValues(alpha: 0.55),
                    ],
                  ),
                ),
              ),
            ),
            if (_season.showSnow)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _ambientController,
                    builder: (context, _) => CustomPaint(
                      painter: _SnowPainter(_ambientController.value),
                    ),
                  ),
                ),
              ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER : LOGO + PARAMÈTRES + PRO/VIP
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Image.asset(
                              'assets/images/fiestabox_banner.png',
                              height: 46,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Text(
                                'FiestaBox',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _openSettings,
                          icon: Icon(
                            Icons.settings_outlined,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () {
                            if (_isPremium) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Ton accès FiestaBox VIP est déjà actif ✨',
                                    style: TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  backgroundColor: _season.primary,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else {
                              _openPaywall();
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            decoration: BoxDecoration(
                              color: _isPremium
                                  ? Colors.black.withValues(alpha: 0.35)
                                  : _season.primary.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _isPremium
                                    ? Colors.white.withValues(alpha: 0.2)
                                    : _season.primary.withValues(alpha: 0.65),
                              ),
                            ),
                            child: Text(
                              _isPremium ? 'VIP ✓' : 'PRO',
                              style: TextStyle(
                                color: _isPremium ? Colors.white : _season.accentText,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 3 CARRÉS CÔTE À CÔTE : MIX • SAISON • VIP
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: _QuickSquareCard(
                            emoji: '🎲',
                            title: 'Mix',
                            badge: '${visibleGames.length} jeux',
                            bannerAsset: 'assets/images/mix_card.png',
                            accentColor: _season.primary,
                            surfaceColor: _season.surface,
                            onTap: () => _openFiestaMix(visibleGames),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickSquareCard(
                            emoji: _season.icon,
                            title: _season.name,
                            badge: 'Saison',
                            topBadge: SeasonCountdownPill(season: _season),
                            bannerAsset: _season.bannerAsset,
                            accentColor: _season.primary,
                            surfaceColor: _season.surface,
                            onTap: () {
                              _showInterstitialAd();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SeasonEventSetupScreen(season: _season),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickSquareCard(
                            emoji: '👑',
                            title: 'Packs VIP',
                            badge: _isPremium ? 'OUVRIR' : 'LOCK',
                            bannerAsset: 'assets/images/vip_packs_card.png',
                            accentColor: const Color(0xFFFACC15),
                            surfaceColor: _season.surface,
                            showLock: !_isPremium,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VipPacksPage(
                                    season: _season,
                                    isPremium: _isPremium,
                                    onRequirePremium: _openPaywall,
                                    onBeforeStartGame: _showInterstitialAd,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
                    child: Text(
                      'JEUX DISPONIBLES',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        shadows: const [Shadow(color: Colors.black54, blurRadius: 6)],
                      ),
                    ),
                  ),

                  // GRILLE DE CARTES 3D AVEC PETITE DESCRIPTION EN BAS
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      physics: const BouncingScrollPhysics(),
                      itemCount: sortedGames.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.96,
                      ),
                      itemBuilder: (context, index) {
                        final game = sortedGames[index];
                        final bool isLocked = game['isPro'] == true && !_isPremium;
                        final bool isFeatured = _season.featuredGameKeys.contains(game['key']);

                        return _Card3DModern(
                          season: _season,
                          title: game['title'],
                          subtitle: game['subtitle'],
                          icon: game['icon'],
                          assetPath: game['asset'],
                          isLocked: isLocked,
                          isFeatured: isFeatured,
                          badge: GameStatsService.getBadge(game['key']),
                          rating: GameStatsService.getAverageRating(game['key']),
                          ratingCount: GameStatsService.getRatingCount(game['key']),
                          onTap: () => _openGameDetail(game),
                        );
                      },
                    ),
                  ),

                  if (!_isPremium && _isBannerLoaded && _bannerAd != null && !kIsWeb)
                    SizedBox(
                      width: double.infinity,
                      height: _bannerAd!.size.height.toDouble(),
                      child: AdWidget(ad: _bannerAd!),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickSquareCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String badge;
  final Widget? topBadge;
  final Color accentColor;
  final Color surfaceColor;
  final String? bannerAsset;
  final bool showLock;
  final VoidCallback onTap;

  const _QuickSquareCard({
    required this.emoji,
    required this.title,
    required this.badge,
    this.topBadge,
    required this.accentColor,
    required this.surfaceColor,
    this.bannerAsset,
    this.showLock = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 1.0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
              color: surfaceColor.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.65),
                width: 1.4,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (bannerAsset != null)
                  Image.asset(
                    bannerAsset!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.38),
                        surfaceColor.withValues(alpha: 0.90),
                      ],
                    ),
                  ),
                ),
                if (topBadge != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: topBadge!,
                  ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (showLock) ...[
                              const Icon(Icons.lock_rounded, size: 11, color: Colors.black),
                              const SizedBox(width: 2),
                            ],
                            Text(
                              badge,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =======================================================
// PAGE DE DÉTAIL DU JEU (GRANDE IMAGE EN ARRIÈRE-PLAN)
// =======================================================
class GameDetailPage extends StatefulWidget {
  final SeasonConfig season;
  final Map<String, dynamic> game;
  final VoidCallback onPlay;

  const GameDetailPage({
    super.key,
    required this.season,
    required this.game,
    required this.onPlay,
  });

  @override
  State<GameDetailPage> createState() => _GameDetailPageState();
}

class _GameDetailPageState extends State<GameDetailPage> {
  @override
  Widget build(BuildContext context) {
    final season = widget.season;
    final game = widget.game;
    final gameKey = game['key'] as String;
    final userRating = GameStatsService.getUserRating(gameKey);
    final avgRating = GameStatsService.getAverageRating(gameKey);
    final ratingCount = GameStatsService.getRatingCount(gameKey);
    final playCount = GameStatsService.getPlayCount(gameKey);
    final ruleLines = GameRules.byKey[gameKey] ?? const [];

    return Scaffold(
      backgroundColor: season.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.44,
            child: Image.asset(
              game['asset'],
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: season.surface,
                child: Center(
                  child: Text(game['icon'], style: const TextStyle(fontSize: 80)),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.46,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    season.background.withValues(alpha: 0.55),
                    season.background,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.45),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                    ),
                  ),
                ),
                const Spacer(flex: 3),
                Expanded(
                  flex: 6,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game['title'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          game['subtitle'],
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            _InfoChip(
                              icon: Icons.group_rounded,
                              label: game['players'] ?? '2+ joueurs',
                              color: season.primary,
                            ),
                            if (game['category'] != null)
                              _InfoChip(
                                icon: Icons.category_rounded,
                                label: game['category'],
                                color: season.primary,
                              ),
                            if (playCount > 0)
                              _InfoChip(
                                icon: Icons.local_fire_department_rounded,
                                label: '$playCount partie${playCount > 1 ? 's' : ''}',
                                color: const Color(0xFFFFB800),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            ...List.generate(5, (i) {
                              final star = i + 1;
                              return GestureDetector(
                                onTap: () async {
                                  await GameStatsService.setUserRating(gameKey, star);
                                  if (mounted) setState(() {});
                                },
                                child: Icon(
                                  star <= userRating
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: const Color(0xFFFACC15),
                                  size: 28,
                                ),
                              );
                            }),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                userRating == 0
                                    ? (ratingCount > 0
                                        ? 'Noter (${avgRating.toStringAsFixed(1)}/5 • $ratingCount avis)'
                                        : 'Noter ce jeu')
                                    : 'Ta note : $userRating/5 ($ratingCount vote${ratingCount > 1 ? 's' : ''})',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: season.surface.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'COMMENT JOUER',
                                style: TextStyle(
                                  color: season.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...ruleLines.map(
                                (line) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    line.text,
                                    style: TextStyle(
                                      color: line.color ?? Colors.white.withValues(alpha: 0.9),
                                      fontSize: 14.5,
                                      fontWeight: line.bold ? FontWeight.w800 : FontWeight.normal,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: season.primary,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: widget.onPlay,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow_rounded, size: 26),
                          SizedBox(width: 6),
                          Text(
                            'LANCER LA PARTIE',
                            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// =======================================================
// CARTE 3D MODERNE (IMAGE + PETIT MESSAGE EN DESSOUS)
// =======================================================
class _Card3DModern extends StatefulWidget {
  final SeasonConfig season;
  final String title;
  final String subtitle;
  final String icon;
  final String assetPath;
  final bool isLocked;
  final bool isFeatured;
  final String? badge;
  final double rating;
  final int ratingCount;
  final VoidCallback onTap;

  const _Card3DModern({
    required this.season,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.assetPath,
    required this.isLocked,
    required this.isFeatured,
    this.badge,
    this.rating = 0,
    this.ratingCount = 0,
    required this.onTap,
  });

  @override
  State<_Card3DModern> createState() => _Card3DModernState();
}

class _Card3DModernState extends State<_Card3DModern> {
  double _rotateX = 0.0;
  double _rotateY = 0.0;
  bool _isPressed = false;

  void _updateTilt(Offset localPosition, Size size) {
    final dx = (localPosition.dx / size.width) - 0.5;
    final dy = (localPosition.dy / size.height) - 0.5;
    setState(() {
      _rotateY = dx * 0.22;
      _rotateX = -dy * 0.22;
    });
  }

  void _resetTilt() {
    setState(() {
      _rotateX = 0.0;
      _rotateY = 0.0;
      _isPressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const double depth = 6.0;
    final s = widget.season;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 0.0018)
          ..rotateX(_rotateX)
          ..rotateY(_rotateY)
          ..translate(0.0, _isPressed ? depth - 2 : 0.0);

        return MouseRegion(
          onHover: (e) => _updateTilt(e.localPosition, size),
          onExit: (_) => _resetTilt(),
          child: GestureDetector(
            onTapDown: (d) {
              setState(() => _isPressed = true);
              _updateTilt(d.localPosition, size);
            },
            onTapUp: (_) {
              _resetTilt();
              widget.onTap();
            },
            onTapCancel: _resetTilt,
            onPanUpdate: (d) => _updateTilt(d.localPosition, size),
            onPanEnd: (_) => _resetTilt(),
            child: TweenAnimationBuilder<Matrix4>(
              duration: Duration(milliseconds: _isPressed ? 70 : 200),
              curve: Curves.easeOutCubic,
              tween: Matrix4Tween(begin: transform, end: transform),
              builder: (context, matrix, child) => Transform(
                alignment: Alignment.center,
                transform: matrix,
                child: child,
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: depth,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: widget.isFeatured && !widget.isLocked
                            ? s.primary.withValues(alpha: 0.45)
                            : Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: depth,
                    child: Container(
                      decoration: BoxDecoration(
                        color: s.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: widget.isFeatured && !widget.isLocked
                              ? s.primary.withValues(alpha: 0.55)
                              : Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(19),
                        child: Column(
                          children: [
                            Expanded(
                              flex: 7,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    widget.assetPath,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: s.surface,
                                      child: Center(
                                        child: Text(widget.icon, style: const TextStyle(fontSize: 38)),
                                      ),
                                    ),
                                  ),
                                  if (widget.isLocked)
                                    Container(color: Colors.black.withValues(alpha: 0.45)),
                                  if (widget.badge != null)
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.72),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: s.primary.withValues(alpha: 0.7)),
                                        ),
                                        child: Text(
                                          widget.badge!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (widget.rating > 0)
                                    Positioned(
                                      bottom: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.78),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: const Color(0xFFFACC15).withValues(alpha: 0.7),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              color: Color(0xFFFACC15),
                                              size: 11,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              widget.ratingCount > 0
                                                  ? '${widget.rating.toStringAsFixed(1)} (${widget.ratingCount})'
                                                  : widget.rating.toStringAsFixed(1),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: widget.isLocked
                                        ? Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(alpha: 0.72),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: Colors.white24),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.lock_rounded, color: Colors.white, size: 11),
                                                SizedBox(width: 3),
                                                Text(
                                                  'PRO',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        : widget.isFeatured
                                            ? Container(
                                                padding: const EdgeInsets.all(5),
                                                decoration: BoxDecoration(
                                                  color: Colors.black.withValues(alpha: 0.55),
                                                  shape: BoxShape.circle,
                                                  border: Border.all(color: s.primary),
                                                ),
                                                child: Text(widget.season.icon, style: const TextStyle(fontSize: 10)),
                                              )
                                            : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                alignment: Alignment.centerLeft,
                                color: s.surface.withValues(alpha: 0.92),
                                child: Text(
                                  widget.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// =======================================================
// VRAIS FLOCONS DE NEIGE DESSINÉS (ÉTOILES À 6 BRANCHES)
// =======================================================
class _SnowPainter extends CustomPainter {
  final double progress;
  _SnowPainter(this.progress);

  void _drawSnowflake(Canvas canvas, Offset center, double radius, double angle, Paint paint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    for (int i = 0; i < 3; i++) {
      canvas.drawLine(Offset(-radius, 0), Offset(radius, 0), paint);
      canvas.rotate(math.pi / 3);
    }
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()..color = const Color(0xFFFFF0B8).withValues(alpha: 0.14);

    for (int i = 0; i < 22; i++) {
      final baseX = random.nextDouble() * size.width;
      final speed = 0.4 + random.nextDouble() * 0.8;
      final y = ((random.nextDouble() * size.height) + progress * size.height * speed) % size.height;
      final x = baseX + math.sin((progress * 2 * math.pi) + i) * 14;
      final radius = 4.0 + random.nextDouble() * 5.0;
      final angle = progress * 2 * math.pi * (i.isEven ? 1 : -1) + i;
      _drawSnowflake(canvas, Offset(x, y), radius, angle, linePaint);
    }

    for (int i = 0; i < 10; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.6;
      final pulse = 0.5 + 0.5 * math.sin(progress * 2 * math.pi + i);
      canvas.drawCircle(Offset(x, y), 6 + pulse * 6, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) => oldDelegate.progress != progress;
}