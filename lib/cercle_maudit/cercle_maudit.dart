import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../season_theme.dart';
import '../select_players_screen.dart';

class _CercleSavedPlayers {
  static const String _key = 'fiesta_saved_players';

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

class CercleCard {
  final String suit;
  final String value;
  final int ring;
  final double angle;
  bool isPicked;

  CercleCard({
    required this.suit,
    required this.value,
    required this.ring,
    required this.angle,
    this.isPicked = false,
  });

  bool get isRed => suit == '♥️' || suit == '♦️';
}

class CercleMauditScreen extends StatelessWidget {
  const CercleMauditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectPlayersScreen(
      title: '🔮 Le Cercle Maudit',
      startButtonLabel: 'LANCER LA PARTIE 🪙',
      minPlayers: 2,
      onStart: (players, _) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CercleMauditGameBoard(initialPlayers: players),
          ),
        );
      },
    );
  }
}

class CercleMauditGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;

  const CercleMauditGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
  });

  @override
  State<CercleMauditGameBoard> createState() => _CercleMauditGameBoardState();
}

class _CercleMauditGameBoardState extends State<CercleMauditGameBoard>
    with TickerProviderStateMixin {
  static const int _circleCount = 22;
  static const double _cardW = 38;
  static const double _cardH = 54;
  static const double _tokenSize = 40;

  final Random _random = Random();
  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  late List<CercleCard> _cards;
  CercleCard? _currentCard;
  int _currentPlayerIndex = 0;
  bool _navigatedToEnd = false;

  late AnimationController _tokenAnimController;
  bool _isThrowing = false;
  Offset? _tokenStartPx;
  Offset? _tokenTargetPx;
  String? _thrownByPlayer;
  bool _isMissedShot = false;
  CercleCard? _pendingHitCard;

  late AnimationController _flipAnimController;
  CercleCard? _revealCard;
  String _revealTitle = '';
  String _revealDesc = '';
  Color _revealAccent = const Color(0xFFFFB800);

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _toastMessage;
  Timer? _toastTimer;

  String _ruleTitle = 'Le Cercle Maudit';
  String _ruleDescription =
      'Touche l’endroit où tu veux lancer ton jeton sur le cercle !';

  bool get _isUiLocked =>
      _isThrowing || _revealCard != null || _toastMessage != null || _showTurnWatermark;

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (final p in _players) {
      _sipsTracker[p] = 0;
    }

    _tokenAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1750),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _onTokenLanded();
        }
      });

    _flipAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _init();
    _setupDeck();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerTurnWatermark(_currentPlayer);
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _tokenAnimController.dispose();
    _flipAnimController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    if (widget.season == null) {
      final season = await _loadCurrentSeason();
      if (mounted) setState(() => _season = season);
    }
    await PlayerAvatarService.loadAll();
    if (mounted) setState(() {});
  }

  void _syncMixSips() {
    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      mix.recordCurrentGameSips(Map<String, int>.from(_sipsTracker));
    }
  }

  void _triggerTurnWatermark(String playerName) {
    _watermarkTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _turnWatermarkName = playerName;
      _showTurnWatermark = true;
    });
    _watermarkTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() => _showTurnWatermark = false);
    });
  }

  void _setupDeck() {
    const List<String> suits = ['♠️', '♥️', '♣️', '♦️'];
    const List<String> values = [
      'A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'V', 'D', 'R',
    ];

    final fullDeck = <CercleCard>[];
    for (final suit in suits) {
      for (final value in values) {
        fullDeck.add(CercleCard(suit: suit, value: value, ring: 0, angle: 0));
      }
    }
    fullDeck.shuffle(_random);

    final selected = fullDeck.take(_circleCount).toList();
    final positioned = <CercleCard>[];

    positioned.add(
      CercleCard(
        suit: selected[0].suit,
        value: selected[0].value,
        ring: 0,
        angle: 0,
      ),
    );

    for (int i = 0; i < 7; i++) {
      final c = selected[1 + i];
      final angle = (2 * pi * i) / 7 - pi / 2;
      positioned.add(
        CercleCard(suit: c.suit, value: c.value, ring: 1, angle: angle),
      );
    }

    for (int i = 0; i < 14; i++) {
      final c = selected[8 + i];
      final angle = (2 * pi * i) / 14 - pi / 2;
      positioned.add(
        CercleCard(suit: c.suit, value: c.value, ring: 2, angle: angle),
      );
    }

    setState(() {
      _cards = positioned;
      _currentCard = null;
      _pendingHitCard = null;
      _revealCard = null;
      _tokenTargetPx = null;
      _tokenStartPx = null;
      _thrownByPlayer = null;
      _isThrowing = false;
      _isMissedShot = false;
      _ruleTitle = 'Cercle de 22 cartes !';
      _ruleDescription =
          'Touche l’endroit où tu veux lancer ton jeton sur la table.';
    });
  }

  Offset _cardCenter(CercleCard card, double size) {
    final double c = size / 2;
    if (card.ring == 0) {
      return Offset(c, c);
    } else if (card.ring == 1) {
      final double r = size * 0.22;
      return Offset(c + r * cos(card.angle), c + r * sin(card.angle));
    } else {
      final double r = size * 0.42;
      return Offset(c + r * cos(card.angle), c + r * sin(card.angle));
    }
  }

  bool _doesTokenTouchCard(
      Offset tokenCenter, CercleCard card, double boardSize) {
    final center = _cardCenter(card, boardSize);
    final dx = tokenCenter.dx - center.dx;
    final dy = tokenCenter.dy - center.dy;
    final rot = card.ring == 0 ? 0.0 : card.angle + pi / 2;

    final localX = dx * cos(-rot) - dy * sin(-rot);
    final localY = dx * sin(-rot) + dy * cos(-rot);

    final halfW = _cardW / 2;
    final halfH = _cardH / 2;
    final closestX = localX.clamp(-halfW, halfW);
    final closestY = localY.clamp(-halfH, halfH);

    final distX = localX - closestX;
    final distY = localY - closestY;
    final tokenRadius = _tokenSize * 0.42;

    return (distX * distX + distY * distY) <= (tokenRadius * tokenRadius);
  }

  String get _currentPlayer => _players[_currentPlayerIndex];
  String get _prevPlayer =>
      _players[(_currentPlayerIndex - 1 + _players.length) % _players.length];
  String get _nextPlayer =>
      _players[(_currentPlayerIndex + 1) % _players.length];

  void _nextPlayerTurn() {
    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _syncMixSips();
      mix.finishCurrentGame(context);
      return;
    }

    if (mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer) {
      _syncMixSips();
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) return;
    }

    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
    });
    _triggerTurnWatermark(_currentPlayer);
  }

  void _throwTokenAt(Offset tapPos, double boardSize) {
    if (_isUiLocked) return;

    final remainingCards = _cards.where((c) => !c.isPicked).toList();
    if (remainingCards.isEmpty) {
      _setupDeck();
      return;
    }

    final double spread = boardSize * 0.09;
    final double targetX =
        (tapPos.dx + (_random.nextDouble() - 0.5) * 2 * spread)
            .clamp(22.0, boardSize - 22.0);
    final double targetY =
        (tapPos.dy + (_random.nextDouble() - 0.5) * 2 * spread)
            .clamp(22.0, boardSize - 22.0);
    final target = Offset(targetX, targetY);

    CercleCard? hitCard;
    double bestDist = double.infinity;
    for (final card in remainingCards) {
      if (_doesTokenTouchCard(target, card, boardSize)) {
        final dist = (_cardCenter(card, boardSize) - target).distance;
        if (dist < bestDist) {
          bestDist = dist;
          hitCard = card;
        }
      }
    }

    setState(() {
      _isThrowing = true;
      _thrownByPlayer = _currentPlayer;
      _pendingHitCard = hitCard;
      _tokenStartPx = Offset(
        boardSize * (0.25 + _random.nextDouble() * 0.5),
        boardSize + 50,
      );
      _tokenTargetPx = target;
      _isMissedShot = false;
      _ruleTitle = '🪙 Lancer en cours...';
      _ruleDescription = 'Va-t-il toucher une carte ?';
    });

    _tokenAnimController.forward(from: 0);
  }

  void _showToastAndAdvance(String msg, {bool advanceTurn = true}) {
    _toastTimer?.cancel();
    setState(() => _toastMessage = msg);
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
      if (advanceTurn) {
        _nextPlayerTurn();
      } else {
        _triggerTurnWatermark(_currentPlayer);
      }
    });
  }

  void _onTokenLanded() {
    setState(() => _isThrowing = false);
    if (_pendingHitCard == null) {
      final p = _currentPlayer;
      _sipsTracker[p] = (_sipsTracker[p] ?? 0) + 1;
      _syncMixSips();
      setState(() {
        _currentCard = null;
        _isMissedShot = true;
        _ruleTitle = '❌ AUCUNE CARTE TOUCHÉE !';
        _ruleDescription = '$p n’a touché aucune carte : tu bois !';
      });
      _showToastAndAdvance('💥 $p boit 1 gorgée ! 🍺');
    } else {
      final card = _pendingHitCard!;
      _pendingHitCard = null;
      _openRevealCard(card);
    }
  }

  void _openRevealCard(CercleCard card) {
    final p = _currentPlayer;
    String title = '';
    String desc = '';
    Color accent = _season.primary;

    switch (card.value) {
      case '2':
      case '3':
      case '4':
      case '5':
        title = '🍺 ${card.value} : TU BOIS';
        desc = '$p boit ${card.value} gorgées !';
        accent = const Color(0xFFFFB800);
        break;
      case '6':
      case '7':
      case '8':
        title = '👉 ${card.value} : TU DISTRIBUES';
        desc =
            '$p distribue ${card.value} gorgées au(x) joueur(s) de son choix !';
        accent = const Color(0xFF10B981);
        break;
      case '9':
        title = '⬅️ 9 : JOUEUR D\'AVANT';
        desc = '$_prevPlayer boit 2 gorgées !';
        accent = const Color(0xFF38BDF8);
        break;
      case '10':
        title = '🔁 10 : TU BOIS & REJOUES';
        desc = '$p boit et rejoue immédiatement !';
        accent = const Color(0xFFA855F7);
        break;
      case 'V':
        title = '➡️ VALET : JOUEUR D\'APRÈS';
        desc = '$_nextPlayer boit 2 gorgées !';
        accent = const Color(0xFF38BDF8);
        break;
      case 'D':
        title = '🌍 DAME : TOUT LE MONDE BOIT';
        desc = 'Santé ! Tout le monde boit une gorgée 🍻';
        accent = const Color(0xFFFFB800);
        break;
      case 'R':
        title = '📜 ROI : INVENTE UNE RÈGLE';
        desc = '$p invente une règle valable jusqu’à la fin de la partie !';
        accent = const Color(0xFFFACC15);
        break;
      case 'A':
        title = '💥 AS : CUL SEC !';
        desc = '$p prend un cul sec ! 🍺';
        accent = const Color(0xFFFF2A75);
        break;
    }

    setState(() {
      card.isPicked = true;
      _currentCard = card;
      _isMissedShot = false;
      _ruleTitle = title;
      _ruleDescription = desc;
      _revealCard = card;
      _revealTitle = title;
      _revealDesc = desc;
      _revealAccent = accent;
    });

    _flipAnimController.forward(from: 0);
  }

  void _confirmRevealAndApply() {
    final card = _revealCard;
    if (card == null) return;

    setState(() => _revealCard = null);
    final p = _currentPlayer;

    switch (card.value) {
      case '2':
      case '3':
      case '4':
      case '5':
        final n = int.parse(card.value);
        _sipsTracker[p] = (_sipsTracker[p] ?? 0) + n;
        _syncMixSips();
        _showToastAndAdvance('🍺 $p boit $n gorgées !');
        break;
      case '6':
      case '7':
      case '8':
        final n = int.parse(card.value);
        _showDistributionDialog(p, n);
        break;
      case '9':
        final prev = _prevPlayer;
        _sipsTracker[prev] = (_sipsTracker[prev] ?? 0) + 2;
        _syncMixSips();
        _showToastAndAdvance('⬅️ $prev boit 2 gorgées !');
        break;
      case '10':
        _sipsTracker[p] = (_sipsTracker[p] ?? 0) + 1;
        _syncMixSips();
        _showToastAndAdvance('🔁 $p boit & rejoue !', advanceTurn: false);
        break;
      case 'V':
        final next = _nextPlayer;
        _sipsTracker[next] = (_sipsTracker[next] ?? 0) + 2;
        _syncMixSips();
        _showToastAndAdvance('➡️ $next boit 2 gorgées !');
        break;
      case 'D':
        for (final player in _players) {
          _sipsTracker[player] = (_sipsTracker[player] ?? 0) + 1;
        }
        _syncMixSips();
        _showToastAndAdvance('🍻 Santé ! Tout le monde boit !');
        break;
      case 'R':
        _nextPlayerTurn();
        break;
      case 'A':
        _sipsTracker[p] = (_sipsTracker[p] ?? 0) + 10;
        _syncMixSips();
        _showToastAndAdvance('💥 $p : CUL SEC ! 🍺');
        break;
    }
  }

  void _showDistributionDialog(String giver, int sipsToGive) {
    final Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = sipsToGive;
    const Color accent = Color(0xFF10B981);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Distribution',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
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
                      margin: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 24),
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
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  _season.surface,
                                  const Color(0xFF0A0818)
                                ],
                              ),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                  color: accent.withValues(alpha: 0.85),
                                  width: 2),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('👉',
                                    style: TextStyle(fontSize: 40)),
                                const SizedBox(height: 6),
                                const Text(
                                  'DISTRIBUTION !',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$giver distribue $sipsToGive gorgée(s)',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  remainingSips == 0
                                      ? 'Toutes les gorgées sont distribuées ✅'
                                      : 'Restant à donner : $remainingSips 🍺',
                                  style: TextStyle(
                                    color: remainingSips == 0
                                        ? accent
                                        : const Color(0xFFFFB800),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight:
                                        MediaQuery.of(context).size.height *
                                            0.45,
                                  ),
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: _players.length,
                                    itemBuilder: (context, index) {
                                      final player = _players[index];
                                      final assigned = distribution[player]!;
                                      return Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.05),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: assigned > 0
                                                ? accent.withValues(alpha: 0.65)
                                                : Colors.white
                                                    .withValues(alpha: 0.08),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            PlayerAvatar(
                                              name: player,
                                              size: 36,
                                              borderColor: assigned > 0
                                                  ? accent
                                                  : Colors.white24,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                player,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: assigned > 0
                                                      ? FontWeight.w900
                                                      : FontWeight.w600,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: assigned > 0
                                                  ? () => setDialogState(() {
                                                        distribution[player] =
                                                            assigned - 1;
                                                        remainingSips++;
                                                      })
                                                  : null,
                                              child: Container(
                                                width: 34,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: assigned > 0
                                                      ? Colors.white.withValues(
                                                          alpha: 0.14)
                                                      : Colors.white.withValues(
                                                          alpha: 0.04),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Icon(
                                                  Icons.remove_rounded,
                                                  color: assigned > 0
                                                      ? Colors.white
                                                      : Colors.white24,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 30,
                                              child: Text(
                                                '$assigned',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: assigned > 0
                                                      ? accent
                                                      : Colors.white54,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 18,
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: remainingSips > 0
                                                  ? () => setDialogState(() {
                                                        distribution[player] =
                                                            assigned + 1;
                                                        remainingSips--;
                                                      })
                                                  : null,
                                              child: Container(
                                                width: 34,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: remainingSips > 0
                                                      ? accent
                                                      : Colors.white.withValues(
                                                          alpha: 0.06),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Icon(
                                                  Icons.add_rounded,
                                                  color: remainingSips > 0
                                                      ? Colors.black
                                                      : Colors.white24,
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
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: remainingSips == 0
                                          ? accent
                                          : Colors.grey.shade700,
                                      foregroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16)),
                                    ),
                                    onPressed: remainingSips == 0
                                        ? () {
                                            setState(() {
                                              distribution.forEach((p, sips) {
                                                _sipsTracker[p] =
                                                    (_sipsTracker[p] ?? 0) +
                                                        sips;
                                              });
                                            });
                                            _syncMixSips();
                                            Navigator.pop(context);
                                            _nextPlayerTurn();
                                          }
                                        : null,
                                    child: const Text(
                                      'VALIDER & SUIVANT 🚀',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15),
                                    ),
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

  void _finishGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _syncMixSips();

    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      mix.finishCurrentGame(context);
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameEndScreen(
          gameTitle: '🔮 Le Cercle Maudit',
          gameKey: 'cercle_maudit',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => CercleMauditGameBoard(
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

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('📜 Règles : Cercle Maudit',
            style: TextStyle(
                color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("• 2 à 5 : Tu bois le nombre de gorgées.",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              Text("• 6 à 8 : Tu distribues.",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              Text("• 9 : Le joueur d'avant boit 2 gorgées.",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              Text("• 10 : Tu bois et tu rejoues.",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              Text("• Valet : Le joueur d'après boit 2 gorgées.",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              Text("• Dame : Tout le monde boit.",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              Text("• Roi : Invente une règle.",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              Text("• As : Cul sec !",
                  style: TextStyle(
                      color: Color(0xFFFF2A75),
                      height: 1.4,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text("• Si tu ne touches aucune carte : tu bois !",
                  style: TextStyle(
                      color: Color(0xFFFFB800),
                      height: 1.4,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Compris !',
                style: TextStyle(
                    color: _season.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLeaderboardDialog() {
    final sorted = _sipsTracker.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🏆 Compteur de Gorgées',
            style: TextStyle(
                color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sorted.length,
            itemBuilder: (context, index) {
              final entry = sorted[index];
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color:
                          index == 0 ? const Color(0xFFFFB800) : Colors.white10),
                ),
                child: Row(
                  children: [
                    PlayerAvatar(
                      name: entry.key,
                      size: 32,
                      borderColor:
                          index == 0 ? const Color(0xFFFFB800) : _season.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${index + 1}. ${entry.key}',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: index == 0
                                ? FontWeight.bold
                                : FontWeight.normal),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text('${entry.value} 🍺',
                        style: TextStyle(
                            color: _season.primary,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Fermer', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  void _showAddPlayerDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('👤 Ajouter un joueur',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Nom du nouveau joueur...',
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Annuler', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _season.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isEmpty ||
                  _players.any((p) => p.toLowerCase() == name.toLowerCase())) {
                return;
              }
              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _CercleSavedPlayers.save(_players);

              final mix = FiestaMixManager.instance;
              if (mix.isActive && !mix.isCompleted) {
                if (!mix.players.contains(name)) mix.players.add(name);
                mix.totalSips.putIfAbsent(name, () => 0);
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ajouter',
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final int remaining = _cards.where((c) => !c.isPicked).length;
    final bool isDanger = _currentCard?.value == 'A' || _isMissedShot;
    final Color accent = isDanger ? const Color(0xFFFF2A75) : s.primary;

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
                    s.backgroundBottom.withValues(alpha: 0.90),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: _isUiLocked ? null : () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.18)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '🔮 Cercle Maudit',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '$remaining / $_circleCount CARTES',
                                style: const TextStyle(
                                  color: Color(0xFFFFB800),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                            icon: Icon(Icons.help_outline_rounded,
                                color: s.primary),
                            onPressed: _isUiLocked ? null : _showRulesDialog),
                        IconButton(
                            icon: const Icon(Icons.person_add_alt_1_rounded,
                                color: Color(0xFF10B981)),
                            onPressed: _isUiLocked ? null : _showAddPlayerDialog),
                        IconButton(
                            icon: const Icon(Icons.emoji_events_outlined,
                                color: Color(0xFFFFB800)),
                            onPressed: _isUiLocked ? null : _showLeaderboardDialog),
                        IconButton(
                          icon: const Icon(Icons.stop_circle_outlined,
                              color: Color(0xFFFF2A75)),
                          tooltip: 'Arrêter la partie',
                          onPressed: _isUiLocked ? null : _finishGame,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        PlayerAvatar(
                          name: _currentPlayer,
                          size: 38,
                          borderColor: accent,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Tour de ${_currentPlayer.toUpperCase()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                      child: Column(
                        children: [
                          Text(
                            _ruleTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isDanger
                                  ? const Color(0xFFFF2A75)
                                  : const Color(0xFFFFB800),
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _ruleDescription,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final double size = constraints.maxWidth;

                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapUp: (details) =>
                                    _throwTokenAt(details.localPosition, size),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.black
                                              .withValues(alpha: 0.35),
                                          border: Border.all(
                                            color:
                                                s.primary.withValues(alpha: 0.38),
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (remaining == 0)
                                      Center(
                                        child: Text(
                                          'Toutes les cartes ont été tirées !\nTouche pour relancer 🔄',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.8),
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    for (final card in _cards)
                                      if (!card.isPicked)
                                        Builder(
                                          builder: (_) {
                                            final center =
                                                _cardCenter(card, size);
                                            final double rot = card.ring == 0
                                                ? 0
                                                : card.angle + pi / 2;
                                            return Positioned(
                                              left: center.dx - _cardW / 2,
                                              top: center.dy - _cardH / 2,
                                              child: Transform.rotate(
                                                angle: rot,
                                                child: Container(
                                                  width: _cardW,
                                                  height: _cardH,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      begin: Alignment.topLeft,
                                                      end: Alignment.bottomRight,
                                                      colors: [
                                                        s.surface,
                                                        const Color(0xFF0A0818),
                                                      ],
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(7),
                                                    border: Border.all(
                                                      color: s.primary.withValues(
                                                          alpha: 0.85),
                                                      width: 1.3,
                                                    ),
                                                    boxShadow: const [
                                                      BoxShadow(
                                                        color: Colors.black54,
                                                        blurRadius: 5,
                                                        offset: Offset(1, 2),
                                                      ),
                                                    ],
                                                  ),
                                                  child: const Center(
                                                    child: Text('🔮',
                                                        style: TextStyle(
                                                            fontSize: 15)),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                    if (_tokenTargetPx != null &&
                                        _tokenStartPx != null &&
                                        _thrownByPlayer != null)
                                      AnimatedBuilder(
                                        animation: _tokenAnimController,
                                        builder: (context, child) {
                                          final t = _tokenAnimController.value;
                                          final moveT =
                                              Curves.easeOutCubic.transform(t);
                                          final x = _tokenStartPx!.dx +
                                              (_tokenTargetPx!.dx -
                                                      _tokenStartPx!.dx) *
                                                  moveT;
                                          final y = _tokenStartPx!.dy +
                                              (_tokenTargetPx!.dy -
                                                      _tokenStartPx!.dy) *
                                                  moveT;
                                          final bounce = (1.0 - t) *
                                              (sin(t * pi * 5).abs() * 0.55);
                                          final scale = 1.0 + bounce;
                                          final rotation = moveT * pi * 6;

                                          return Positioned(
                                            left: x - _tokenSize / 2,
                                            top: y - _tokenSize / 2,
                                            child: Transform.scale(
                                              scale: scale,
                                              child: Transform.rotate(
                                                angle: rotation,
                                                child: child,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Container(
                                          width: _tokenSize,
                                          height: _tokenSize,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: _isMissedShot &&
                                                        !_isThrowing
                                                    ? const Color(0xFFFF2A75)
                                                        .withValues(alpha: 0.85)
                                                    : Colors.black87,
                                                blurRadius: 12,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: PlayerAvatar(
                                            name: _thrownByPlayer!,
                                            size: _tokenSize,
                                            borderColor:
                                                _isMissedShot && !_isThrowing
                                                    ? const Color(0xFFFF2A75)
                                                    : const Color(0xFFFACC15),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isThrowing
                          ? 'Le jeton roule...'
                          : 'Touche la zone du cercle où tu veux lancer ton jeton 🪙',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_revealCard != null)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _confirmRevealAndApply,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.76),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _flipAnimController,
                        builder: (context, _) {
                          final t = Curves.easeOutBack.transform(
                              _flipAnimController.value.clamp(0.0, 1.0));
                          final angle = (1.0 - t) * pi;
                          final showFront = angle <= pi / 2;

                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0014)
                              ..rotateY(angle),
                            child: showFront
                                ? _buildBigCardFront(_revealCard!)
                                : Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.rotationY(pi),
                                    child: _buildBigCardBack(s),
                                  ),
                          );
                        },
                      ),
                      const SizedBox(height: 22),
                      Text(
                        _revealTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _revealAccent,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _revealDesc,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: 210,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _revealAccent,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _confirmRevealAndApply,
                          child: const Text(
                            'CONTINUER ➜',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (_toastMessage != null)
            Positioned.fill(
              child: AbsorbPointer(
                absorbing: true,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.45),
                  alignment: Alignment.center,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 28),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF2A75),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFFFF2A75).withValues(alpha: 0.6),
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
          if (_showTurnWatermark)
            Positioned.fill(
              child: AbsorbPointer(
                absorbing: true,
                child: AnimatedOpacity(
                  opacity: _showTurnWatermark ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.35),
                    alignment: Alignment.center,
                    child: AnimatedScale(
                      scale: _showTurnWatermark ? 1.0 : 0.82,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PlayerAvatar(
                            name: _turnWatermarkName.isEmpty
                                ? _currentPlayer
                                : _turnWatermarkName,
                            size: 86,
                            borderColor: s.primary,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'AU TOUR DE',
                            style: TextStyle(
                              color: s.primary.withValues(alpha: 0.9),
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.0,
                              shadows: const [
                                Shadow(color: Colors.black, blurRadius: 12),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            (_turnWatermarkName.isEmpty
                                    ? _currentPlayer
                                    : _turnWatermarkName)
                                .toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              shadows: [
                                Shadow(
                                  color: s.primary.withValues(alpha: 0.8),
                                  blurRadius: 24,
                                ),
                                const Shadow(
                                  color: Colors.black,
                                  blurRadius: 14,
                                ),
                              ],
                            ),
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
    );
  }

  Widget _buildBigCardBack(SeasonConfig s) {
    return Container(
      width: 200,
      height: 290,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [s.surface, const Color(0xFF0A0818)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: s.primary, width: 3),
        boxShadow: [
          BoxShadow(
            color: s.primary.withValues(alpha: 0.45),
            blurRadius: 26,
          ),
        ],
      ),
      child: const Center(
        child: Text('🔮', style: TextStyle(fontSize: 64)),
      ),
    );
  }

  Widget _buildBigCardFront(CercleCard card) {
    final textColor =
        card.isRed ? const Color(0xFFE11D48) : const Color(0xFF111827);

    return Container(
      width: 200,
      height: 290,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _revealAccent, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: _revealAccent.withValues(alpha: 0.5),
            blurRadius: 30,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Text(
              '${card.value} ${card.suit}',
              style: TextStyle(
                color: textColor,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Column(
            children: [
              Text(
                card.suit,
                style: const TextStyle(fontSize: 62),
              ),
              Text(
                card.value,
                style: TextStyle(
                  color: textColor,
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: RotatedBox(
              quarterTurns: 2,
              child: Text(
                '${card.value} ${card.suit}',
                style: TextStyle(
                  color: textColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}