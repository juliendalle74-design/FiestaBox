import 'dart:math' as math;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ad_helper.dart';
import 'fiesta_feedback.dart';
import 'game_stats_service.dart';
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

  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  InterstitialAd? _interstitialAd;

  late AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _loadPremiumStatus();
    if (!kIsWeb) {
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
      _loadAds();
    }
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  Future<void> _loadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();
    await GameStatsService.loadAll();
    if (mounted) {
      setState(() {
        _isPremium = kIsWeb || (prefs.getBool('is_premium') ?? false);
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
          _isBannerLoaded = false;
        }
      });
    }
  }

  void _loadAds() {
    if (_isPremium || kIsWeb) return;
    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted) setState(() => _isBannerLoaded = true);
        },
        onAdFailedToLoad: (ad, err) => ad.dispose(),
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
    if (!_isPremium && _interstitialAd != null && !kIsWeb) {
      _interstitialAd!.show();
      _interstitialAd = null;
      _loadAds();
    }
  }

  @override
  void dispose() {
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
          onRequirePremium: () {
            Navigator.pop(context); // Ferme les paramètres
            _openPaywall();         // Ouvre le Paywall
          },
          onRestoreSuccess: () => _setPremiumStatus(true),
        ),
      ),
    );
  }

  void _openPaywall() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaywallPage(
          season: _season,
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

  @override
  Widget build(BuildContext context) {
    final List games = [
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
        'rules':
            'À tour de rôle, chaque joueur choisit entre :\n\n• VÉRITÉ : répondre honnêtement à une question embarrassante ou sans filtre.\n• ACTION : réaliser un défi loufoque ou épicé devant tout le monde.\n\nRefuser un défi ou mentir ? C’est la pénalité immédiate !'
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
        'rules':
            'Deux dilemmes impossibles s’affichent à l’écran.\n\n1. Au compte de 3, tout le monde vote en levant la main ou en pointant du doigt.\n2. Le groupe en minorité boit le nombre de gorgées indiqué.\n3. En cas d’égalité parfaite, tout le monde trinque et boit !'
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
        'rules':
            'Un thème s’affiche à l’écran et le chronomètre de 5 secondes démarre.\n\n• Le joueur désigné doit citer 3 réponses valables avant la fin du temps.\n• Si les autres joueurs ne valident pas une réponse ou si le temps est écoulé, c’est perdu !'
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
        'rules':
            'Chaque joueur reçoit secrètement un mot sur le téléphone.\n\n• Les Civils ont tous le même mot.\n• L’Undercover a un mot très proche.\n• À tour de rôle, donnez un indice (un seul mot) sans être trop évident.\n• Votez pour éliminer le suspect jusqu’à démasquer l’imposteur !'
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
        'rules':
            'Un premier défi s’affiche à l’écran.\n\n• Soit tu l’acceptes immédiatement et tu gagnes la manche.\n• Soit tu choisis « L’Autre » pour tenter ta chance… mais tu devras obligatoirement faire le deuxième défi (souvent pire) !'
      },
      {
        'key': 'tremie',
        'title': 'Le Trémie',
        'subtitle': 'Le jeu de dés où la Trémie cumule.',
        'icon': '🎲',
        'asset': 'assets/images/games/tremie.png',
        'isPro': true,
        'players': '3+ joueurs',
        'category': 'Dés',
        'screen': const TremieSetupScreen(),
        'rules':
            'Un jeu de dés dynamique où le compteur de la Trémie grimpe à chaque tour.\n\n• Les 1 et les 2 ajoutent des gorgées dans la Trémie.\n• Faites un 3 pour tout déclencher et faire boire la personne de votre choix !\n• Les autres combinaisons imposent des règles spéciales.'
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
        'rules':
            'Lancez les 2 dés à tour de rôle et appliquez la règle affichée.\n\n• Total 7 : tout le monde lève le bras en criant « Bizkit ! », le dernier boit.\n• Doubles : distribuez des gorgées ou inventez une nouvelle règle qui durera toute la partie.\n• Un 3 vous désigne comme le Bizkit.'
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
        'rules':
            'Chaque joueur mémorise ses 4 cartes face cachée.\n\n• Une pyramide de cartes est retournée étage par étage.\n• Si vous avez la même valeur (ou si vous bluffez), distribuez les gorgées de l’étage !\n• Si quelqu’un crie « Menteur ! », celui qui a tort boit le double.'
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
        'rules':
            'Tentez de faire grimper votre cagnotte de gorgées.\n\n• À chaque réussite, vous pouvez sécuriser et distribuer vos gorgées.\n• Ou alors tenter le « Quitte ou Double » : si ça passe, la mise double ; si ça échoue, vous buvez tout !'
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
        'rules':
            'Traversez une ligne droite de 7 cartes face cachée.\n\n• À chaque étape, devinez si la prochaine carte est Plus Haute ou Plus Basse.\n• Une seule erreur et c’est le crash : vous buvez le nombre de cartes parcourues et vous repartez de zéro !'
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
        'rules':
            '22 cartes sont disposées en cercle sur la table (1 au centre, 7 autour, puis 14 autour).\n\nTouche la zone où tu veux lancer ton jeton ! S’il touche une carte, applique la règle :\n\n• 2 à 5 : tu bois le nombre de gorgées indiqué\n• 6 à 8 : tu distribues le nombre de gorgées\n• 9 : le joueur d’avant boit 2 gorgées\n• 10 : tu bois et tu rejoues\n• Valet : le joueur d’après boit 2 gorgées\n• Dame : tout le monde boit\n• Roi : invente une règle\n• As : cul sec !\n• Aucune carte touchée : tu bois 1 gorgée !'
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
        'rules':
            'Un joueur joue le rôle du Dealer et tire une carte secrète.\n\n• Chaque joueur a 2 essais pour deviner la valeur de la carte.\n• Après le 1er essai, l’app indique si c’est Plus ou Moins.\n• Trouvé au 1er essai : le Dealer boit 5 gorgées. Au 2e essai : 3 gorgées.\n• Raté : le joueur boit la différence entre son dernier choix et la vraie carte.\n• Après 3 échecs d’affilée, le Dealer passe la main !'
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
        'rules':
            'Le début d’une chanson culte s’affiche à l’écran.\n\n• Le joueur désigné doit chanter la suite exacte de mémoire.\n• Appuyez sur « Révéler les paroles » pour vérifier.\n• En cas d’erreur ou de trou de mémoire, il boit le nombre de gorgées indiqué !'
      },
      {
        'key': 'blind_test',
        'title': 'Blind Test',
        'subtitle': 'Thèmes, chrono 10s et duel d’équipes ou individuel.',
        'icon': '🎧',
        'asset': 'assets/images/games/blind_test.png',
        'isPro': false,
        'players': '2+ joueurs',
        'category': 'Musique',
        'screen': const BlindTestScreen(),
        'rules':
            'Formez deux équipes (A et B).\n\n• Un thème musical s’affiche : lancez un son sur Spotify / YouTube ou fredonnez-le.\n• Appuyez sur « Chrono 20s » : la première équipe qui trouve le titre ou l’artiste marque +1 point.\n• L’équipe qui perd la manche boit 3 gorgées !'
      },
      {
        'key': 'kinito',
        'title': 'Kinito',
        'subtitle': '2 dés sous le gobelet : bluff ou vérité.',
        'icon': '🎲',
        'asset': 'assets/images/games/kinito.png',
        'isPro': false,
        'players': '2+ joueurs',
        'category': 'Bluff',
        'screen': const KinitoSetupScreen(),
        'rules':
            '1. Lance les 2 dés en secret sous le gobelet.\n\n'
            '2. Annonce ton score (tu peux dire la vérité OU bluffer), mais tu dois toujours annoncer égal ou plus fort que le joueur précédent.\n\n'
            '3. Le joueur suivant choisit :\n'
            '• « J\'y crois » : il relance et doit faire mieux ou égal.\n'
            '• « Menteur ! » : on soulève le gobelet. Si c\'était un bluff, le menteur boit ; si c\'était vrai, celui qui a douté boit !\n\n'
            'Ordre des scores : 31 < 32 < 41 < ... < 65 < Doubles (11 à 66) < 21 (Kinito !).'
      },
    ];

    final sortedGames = [...games]..sort((a, b) {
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
            // IMAGE DE FOND DE SAISON PLEIN ÉCRAN (.jpg)
            Positioned.fill(
              child: Image.asset(
                _season.backgroundAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            // VOILE DISCRET POUR GARDER LES TEXTES & CARTES LISIBLES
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
                              'assets/images/FiestaBox.png',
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
                          onTap: _openPaywall,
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

                  // BANDEAU DE SAISON DYNAMIQUE (.jpg) — CLIQUABLE
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: GestureDetector(
                      onTap: () {
                        _showInterstitialAd();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SeasonEventSetupScreen(season: _season),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          height: 128,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: _season.primary.withValues(alpha: 0.55)),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                _season.bannerAsset,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(color: _season.surface),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      _season.background.withValues(alpha: 0.88),
                                      _season.background.withValues(alpha: 0.35),
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _season.primary.withValues(alpha: 0.25),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: _season.primary.withValues(alpha: 0.55)),
                                      ),
                                      child: Text(
                                        '${_season.icon}  ${_season.badgeText}',
                                        style: TextStyle(
                                          color: _season.accentText,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Mode ${_season.name}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _season.subtitle,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.85),
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                right: 14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _season.primary,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'JOUER',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      SizedBox(width: 2),
                                      Icon(Icons.play_arrow_rounded, color: Colors.black, size: 15),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // BANDEAU PACKS D'AMBIANCE (VIP)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: GestureDetector(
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
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFFACC15).withValues(alpha: 0.18),
                              _season.surface.withValues(alpha: 0.92),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFFACC15).withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFACC15).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Center(
                                child: Text('👑', style: TextStyle(fontSize: 22)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Packs d’ambiance',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Pirate, Football, Casino & plus...',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.72),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFACC15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _isPremium ? Icons.play_arrow_rounded : Icons.lock_rounded,
                                    color: Colors.black,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    _isPremium ? 'VOIR' : 'VIP',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.6,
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

                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 14, 22, 8),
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
    final playCount = GameStatsService.getPlayCount(gameKey);

    return Scaffold(
      backgroundColor: season.background,
      body: Stack(
        children: [
          // GRANDE IMAGE EN ARRIÈRE-PLAN EN HAUT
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
          // DÉGRADÉ QUI FOND L'IMAGE DANS LE THÈME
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
          // CONTENU DE LA PAGE
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // BOUTON RETOUR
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
                        // INFOS RAPIDES (JOUEURS, CATÉGORIE, PARTIES)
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
                        // NOTATION EN ÉTOILES (1 SEUL VOTE PAR JEU, MODIFIABLE)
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
                            Text(
                              userRating == 0
                                  ? 'Noter ce jeu'
                                  : 'Ta note : $userRating/5',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // RÈGLES DÉTAILLÉES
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
                              Text(
                                game['rules'],
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 14.5,
                                  height: 1.55,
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
                // BOUTON LANCER LA PARTIE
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
                  // SOCLE 3D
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
                  // CARTE COMPLÈTE : IMAGE EN HAUT + PETIT MESSAGE EN BAS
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
                                              widget.rating.toStringAsFixed(1),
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
                            // PETIT MESSAGE D'EXPLICATION EN BAS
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

// =======================================================
// VRAIE PAGE PAYWALL
// =======================================================
class PaywallPage extends StatefulWidget {
  final SeasonConfig season;
  final VoidCallback onSuccessUnlock;

  const PaywallPage({super.key, required this.season, required this.onSuccessUnlock});

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  int _selectedPlanIndex = 2;

  @override
  Widget build(BuildContext context) {
    final s = widget.season;
    final plans = [
      {'title': 'Hebdomadaire', 'price': '2,99 €', 'badge': null, 'savings': null},
      {'title': 'Mensuel', 'price': '5,99 €', 'badge': '-50%', 'savings': '1,49 € / semaine'},
      {'title': 'Annuel', 'price': '19,99 €', 'badge': 'MEILLEURE OFFRE', 'savings': '1,66 € / mois'},
    ];

    return Scaffold(
      backgroundColor: s.background,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            Text(
              'FIESTABOX VIP',
              style: TextStyle(color: s.primary, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.8),
            ),
            const SizedBox(height: 8),
            const Text(
              '3 jours gratuits',
              style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Tous les jeux, toutes les éditions saisonnières, sans publicité.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
            ),
            const SizedBox(height: 32),
            ...List.generate(plans.length, (index) {
              final plan = plans[index];
              final isSelected = _selectedPlanIndex == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedPlanIndex = index),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isSelected ? s.primary.withValues(alpha: 0.14) : s.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected ? s.primary : Colors.white.withValues(alpha: 0.08),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: isSelected ? s.primary : Colors.white30,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan['title']!,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                            if (plan['savings'] != null)
                              Text(
                                plan['savings']!,
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        plan['price']!,
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const Spacer(flex: 2),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: s.primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: widget.onSuccessUnlock,
                child: const Text(
                  'Commencer l’essai gratuit',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}