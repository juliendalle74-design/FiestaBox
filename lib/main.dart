import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Pour kIsWeb
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ad_helper.dart';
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

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    await MobileAds.instance.initialize();
  }
  runApp(const FiestaBoxApp());
}

class FiestaBoxApp extends StatelessWidget {
  const FiestaBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FiestaBox',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF07040E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF0080),
          secondary: Color(0xFF00F0FF),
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

class _HomeScreenState extends State<HomeScreen> {
  bool _isPremium = false;
  final String _currentLang = 'FR';

  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  InterstitialAd? _interstitialAd;

  @override
  void initState() {
    super.initState();
    _loadPremiumStatus();
    if (!kIsWeb) {
      _loadAds();
    }
  }

  Future<void> _loadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isPremium = kIsWeb || (prefs.getBool('is_premium') ?? false);
    });
  }

  Future<void> _setPremiumStatus(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_premium', value);
    setState(() {
      _isPremium = value;
      if (_isPremium) {
        _bannerAd?.dispose();
        _isBannerLoaded = false;
      }
    });
  }

  void _loadAds() {
    if (_isPremium || kIsWeb) return;

    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted) {
            setState(() {
              _isBannerLoaded = true;
            });
          }
        },
        onAdFailedToLoad: (ad, err) {
          ad.dispose();
        },
      ),
    )..load();

    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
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
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _openPaywall(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PaywallBottomSheet(
        lang: _currentLang,
        onSuccessUnlock: () {
          _setPremiumStatus(true);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '🎉 Bienvenue dans FiestaBox VIP ! Plus de pubs & tous les jeux débloqués.',
              ),
              backgroundColor: Color(0xFF10B981),
            ),
          );
        },
      ),
    );
  }

  void _openSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF160F2D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: Color(0xFF332059), width: 2),
        ),
        title: const Row(
          children: [
            Icon(Icons.settings_rounded, color: Color(0xFFFF0080)),
            SizedBox(width: 10),
            Text(
              'Paramètres',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              tileColor: Colors.white.withValues(alpha: 0.05),
              leading: const Icon(Icons.restore_rounded, color: Color(0xFFFFB800)),
              title: const Text(
                'Restaurer mes achats',
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Vérification des achats Google Play...'),
                    backgroundColor: Color(0xFF00F0FF),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              tileColor: Colors.white.withValues(alpha: 0.05),
              leading: const Icon(Icons.card_membership_rounded, color: Color(0xFF10B981)),
              title: const Text(
                'Gérer mon abonnement',
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF160F2D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: const BorderSide(color: Color(0xFF332059)),
                    ),
                    title: const Text(
                      'Abonnement',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    content: const Text(
                      'Pour annuler ou modifier votre abonnement, rendez-vous dans les paramètres de votre compte Play Store.',
                      style: TextStyle(color: Colors.white70),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK', style: TextStyle(color: Color(0xFFFF0080), fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Fermer',
              style: TextStyle(color: Color(0xFFFF0080), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showRulesDialog(BuildContext context, Map<String, dynamic> game) {
    final screenSize = MediaQuery.of(context).size;
    final Color themeColor = game['color'];
    final bool isLocked = game['isPro'] == true && !_isPremium;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            width: screenSize.width * 0.88,
            constraints: BoxConstraints(maxHeight: screenSize.height * 0.75),
            decoration: BoxDecoration(
              color: const Color(0xFF140D28).withValues(alpha: 0.98),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: Colors.white,
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: themeColor.withValues(alpha: 0.5),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [themeColor.withValues(alpha: 0.35), Colors.transparent],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E143B),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: themeColor.withValues(alpha: 0.6),
                              blurRadius: 15,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(game['icon'], style: const TextStyle(fontSize: 30)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              game['title'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "RÈGLES ET DÉROULEMENT",
                              style: TextStyle(
                                color: themeColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 26),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Text(
                          game['rules'],
                          style: const TextStyle(
                            color: Color(0xFFE2E0F0),
                            fontSize: 14.5,
                            height: 1.55,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        elevation: 8,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        if (isLocked) {
                          _openPaywall(context);
                        } else {
                          _showInterstitialAd();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => game['screen']),
                          );
                        }
                      },
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isLocked
                                ? [const Color(0xFFFF0080), const Color(0xFFFF7A00)]
                                : [themeColor, const Color(0xFF00F0FF)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isLocked ? 'DÉBLOQUER 3 JOURS GRATUITS' : 'JOUER MAINTENANT',
                                style: TextStyle(
                                  color: isLocked ? Colors.white : Colors.black,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                isLocked ? Icons.lock_open_rounded : Icons.play_arrow_rounded,
                                color: isLocked ? Colors.white : Colors.black,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final double logoHeight = screenSize.height * 0.085;

    final List<Map<String, dynamic>> games = [
      {
        'title': 'Action / Vérité',
        'subtitle': 'Des défis épicés ou des vérités qui font boire.',
        'icon': '🔥',
        'tag': 'HOT 🔥',
        'color': const Color(0xFFFF0080),
        'gradient': [const Color(0xFFFF0080), const Color(0xFF3B0066)],
        'isPro': false,
        'screen': const TruthOrDareSetupScreen(),
        'rules': 'Chaque joueur choisit entre dire une vérité embarrassante ou faire une action loufoque.'
      },
      {
        'title': 'Tu préfères ?',
        'subtitle': 'Votez tous ! La minorité doit boire ses gorgées.',
        'icon': '🤷‍♂️',
        'tag': 'POPULAIRE',
        'color': const Color(0xFFFFB800),
        'gradient': [const Color(0xFFFFB800), const Color(0xFF882200)],
        'isPro': false,
        'screen': const TuPreferesScreen(),
        'rules': 'Deux dilemmes apparaissent. Pointés du doigt, la minorité prend des gorgées !'
      },
      {
        'title': 'Le Chrono 5s',
        'subtitle': '3 réponses en 5 secondes ou c\'est la sentence !',
        'icon': '⏱️',
        'tag': 'RAPIDE ⚡',
        'color': const Color(0xFFA855F7),
        'gradient': [const Color(0xFFA855F7), const Color(0xFF220066)],
        'isPro': false,
        'screen': const ChronoScreen(),
        'rules': 'Cite 3 choses du thème en moins de 5 secondes !'
      },
      {
        'title': 'Undercover',
        'subtitle': 'Démasquez l\'imposteur caché parmi les civils !',
        'icon': '🕵️‍♂️',
        'tag': 'INCONTOURNABLE',
        'color': const Color(0xFF00F0FF),
        'gradient': [const Color(0xFF00F0FF), const Color(0xFF003388)],
        'isPro': true,
        'screen': const UndercoverSetupScreen(),
        'rules': 'Donnez des indices sans révéler votre mot secret pour trouver l\'imposteur !'
      },
      {
        'title': 'Ce Défi ou L\'Autre',
        'subtitle': 'Accepte le défi ou prends le risque de tenter l\'autre !',
        'icon': '🎭',
        'tag': 'NOUVEAU ✨',
        'color': const Color(0xFFFF5722),
        'gradient': [const Color(0xFFFF5722), const Color(0xFF660022)],
        'isPro': true,
        'screen': const DefiOuLautreSetupScreen(),
        'rules': 'Fais le premier défi ou choisis l\'autre au risque d\'avoir pire !'
      },
      {
        'title': 'Le Trémie',
        'subtitle': 'Le jeu de dés rythmé où la Trémie accumule tout.',
        'icon': '🎲',
        'tag': 'AMBIANCE',
        'color': const Color(0xFFFF7A00),
        'gradient': [const Color(0xFFFF7A00), const Color(0xFF550022)],
        'isPro': true,
        'screen': const TremieSetupScreen(),
        'rules': 'Les 1 et 2 remplissent la Trémie, faites un 3 pour tout faire boire !'
      },
      {
        'title': 'Le Bizkit',
        'subtitle': 'Dés, règles dynamiques et créations libres.',
        'icon': '🍻',
        'tag': 'SOIRÉE 🍻',
        'color': const Color(0xFF10B981),
        'gradient': [const Color(0xFF10B981), const Color(0xFF003322)],
        'isPro': true,
        'screen': const BizkitSetupScreen(),
        'rules': 'Lancez les dés, appliquez les règles des doubles ou créez de nouvelles lois.'
      },
      {
        'title': 'La Pyramide',
        'subtitle': '4 cartes en main, devinettes et bluff pur.',
        'icon': '🃏',
        'tag': 'BLUFF 😈',
        'color': const Color(0xFFEF4444),
        'gradient': [const Color(0xFFEF4444), const Color(0xFF440044)],
        'isPro': true,
        'screen': const PyramideScreen(),
        'rules': 'Mémorisez vos cartes, donnez des gorgées ou bluffez vos amis !'
      },
      {
        'title': 'Quitte ou Double',
        'subtitle': 'Prends des risques pour doubler ou prends tout !',
        'icon': '💰',
        'tag': 'RISQUÉ 🎯',
        'color': const Color(0xFFFACE15),
        'gradient': [const Color(0xFFFACE15), const Color(0xFF663300)],
        'isPro': true,
        'screen': const QuitteOuDoubleScreen(),
        'rules': 'Cumule des gorgées puis choisis de distribuer ou de tout doubler !'
      },
      {
        'title': 'L\'Autoroute',
        'subtitle': 'Devine plus haut/plus bas sans te crasher.',
        'icon': '🚗',
        'tag': 'CLASSIQUE',
        'color': const Color(0xFF3B82F6),
        'gradient': [const Color(0xFF3B82F6), const Color(0xFF001155)],
        'isPro': true,
        'screen': const AutorouteScreen(),
        'rules': 'Devine 7 cartes d\'affilée. La moindre erreur te renvoie au début !'
      },
      {
        'title': 'Cercle Maudit',
        'subtitle': 'Le Ring of Fire virtuel et son verre du Roi.',
        'icon': '🔮',
        'tag': 'RING OF FIRE',
        'color': const Color(0xFF8B5CF6),
        'gradient': [const Color(0xFF8B5CF6), const Color(0xFF440066)],
        'isPro': true,
        'screen': const CercleMauditScreen(),
        'rules': 'Piochez des cartes dans l\'anneau. Le 4ème Roi boit le verre central !'
      },
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF07040E),
        ),
        child: Stack(
          children: [
            // Lumière d'ambiance Magenta en haut à gauche
            Positioned(
              top: -60,
              left: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFF0080).withValues(alpha: 0.25),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF0080).withValues(alpha: 0.35),
                      blurRadius: 110,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
            // Lumière d'ambiance Cyan en bas à droite
            Positioned(
              bottom: -60,
              right: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00F0FF).withValues(alpha: 0.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00F0FF).withValues(alpha: 0.3),
                      blurRadius: 110,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Image.asset(
                              'assets/images/FiestaBox.png',
                              height: logoHeight,
                              fit: BoxFit.contain,
                              alignment: Alignment.centerLeft,
                              errorBuilder: (context, error, stackTrace) {
                                return ShaderMask(
                                  shaderCallback: (bounds) => const LinearGradient(
                                    colors: [Color(0xFFFF0080), Color(0xFF00F0FF)],
                                  ).createShader(bounds),
                                  child: const Text(
                                    'FiestaBox',
                                    style: TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white30, width: 1.5),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.settings_rounded, color: Colors.white, size: 24),
                            onPressed: () => _openSettingsDialog(context),
                            tooltip: 'Paramètres',
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => _openPaywall(context),
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _isPremium
                                    ? [const Color(0xFF10B981), const Color(0xFF059669)]
                                    : [const Color(0xFFFF0080), const Color(0xFF00F0FF)],
                              ),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: (_isPremium ? const Color(0xFF10B981) : const Color(0xFFFF0080)).withValues(alpha: 0.6),
                                  blurRadius: 15,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _isPremium ? Icons.verified_rounded : Icons.star_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  _isPremium ? "VIP" : "PRO ✨",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22.0),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 16,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF0080), Color(0xFF00F0FF)],
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'SÉLECTIONNE TON JEU',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Colors.white.withValues(alpha: 0.85),
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                      physics: const BouncingScrollPhysics(),
                      itemCount: games.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, index) {
                        final game = games[index];
                        final Color themeColor = game['color'];
                        final List<Color> gradientColors = game['gradient'];
                        final bool isLocked = game['isPro'] == true && !_isPremium;

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              if (isLocked) {
                                _openPaywall(context);
                              } else {
                                _showRulesDialog(context, game);
                              }
                            },
                            borderRadius: BorderRadius.circular(28),
                            child: Container(
                              padding: const EdgeInsets.all(2.5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                gradient: LinearGradient(
                                  colors: isLocked
                                      ? [Colors.white24, Colors.white10]
                                      : [Colors.white, themeColor.withValues(alpha: 0.8), Colors.white70],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isLocked ? Colors.transparent : themeColor).withValues(alpha: 0.45),
                                    blurRadius: 16,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isLocked
                                        ? [const Color(0xFF140E26), const Color(0xFF0B0716)]
                                        : [gradientColors[0].withValues(alpha: 0.85), gradientColors[1]],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Stack(
                                  children: [
                                    // SHINE / REFLET GLOSSY EN HAUT
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      right: 0,
                                      height: 60,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.white.withValues(alpha: 0.25),
                                              Colors.white.withValues(alpha: 0.0),
                                            ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // CONTENU INTERNE
                                    Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // TOP ROW (BADGE DE STYLE STICKER)
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              if (game['tag'] != null && !isLocked)
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black.withValues(alpha: 0.45),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(color: Colors.white24, width: 1),
                                                  ),
                                                  child: Text(
                                                    game['tag'],
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 8.5,
                                                      fontWeight: FontWeight.w900,
                                                      letterSpacing: 0.5,
                                                    ),
                                                  ),
                                                )
                                              else
                                                const SizedBox(),
                                              if (isLocked)
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    gradient: const LinearGradient(
                                                      colors: [Color(0xFFFF0080), Color(0xFFFF7A00)],
                                                    ),
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: Colors.white, width: 1),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: const Color(0xFFFF0080).withValues(alpha: 0.5),
                                                        blurRadius: 8,
                                                      ),
                                                    ],
                                                  ),
                                                  child: const Row(
                                                    children: [
                                                      Icon(Icons.lock_rounded, color: Colors.white, size: 11),
                                                      SizedBox(width: 3),
                                                      Text(
                                                        'PRO',
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 9.5,
                                                          fontWeight: FontWeight.w900,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const Spacer(),
                                          // PASTILLE EMOJI DYNAMIQUE
                                          Center(
                                            child: Container(
                                              width: 66,
                                              height: 66,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.black.withValues(alpha: 0.35),
                                                border: Border.all(
                                                  color: Colors.white.withValues(alpha: 0.8),
                                                  width: 2.5,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withValues(alpha: 0.5),
                                                    blurRadius: 15,
                                                    spreadRadius: 1,
                                                  ),
                                                ],
                                              ),
                                              child: Center(
                                                child: Text(
                                                  game['icon'],
                                                  style: const TextStyle(fontSize: 34),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          // TITRE DU JEU
                                          Text(
                                            game['title'],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          // SUBTITLE
                                          Text(
                                            game['subtitle'],
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.white.withValues(alpha: 0.82),
                                              height: 1.2,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          // BOUTON BOUT D'ACTION "JOUER ▶"
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(vertical: 6),
                                            decoration: BoxDecoration(
                                              color: isLocked
                                                  ? Colors.white.withValues(alpha: 0.12)
                                                  : Colors.white.withValues(alpha: 0.22),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors.white.withValues(alpha: 0.4),
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  isLocked ? 'DÉBLOQUER' : 'JOUER',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w900,
                                                    letterSpacing: 0.8,
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                Icon(
                                                  isLocked ? Icons.lock_rounded : Icons.play_arrow_rounded,
                                                  color: Colors.white,
                                                  size: 13,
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
                      },
                    ),
                  ),
                  if (!_isPremium && _isBannerLoaded && _bannerAd != null && !kIsWeb)
                    Container(
                      alignment: Alignment.center,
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

class PaywallBottomSheet extends StatefulWidget {
  final String lang;
  final VoidCallback onSuccessUnlock;

  const PaywallBottomSheet({super.key, required this.lang, required this.onSuccessUnlock});

  @override
  State<PaywallBottomSheet> createState() => _PaywallBottomSheetState();
}

class _PaywallBottomSheetState extends State<PaywallBottomSheet> {
  int _selectedPlanIndex = 2;

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> plans = [
      {
        'title': 'Hebdomadaire',
        'price': '2,99 €',
        'period': '/ semaine',
        'badge': null,
        'savings': null,
      },
      {
        'title': 'Mensuel',
        'price': '5,99 €',
        'period': '/ mois',
        'badge': 'ÉCONOMISE 50%',
        'savings': 'Soit 1,49 € / semaine',
      },
      {
        'title': 'Annuel',
        'price': '19,99 €',
        'period': '/ an',
        'badge': 'MEILLEURE OFFRE • -70%',
        'savings': 'Soit seulement 1,66 € / mois',
      },
    ];

    return Container(
      padding: const EdgeInsets.only(top: 24, left: 20, right: 20, bottom: 30),
      decoration: BoxDecoration(
        color: const Color(0xFF100924),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
        border: Border.all(color: Colors.white, width: 2.5),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            const Text(
              '👑 FIESTABOX VIP',
              style: TextStyle(
                color: Color(0xFFFF00A0),
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '3 Jours Gratuits 🎁',
              style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              'Accédez à tous les jeux, sans publicité, annulation facile en 1 clic.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
            ),
            const SizedBox(height: 24),
            Column(
              children: List.generate(plans.length, (index) {
                final plan = plans[index];
                final isSelected = _selectedPlanIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPlanIndex = index),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFFF00A0).withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isSelected ? const Color(0xFFFF00A0) : Colors.white12,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: isSelected ? const Color(0xFFFF00A0) : Colors.white38,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    plan['title'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (plan['badge'] != null) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF00A0),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        plan['badge'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                              if (plan['savings'] != null)
                                Text(
                                  plan['savings'],
                                  style: const TextStyle(
                                    color: Color(0xFF10B981),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          plan['price'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: widget.onSuccessUnlock,
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF00A0), Color(0xFF00E5FF)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    child: const Text(
                      'TESTER 3 JOURS GRATUITEMENT 🚀',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}