import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../season_theme.dart';
import '../game_end_screen.dart';

// ==========================================
// 0. UTILITAIRES PARTAGÉS (JOUEURS & THÈME)
// ==========================================
class _PyramideSavedPlayers {
  static const String _key = 'fiesta_saved_players';

  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  static Future<void> save(List<String> players) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, players);
  }
}

Future<SeasonConfig> _loadCurrentSeason() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('selected_season');
  if (saved != null) {
    final appSeason = AppSeason.values.firstWhere(
      (e) => e.name == saved,
      orElse: () => AppSeason.auto,
    );
    return SeasonManager.getSeason(appSeason);
  }
  return SeasonManager.getCurrentSeason();
}

// ==========================================
// 1. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class PyramideScreen extends StatefulWidget {
  const PyramideScreen({super.key});

  @override
  State<PyramideScreen> createState() => _PyramideScreenState();
}

class _PyramideScreenState extends State<PyramideScreen> {
  final List<String> _players = [];
  final TextEditingController _controller = TextEditingController();
  SeasonConfig _season = SeasonManager.getCurrentSeason();
  bool _isLoadingPlayers = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final season = await _loadCurrentSeason();
    final saved = await _PyramideSavedPlayers.load();
    if (!mounted) return;
    setState(() {
      _season = season;
      _players.addAll(saved);
      _isLoadingPlayers = false;
    });
  }

  Future<void> _addPlayer() async {
    final name = _controller.text.trim();
    if (name.isNotEmpty && !_players.contains(name)) {
      setState(() {
        _players.add(name);
        _controller.clear();
      });
      await _PyramideSavedPlayers.save(_players);
    }
  }

  Future<void> _removePlayer(int index) async {
    setState(() => _players.removeAt(index));
    await _PyramideSavedPlayers.save(_players);
  }

  Future<void> _clearAllPlayers() async {
    setState(() => _players.clear());
    await _PyramideSavedPlayers.save(_players);
  }

  Future<void> _startGame() async {
    if (_players.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Il faut au moins 2 joueurs pour jouer à la Pyramide !'),
          backgroundColor: _season.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    await _PyramideSavedPlayers.save(_players);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PyramideGameBoard(
          initialPlayers: _players,
          season: _season,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    return Scaffold(
      backgroundColor: s.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              s.backgroundAsset,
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
                    s.background.withValues(alpha: 0.65),
                    s.backgroundBottom.withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          '📐 La Pyramide',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                        ),
                      ),
                      if (_players.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white70),
                          tooltip: 'Vider la liste',
                          onPressed: _clearAllPlayers,
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'JOUEURS SAUVEGARDÉS',
                    style: TextStyle(
                      color: s.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: s.surface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: s.primary.withValues(alpha: 0.55)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              hintText: "Ajouter un prénom...",
                              hintStyle: TextStyle(color: Colors.white38),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _addPlayer(),
                          ),
                        ),
                        GestureDetector(
                          onTap: _addPlayer,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: [s.primary, s.secondary]),
                            ),
                            child: const Icon(Icons.add_rounded, color: Colors.black, size: 24),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _isLoadingPlayers
                        ? Center(child: CircularProgressIndicator(color: s.primary))
                        : _players.isEmpty
                            ? Center(
                                child: Text(
                                  'Ajoutez au moins 2 joueurs.\nIls seront mémorisés pour vos prochaines parties !',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.55), height: 1.4),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _players.length,
                                itemBuilder: (context, index) {
                                  final name = _players[index];
                                  final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                      color: s.surface.withValues(alpha: 0.88),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                                    ),
                                    child: ListTile(
                                      leading: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(colors: [s.primary, s.secondary]),
                                        ),
                                        child: Center(
                                          child: Text(
                                            initial,
                                            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 16),
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        name,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.close_rounded, color: Colors.white54),
                                        onPressed: () => _removePlayer(index),
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                  const SizedBox(height: 14),
                  _PyramideButton3D(
                    label: 'LANCER LA DISTRIBUTION 🎴',
                    color: s.primary,
                    textColor: Colors.black,
                    onTap: _startGame,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 2. MODÈLE DE CARTE
// ==========================================
class PlayingCard {
  final int value; // 2 à 14
  final String suit; // ♠️, ♥️, ♦️, ♣️
  bool isFlipped;

  PlayingCard({required this.value, required this.suit, this.isFlipped = false});

  String get rankText {
    switch (value) {
      case 11:
        return 'J';
      case 12:
        return 'Q';
      case 13:
        return 'K';
      case 14:
        return 'A';
      default:
        return value.toString();
    }
  }

  bool get isRed => suit == '♥️' || suit == '♦️';
  Color get suitColor => isRed ? const Color(0xFFEF4444) : const Color(0xFF1E293B);
}

// ==========================================
// 3. WIDGETS CARTES 3D
// ==========================================
class PremiumCardWidget extends StatelessWidget {
  final PlayingCard card;
  final bool isCurrent;
  final double width;
  final double height;
  final Color accentColor;

  const PremiumCardWidget({
    super.key,
    required this.card,
    this.isCurrent = false,
    this.width = 56.0,
    this.height = 80.0,
    this.accentColor = const Color(0xFF00F0FF),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: card.isFlipped ? const Color(0xFFFAFAFC) : const Color(0xFF1E1B4B),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCurrent
              ? accentColor
              : (card.isFlipped ? Colors.black12 : Colors.white.withValues(alpha: 0.45)),
          width: isCurrent ? 3.0 : 1.3,
        ),
        boxShadow: [
          if (isCurrent)
            BoxShadow(
              color: accentColor.withValues(alpha: 0.75),
              blurRadius: 16,
              spreadRadius: 1,
            )
          else
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: card.isFlipped
          ? Stack(
              children: [
                Positioned(
                  top: 4,
                  left: 5,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        card.rankText,
                        style: TextStyle(
                          color: card.suitColor,
                          fontSize: width * 0.25,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        card.suit,
                        style: TextStyle(fontSize: width * 0.20, height: 1.0),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: Text(
                    card.suit,
                    style: TextStyle(fontSize: width * 0.44),
                  ),
                ),
                Positioned(
                  bottom: 4,
                  right: 5,
                  child: RotatedBox(
                    quarterTurns: 2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          card.rankText,
                          style: TextStyle(
                            color: card.suitColor,
                            fontSize: width * 0.25,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                          ),
                        ),
                        Text(
                          card.suit,
                          style: TextStyle(fontSize: width * 0.20, height: 1.0),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                gradient: const LinearGradient(
                  colors: [Color(0xFF312E81), Color(0xFF1E1B4B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: accentColor.withValues(alpha: 0.4), width: 1),
              ),
              child: CustomPaint(
                painter: CardPatternPainter(color: accentColor),
              ),
            ),
    );
  }
}

class HeroDistributionCardWidget extends StatelessWidget {
  final PlayingCard? card;
  final Color accentColor;

  const HeroDistributionCardWidget({
    super.key,
    this.card,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isFlipped = card != null && card!.isFlipped;

    return LayoutBuilder(
      builder: (context, constraints) {
        double cardHeight = constraints.maxHeight > 0 ? min(constraints.maxHeight * 0.90, 340.0) : 280.0;
        double cardWidth = cardHeight * 0.68;

        if (cardWidth > constraints.maxWidth * 0.84) {
          cardWidth = constraints.maxWidth * 0.84;
          cardHeight = cardWidth / 0.68;
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          transitionBuilder: (Widget child, Animation<double> animation) {
            final rotate = Tween(begin: pi, end: 0.0).animate(animation);
            return AnimatedBuilder(
              animation: rotate,
              child: child,
              builder: (context, child) {
                final isBack = ValueKey(isFlipped) != child!.key;
                final value = isBack ? min(rotate.value, pi / 2) : rotate.value;
                return Transform(
                  transform: Matrix4.rotationY(value),
                  alignment: Alignment.center,
                  child: child,
                );
              },
            );
          },
          child: Container(
            key: ValueKey(isFlipped),
            width: cardWidth,
            height: cardHeight,
            decoration: BoxDecoration(
              color: isFlipped ? const Color(0xFFFAFAFC) : const Color(0xFF1E1B4B),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: accentColor,
                width: 3.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: isFlipped ? 0.55 : 0.3),
                  blurRadius: 28,
                  spreadRadius: 2,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: isFlipped
                ? Stack(
                    children: [
                      Positioned(
                        top: cardHeight * 0.06,
                        left: cardWidth * 0.08,
                        child: Column(
                          children: [
                            Text(
                              card!.rankText,
                              style: TextStyle(
                                color: card!.suitColor,
                                fontSize: cardWidth * 0.22,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              card!.suit,
                              style: TextStyle(fontSize: cardWidth * 0.17, height: 1.0),
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Text(
                          card!.suit,
                          style: TextStyle(fontSize: cardWidth * 0.48),
                        ),
                      ),
                      Positioned(
                        bottom: cardHeight * 0.06,
                        right: cardWidth * 0.08,
                        child: RotatedBox(
                          quarterTurns: 2,
                          child: Column(
                            children: [
                              Text(
                                card!.rankText,
                                style: TextStyle(
                                  color: card!.suitColor,
                                  fontSize: cardWidth * 0.22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                card!.suit,
                                style: TextStyle(fontSize: cardWidth * 0.17, height: 1.0),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF312E81), Color(0xFF0F172A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: accentColor.withValues(alpha: 0.45)),
                    ),
                    child: Stack(
                      children: [
                        CustomPaint(painter: CardPatternPainter(color: accentColor)),
                        Center(
                          child: Icon(Icons.style_rounded, color: accentColor, size: cardWidth * 0.38),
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

class CardPatternPainter extends CustomPainter {
  final Color color;
  CardPatternPainter({this.color = const Color(0xFFA855F7)});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const double step = 8.0;

    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), paint);
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// 4. MOTEUR DU JEU LA PYRAMIDE (3D)
// ==========================================
class PyramideGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;

  const PyramideGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
  });

  @override
  State<PyramideGameBoard> createState() => _PyramideGameBoardState();
}

class _PyramideGameBoardState extends State<PyramideGameBoard> {
  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};
  final Map<String, List<PlayingCard>> _playerHands = {};

  bool _isDistributionPhase = true;
  int _distribPlayerIndex = 0;
  int _distribQuestionStep = 0; // 0: Rouge/Noir, 1: +/-, 2: Int/Ext, 3: Atout

  PlayingCard? _currentDistribCard;
  bool _showingDistribResult = false;
  bool _isPlayerIntro = true;
  Timer? _introTimer;

  String? _toastMessage;
  Timer? _toastTimer;
  Timer? _dialogDelayTimer;

  late List<List<PlayingCard>> _pyramidLevels;
  int _currentLevel = 0;
  int _currentCardIndexInLevel = 0;

  String _actionMessage = "";
  String _subMessage = "";

  final List<String> _suits = ['♠️', '♥️', '♦️', '♣️'];

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
      _playerHands[p] = [];
    }
    _initGame();
  }

  @override
  void dispose() {
    _introTimer?.cancel();
    _toastTimer?.cancel();
    _dialogDelayTimer?.cancel();
    super.dispose();
  }

  void _startIntroTimer() {
    _introTimer?.cancel();
    setState(() => _isPlayerIntro = true);
    _introTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _isPlayerIntro = false);
    });
  }

  void _initGame() {
    final random = Random();

    _pyramidLevels = [];
    for (int level = 0; level < 5; level++) {
      int cardsCount = 5 - level;
      _pyramidLevels.add(
        List.generate(cardsCount, (_) {
          return PlayingCard(
            value: random.nextInt(13) + 2,
            suit: _suits[random.nextInt(4)],
            isFlipped: false,
          );
        }),
      );
    }

    _isDistributionPhase = true;
    _distribPlayerIndex = 0;
    _distribQuestionStep = 0;
    _currentDistribCard = null;
    _showingDistribResult = false;
    _updateDistributionMessage();
    _startIntroTimer();
  }

  void _finishGame() {
    _introTimer?.cancel();
    _toastTimer?.cancel();
    _dialogDelayTimer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameEndScreen(
          gameTitle: '📐 La Pyramide',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => PyramideGameBoard(
                  initialPlayers: _players,
                  season: _season,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _updateDistributionMessage() {
    switch (_distribQuestionStep) {
      case 0:
        _actionMessage = "Rouge ou Noir ?";
        _subMessage = "Tour 1/4 — Devine la couleur !";
        break;
      case 1:
        _actionMessage = "Plus (+) ou Moins (-) ?";
        _subMessage = "Tour 2/4 — Par rapport à ta 1ère carte !";
        break;
      case 2:
        _actionMessage = "Intérieur ou Extérieur ?";
        _subMessage = "Tour 3/4 — Entre ou en dehors de tes 2 cartes ?";
        break;
      case 3:
        _actionMessage = "Quelle Enseigne ?";
        _subMessage = "Tour 4/4 — Devine le symbole exact !";
        break;
    }
  }

  void _showDistributionDialog({
    required String winner,
    required int totalSips,
    required String cardText,
  }) {
    final Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = totalSips;
    const Color accent = Color(0xFF10B981);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Distribution',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.75, end: 1.0).animate(curved),
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                const double depth = 8.0;
                return Center(
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Stack(
                        children: [
                          Positioned(
                            top: depth,
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(bottom: depth),
                            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [_season.surface, const Color(0xFF0A0818)],
                              ),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: accent.withValues(alpha: 0.85), width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.35),
                                  blurRadius: 30,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🎉', style: TextStyle(fontSize: 42)),
                                const SizedBox(height: 6),
                                Text(
                                  'BRAVO ($cardText) !',
                                  style: const TextStyle(
                                    color: accent,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$winner distribue $totalSips gorgée(s)',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: remainingSips == 0
                                        ? accent.withValues(alpha: 0.25)
                                        : const Color(0xFFFFB800).withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: remainingSips == 0 ? accent : const Color(0xFFFFB800),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    remainingSips == 0
                                        ? 'Toutes les gorgées sont distribuées ✅'
                                        : 'Restant à donner : $remainingSips 🍺',
                                    style: TextStyle(
                                      color: remainingSips == 0 ? accent : const Color(0xFFFFB800),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                                  ),
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: _players.length,
                                    itemBuilder: (context, index) {
                                      final player = _players[index];
                                      final assigned = distribution[player]!;
                                      final initial = player.isNotEmpty ? player[0].toUpperCase() : '?';

                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.05),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                            color: assigned > 0
                                                ? accent.withValues(alpha: 0.65)
                                                : Colors.white.withValues(alpha: 0.08),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 34,
                                              height: 34,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient: LinearGradient(colors: [accent, _season.secondary]),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  initial,
                                                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 15),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                player,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: assigned > 0 ? FontWeight.w900 : FontWeight.w600,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: assigned > 0
                                                  ? () {
                                                      setDialogState(() {
                                                        distribution[player] = assigned - 1;
                                                        remainingSips++;
                                                      });
                                                    }
                                                  : null,
                                              child: Container(
                                                width: 34,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: assigned > 0
                                                      ? Colors.white.withValues(alpha: 0.14)
                                                      : Colors.white.withValues(alpha: 0.04),
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: assigned > 0 ? Colors.white38 : Colors.white12,
                                                  ),
                                                ),
                                                child: Icon(
                                                  Icons.remove_rounded,
                                                  color: assigned > 0 ? Colors.white : Colors.white24,
                                                  size: 22,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 32,
                                              child: Text(
                                                '$assigned',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: assigned > 0 ? accent : Colors.white54,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 19,
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: remainingSips > 0
                                                  ? () {
                                                      setDialogState(() {
                                                        distribution[player] = assigned + 1;
                                                        remainingSips--;
                                                      });
                                                    }
                                                  : null,
                                              child: Container(
                                                width: 34,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: remainingSips > 0
                                                      ? accent
                                                      : Colors.white.withValues(alpha: 0.06),
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: Icon(
                                                  Icons.add_rounded,
                                                  color: remainingSips > 0 ? Colors.black : Colors.white24,
                                                  size: 22,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Opacity(
                                  opacity: remainingSips == 0 ? 1.0 : 0.45,
                                  child: _PyramideButton3D(
                                    label: 'VALIDER & SUIVANT 🚀',
                                    color: remainingSips == 0 ? accent : Colors.grey.shade700,
                                    textColor: Colors.black,
                                    onTap: () {
                                      if (remainingSips != 0) return;
                                      setState(() {
                                        distribution.forEach((p, sips) {
                                          _sipsTracker[p] = (_sipsTracker[p] ?? 0) + sips;
                                        });
                                      });
                                      Navigator.pop(context);
                                      _nextDistributionPlayer();
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _answerDistribution(dynamic answer) {
    final random = Random();
    final String currentPlayer = _players[_distribPlayerIndex];
    final List<PlayingCard> hand = _playerHands[currentPlayer]!;

    final PlayingCard newCard = PlayingCard(
      value: random.nextInt(13) + 2,
      suit: _suits[random.nextInt(4)],
      isFlipped: true,
    );

    bool isCorrect = false;
    final int sipsForThisTurn = _distribQuestionStep + 1;

    if (_distribQuestionStep == 0) {
      final bool isRed = newCard.isRed;
      isCorrect = (answer == 'ROUGE' && isRed) || (answer == 'NOIR' && !isRed);
    } else if (_distribQuestionStep == 1) {
      final int firstVal = hand[0].value;
      isCorrect = (newCard.value == firstVal) ||
          (answer == 'PLUS' && newCard.value > firstVal) ||
          (answer == 'MOINS' && newCard.value < firstVal);
    } else if (_distribQuestionStep == 2) {
      final int minVal = min(hand[0].value, hand[1].value);
      final int maxVal = max(hand[0].value, hand[1].value);
      final bool isInside = newCard.value > minVal && newCard.value < maxVal;
      isCorrect = (answer == 'INT' && isInside) || (answer == 'EXT' && !isInside);
    } else if (_distribQuestionStep == 3) {
      isCorrect = (answer == newCard.suit);
    }

    hand.add(newCard);

    setState(() {
      _currentDistribCard = newCard;
      _showingDistribResult = true;
    });

    if (!isCorrect) {
      _sipsTracker[currentPlayer] = (_sipsTracker[currentPlayer] ?? 0) + sipsForThisTurn;
      setState(() {
        _toastMessage = "🚨 PERDU (${newCard.rankText}${newCard.suit}) !\n$currentPlayer boit $sipsForThisTurn gorgée(s) 🍺";
      });
      _toastTimer?.cancel();
      _toastTimer = Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() => _toastMessage = null);
        _nextDistributionPlayer();
      });
    } else {
      setState(() {
        _actionMessage = "🟢 BRAVO ! (${newCard.rankText}${newCard.suit})";
        _subMessage = "Distribue $sipsForThisTurn gorgée(s) !";
      });
      _dialogDelayTimer?.cancel();
      _dialogDelayTimer = Timer(const Duration(milliseconds: 1300), () {
        if (!mounted) return;
        _showDistributionDialog(
          winner: currentPlayer,
          totalSips: sipsForThisTurn,
          cardText: '${newCard.rankText}${newCard.suit}',
        );
      });
    }
  }

  void _nextDistributionPlayer() {
    setState(() {
      _showingDistribResult = false;
      _currentDistribCard = null;

      _distribPlayerIndex++;

      if (_distribPlayerIndex >= _players.length) {
        _distribPlayerIndex = 0;
        _distribQuestionStep++;
      }

      if (_distribQuestionStep >= 4) {
        _isDistributionPhase = false;
        _isPlayerIntro = false;
        _playerHands.forEach((player, hand) {
          for (var c in hand) {
            c.isFlipped = false;
          }
        });
        _actionMessage = "Touche la 1ère carte ! 📐";
        _subMessage = "Étage 1 — Valeur : 1 Gorgée 🍺";
      } else {
        _updateDistributionMessage();
        _startIntroTimer();
      }
    });
  }

  void _flipPyramidCard(int levelIndex, int cardIndex) {
    if (_currentLevel >= 5) return;
    if (levelIndex != _currentLevel || cardIndex != _currentCardIndexInLevel) return;

    final PlayingCard currentCard = _pyramidLevels[levelIndex][cardIndex];
    if (currentCard.isFlipped) return;

    final int sipsForThisLevel = levelIndex + 1;

    final List<String> matchingPlayers = [];
    _playerHands.forEach((player, hand) {
      if (hand.any((c) => c.value == currentCard.value)) {
        matchingPlayers.add(player);
      }
    });

    final String matchInfo = matchingPlayers.isEmpty
        ? "Personne n'a cette carte ! (Bluff autorisé 🤫)"
        : "Possédé par : ${matchingPlayers.join(', ')}";

    setState(() {
      currentCard.isFlipped = true;

      _currentCardIndexInLevel++;
      if (_currentCardIndexInLevel >= _pyramidLevels[_currentLevel].length) {
        _currentCardIndexInLevel = 0;
        _currentLevel++;
      }

      if (_currentLevel >= 5) {
        _actionMessage = "🎉 PYRAMIDE COMPLÉTÉE !";
        _subMessage = "${currentCard.rankText}${currentCard.suit} ($sipsForThisLevel 🍺) — $matchInfo";
      } else {
        _actionMessage = "🃏 ${currentCard.rankText}${currentCard.suit} — Étage ${levelIndex + 1} ($sipsForThisLevel 🍺)";
        _subMessage = matchInfo;
      }
    });
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('📜 Règles de la Pyramide', style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("1. Distribution : Répondez aux 4 questions (Rouge/Noir, +/-, Int/Ext, Atout). Tour 1 = 1g, Tour 2 = 2g, Tour 3 = 3g, Tour 4 = 4g (à boire ou à distribuer !).", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("2. Pyramide : Révélée de bas en haut (Étage 1 = 1g, ..., Étage 5 = 5g).", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("3. Si tu as la carte révélée (ou bluffes), distribue tes gorgées !", style: TextStyle(color: Colors.white70, height: 1.4)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Compris !', style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showLeaderboardDialog() {
    var sortedEntries = _sipsTracker.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🏆 Compteur de Gorgées', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sortedEntries.length,
            itemBuilder: (context, index) {
              var entry = sortedEntries[index];
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: index == 0 ? const Color(0xFFFFB800) : Colors.white10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${index + 1}. ${entry.key}", style: TextStyle(color: Colors.white, fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal)),
                    Text("${entry.value} 🍺", style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer', style: TextStyle(color: Colors.white70)),
          )
        ],
      ),
    );
  }

  void _showPlayerHandDialog(String player) {
    final List<PlayingCard> hand = _playerHands[player] ?? [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: _season.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text('🎴 Cartes de $player', style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Touche une carte pour la retourner discrètement.",
                    style: TextStyle(color: Colors.white54, fontSize: 11.5)),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: hand.map((card) {
                    return GestureDetector(
                      onTap: () => setDialogState(() => card.isFlipped = !card.isFlipped),
                      child: PremiumCardWidget(
                        card: card,
                        width: 52,
                        height: 74,
                        accentColor: _season.primary,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer', style: TextStyle(color: Colors.white70)),
              )
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final String currentPlayerName = _players[_distribPlayerIndex];
    final List<PlayingCard> currentPlayerHand = _playerHands[currentPlayerName] ?? [];

    return Scaffold(
      backgroundColor: s.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              s.backgroundAsset,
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
                    Colors.black.withValues(alpha: 0.25),
                    s.backgroundBottom.withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '📐 La Pyramide',
                              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _isDistributionPhase
                                  ? 'DISTRIBUTION  •  TOUR ${_distribQuestionStep + 1}/4'
                                  : 'PYRAMIDE  •  ÉTAGE ${min(_currentLevel + 1, 5)}/5',
                              style: TextStyle(
                                color: s.primary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(icon: Icon(Icons.help_outline_rounded, color: s.primary), onPressed: _showRulesDialog),
                      IconButton(icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)), onPressed: _showLeaderboardDialog),
                      IconButton(
                        icon: const Icon(Icons.stop_circle_outlined, color: Color(0xFFFF2A75)),
                        tooltip: 'Arrêter la partie',
                        onPressed: _finishGame,
                      ),
                    ],
                  ),

                  if (_isDistributionPhase && _isPlayerIntro) ...[
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "TOUR ${_distribQuestionStep + 1} / 4",
                              style: TextStyle(
                                color: s.primary,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.0,
                                shadows: const [Shadow(color: Colors.black, blurRadius: 10)],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              currentPlayerName.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.8,
                                shadows: [
                                  Shadow(color: s.primary.withValues(alpha: 0.9), blurRadius: 24),
                                  const Shadow(color: Colors.black, blurRadius: 12),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: _isDistributionPhase
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 4, bottom: 6),
                                  child: Text(
                                    currentPlayerName.toUpperCase(),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.5,
                                      shadows: [
                                        Shadow(color: s.primary.withValues(alpha: 0.9), blurRadius: 18),
                                        const Shadow(color: Colors.black, blurRadius: 8),
                                      ],
                                    ),
                                  ),
                                ),

                                // CARTES DÉJÀ REÇUES AFFICHÉES DIRECTEMENT AU-DESSUS
                                if (currentPlayerHand.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: currentPlayerHand.map((card) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 5),
                                        child: PremiumCardWidget(
                                          card: PlayingCard(
                                            value: card.value,
                                            suit: card.suit,
                                            isFlipped: true,
                                          ),
                                          width: 50,
                                          height: 70,
                                          accentColor: s.primary,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 8),
                                ],

                                Expanded(
                                  child: Center(
                                    child: HeroDistributionCardWidget(
                                      card: _currentDistribCard,
                                      accentColor: s.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                if (!_showingDistribResult) _buildDistributionButtons(),
                              ],
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final double cardWidth = min((constraints.maxWidth - 48) / 5.2, 58.0);
                                final double cardHeight = cardWidth * 1.42;

                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(5, (levelIndex) {
                                    final int actualLevel = 4 - levelIndex;
                                    final List<PlayingCard> levelCards = _pyramidLevels[actualLevel];

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 34,
                                            child: Text(
                                              "${actualLevel + 1}🍺",
                                              style: TextStyle(
                                                color: s.primary,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: List.generate(levelCards.length, (cardIndex) {
                                              final bool isCurrent = actualLevel == _currentLevel &&
                                                  cardIndex == _currentCardIndexInLevel;

                                              return Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 3.5),
                                                child: GestureDetector(
                                                  onTap: () => _flipPyramidCard(actualLevel, cardIndex),
                                                  child: PremiumCardWidget(
                                                    card: levelCards[cardIndex],
                                                    isCurrent: isCurrent,
                                                    width: cardWidth,
                                                    height: cardHeight,
                                                    accentColor: s.primary,
                                                  ),
                                                ),
                                              );
                                            }),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                );
                              },
                            ),
                    ),

                    // LISTE DES MAINS DES JOUEURS (UNIQUEMENT PENDANT LA PHASE PYRAMIDE)
                    if (!_isDistributionPhase)
                      SizedBox(
                        height: 46,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _players.length,
                          itemBuilder: (context, index) {
                            final player = _players[index];
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ActionChip(
                                backgroundColor: s.surface.withValues(alpha: 0.9),
                                side: BorderSide(color: s.primary.withValues(alpha: 0.5)),
                                label: Text(
                                  "$player (${_playerHands[player]?.length ?? 0}/4)",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                onPressed: () => _showPlayerHandDialog(player),
                              ),
                            );
                          },
                        ),
                      ),

                    // CONSIGNE / RÉSULTAT EN GROS SANS CARTE
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _actionMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFFFB800),
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              shadows: [Shadow(color: Colors.black, blurRadius: 12)],
                            ),
                          ),
                          if (_subMessage.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              _subMessage,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // BANNIÈRE AUTOMATIQUE PERDU (2 SECONDES)
          if (_toastMessage != null)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.48),
                  alignment: Alignment.center,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 28),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF2A75),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF2A75).withValues(alpha: 0.6),
                          blurRadius: 30,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Text(
                      _toastMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDistributionButtons() {
    switch (_distribQuestionStep) {
      case 0:
        return Row(
          children: [
            Expanded(
              child: _PyramideButton3D(
                label: '🔴 ROUGE',
                color: const Color(0xFFEF4444),
                textColor: Colors.white,
                onTap: () => _answerDistribution('ROUGE'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PyramideButton3D(
                label: '⚫ NOIR',
                color: const Color(0xFF1E293B),
                textColor: Colors.white,
                onTap: () => _answerDistribution('NOIR'),
              ),
            ),
          ],
        );
      case 1:
        return Row(
          children: [
            Expanded(
              child: _PyramideButton3D(
                label: '⬆️ PLUS (+)',
                color: const Color(0xFF10B981),
                textColor: Colors.black,
                onTap: () => _answerDistribution('PLUS'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PyramideButton3D(
                label: '⬇️ MOINS (-)',
                color: const Color(0xFFFF2A75),
                textColor: Colors.white,
                onTap: () => _answerDistribution('MOINS'),
              ),
            ),
          ],
        );
      case 2:
        return Row(
          children: [
            Expanded(
              child: _PyramideButton3D(
                label: '🎯 INTÉRIEUR',
                color: const Color(0xFFA855F7),
                textColor: Colors.white,
                onTap: () => _answerDistribution('INT'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PyramideButton3D(
                label: '🚀 EXTÉRIEUR',
                color: const Color(0xFFFF7A00),
                textColor: Colors.black,
                onTap: () => _answerDistribution('EXT'),
              ),
            ),
          ],
        );
      case 3:
        return Row(
          children: _suits.map((suit) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _PyramideButton3D(
                  label: suit,
                  color: _season.surface,
                  textColor: Colors.white,
                  onTap: () => _answerDistribution(suit),
                ),
              ),
            );
          }).toList(),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

// ==========================================
// BOUTON 3D STYLE FIESTABOX
// ==========================================
class _PyramideButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _PyramideButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_PyramideButton3D> createState() => _PyramideButton3DState();
}

class _PyramideButton3DState extends State<_PyramideButton3D> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    const double depth = 5.0;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: SizedBox(
        height: 54,
        child: Stack(
          children: [
            Positioned(
              top: depth,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              top: _pressed ? depth : 0,
              left: 0,
              right: 0,
              bottom: _pressed ? 0 : depth,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1),
                ),
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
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