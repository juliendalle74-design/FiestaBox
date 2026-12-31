import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';
import '../season_theme.dart';
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../select_players_screen.dart';

class _KinitoSavedPlayers {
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

class KinitoSetupScreen extends StatelessWidget {
  const KinitoSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectPlayersScreen(
      title: '🎲 Kinito • Bluff',
      startButtonLabel: 'COMMENCER LE KINITO 🎲',
      limitLabel: 'LIMITE DE MANCHES',
      limitOptions: const [20, 40, 60, null],
      initialLimit: 40,
      onStart: (players, limit) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => KinitoGameBoard(
              initialPlayers: players,
              maxRounds: limit,
            ),
          ),
        );
      },
    );
  }
}

enum _KinitoPhase {
  readyToRoll,
  readyToPeek,
  rolledPrivate,
  waitingDecision,
  kinitoChallenge,
  revealed,
}

class KinitoGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxRounds;

  const KinitoGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
    this.maxRounds,
  });

  @override
  State<KinitoGameBoard> createState() => _KinitoGameBoardState();
}

class _KinitoGameBoardState extends State<KinitoGameBoard> {
  final Random _rng = Random();

  static const List<int> _scoreOrder = [
    31, 32, 41, 42, 43, 51, 52, 53, 54, 61, 62, 63, 64, 65,
    11, 22, 33, 44, 55, 66,
    21,
  ];

  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  bool _isLoading = true;
  bool _navigatedToEnd = false;
  int _currentPlayerIndex = 0;
  int _direction = 1;
  int _roundsPlayed = 0;

  int _doubleSipsTurnsLeft = 0;

  int _kinitoAttemptsLeft = 0;
  String? _kinitoTargetPlayer;
  String? _kinitoAttackerPlayer;

  _KinitoPhase _phase = _KinitoPhase.readyToRoll;
  int _die1 = 1;
  int _die2 = 2;
  bool _isRolling = false;

  int? _previousAnnounced;
  int? _currentAnnounced;
  int _selectedClaim = 21;

  String? _specialEffectBanner;
  String? _verdictTitle;
  String? _verdictSubtitle;
  bool _verdictLiarCaught = false;
  int? _nextStarterIndex;

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _turnChangeBadge;
  Timer? _turnBadgeTimer;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  Offset _cupDragOffset = Offset.zero;
  double _cupShakeEnergy = 0.0;
  bool _isHoldingCup = false;

  StreamSubscription<AccelerometerEvent>? _accelSub;
  DateTime _lastShakeTime = DateTime.fromMillisecondsSinceEpoch(0);

  bool get _isUiLocked =>
      _isRolling || _toastMessage != null || _showTurnWatermark;

  String get _currentPlayer => _players[_currentPlayerIndex % _players.length];
  int get _previousPlayerIndex =>
      (_currentPlayerIndex - _direction + _players.length) % _players.length;
  String get _previousPlayer => _players[_previousPlayerIndex];

  int get _highDie => _die1 >= _die2 ? _die1 : _die2;
  int get _lowDie => _die1 >= _die2 ? _die2 : _die1;
  int get _realScore => _highDie * 10 + _lowDie;
  int get _sipsMultiplier => _doubleSipsTurnsLeft > 0 ? 2 : 1;

  int _rankOf(int score) {
    final idx = _scoreOrder.indexOf(score);
    return idx == -1 ? 0 : idx;
  }

  List<int> get _allowedClaims {
    if (_previousAnnounced == null) return _scoreOrder;
    final minRank = _rankOf(_previousAnnounced!);
    return _scoreOrder.where((s) => _rankOf(s) >= minRank).toList();
  }

  int _sipsForScore(int score) {
    int base = 1;
    if (score == 21) return 10;
    if (score % 11 == 0) {
      base = score ~/ 11;
    }
    return base * _sipsMultiplier;
  }

  String _formatScore(int score) {
    if (score == 21) return '21 • KINITO';
    if (score % 11 == 0) return '$score (Double ${score ~/ 11})';
    if (score == 31) return '31 (Relance)';
    if (score == 41) return '41 (+1 gorgée)';
    if (score == 51) return '51 (Tous + Sens)';
    if (score == 61) return '61 (Gorgées x2)';
    return '$score';
  }

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (final p in _players) {
      _sipsTracker[p] = 0;
    }
    _initGame();
    _listenToShake();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentPlayer);
        _showTurnChangeBadge('🎲 Au tour de $_currentPlayer');
      }
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _turnBadgeTimer?.cancel();
    _accelSub?.cancel();
    super.dispose();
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

  void _showTurnChangeBadge(String label) {
    _turnBadgeTimer?.cancel();
    if (!mounted) return;
    setState(() => _turnChangeBadge = label);
    _turnBadgeTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _turnChangeBadge = null);
    });
  }

  void _listenToShake() {
    if (kIsWeb) return;
    _accelSub = accelerometerEventStream().listen((event) {
      final canRoll = _phase == _KinitoPhase.readyToRoll ||
          _phase == _KinitoPhase.kinitoChallenge;
      if (!canRoll || _isUiLocked) return;
      final magnitude = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );
      if (magnitude > 19.0) {
        final now = DateTime.now();
        if (now.difference(_lastShakeTime).inMilliseconds > 1200) {
          _lastShakeTime = now;
          _rollDice();
        }
      }
    });
  }

  Future<void> _initGame() async {
    await PlayerAvatarService.loadAll();
    if (widget.season == null) {
      _season = await _loadCurrentSeason();
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _showToast(String msg, {Color color = const Color(0xFFFF2A75)}) {
    _toastTimer?.cancel();
    setState(() {
      _toastMessage = msg;
      _toastColor = color;
    });
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
    });
  }

  void _finishGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _turnBadgeTimer?.cancel();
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
          gameTitle: '🎲 Kinito • Bluff',
          gameKey: 'kinito',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => KinitoGameBoard(
                  initialPlayers: _players,
                  season: _season,
                  maxRounds: widget.maxRounds,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _rollDice() async {
    if (_isUiLocked) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _isRolling = true;
      _verdictTitle = null;
      _verdictSubtitle = null;
      _specialEffectBanner = null;
      _cupShakeEnergy = 0;
    });

    for (int i = 0; i < 9; i++) {
      await Future.delayed(const Duration(milliseconds: 55));
      if (!mounted) return;
      setState(() {
        _die1 = _rng.nextInt(6) + 1;
        _die2 = _rng.nextInt(6) + 1;
        _cupDragOffset = Offset(
          (_rng.nextDouble() - 0.5) * 34,
          (_rng.nextDouble() - 0.5) * 20,
        );
      });
    }

    if (!mounted) return;
    _finalizeRoll();
  }

  void _finalizeRoll() {
    HapticFeedback.lightImpact();
    final high = _highDie;
    final low = _lowDie;
    _die1 = high;
    _die2 = low;
    final real = _realScore;

    if (_phase == _KinitoPhase.kinitoChallenge) {
      _kinitoAttemptsLeft--;
      setState(() {
        _isRolling = false;
        _isHoldingCup = false;
        _cupDragOffset = Offset.zero;
      });

      if (real == 21) {
        setState(() {
          _phase = _KinitoPhase.revealed;
          _verdictLiarCaught = true;
          _verdictTitle = 'INCROYABLE ! KINITO !';
          _verdictSubtitle =
              '$_kinitoTargetPlayer a refait 21 ! Le cul sec est annulé (ou renvoyé à $_kinitoAttackerPlayer) !';
          _nextStarterIndex = _currentPlayerIndex;
        });
        _showToast('🎉 INCROYABLE ! 21 !', color: const Color(0xFF10B981));
      } else if (_kinitoAttemptsLeft <= 0) {
        final loser = _kinitoTargetPlayer ?? _currentPlayer;
        final penalty = 10 * _sipsMultiplier;
        _sipsTracker[loser] = (_sipsTracker[loser] ?? 0) + penalty;
        _syncMixSips();
        setState(() {
          _phase = _KinitoPhase.revealed;
          _verdictLiarCaught = false;
          _verdictTitle = 'CUL SEC !';
          _verdictSubtitle =
              '$loser n\'a pas réussi à refaire 21 (dernier score : $real).\n$loser boit son CUL SEC !';
          _nextStarterIndex = _currentPlayerIndex;
        });
        _showToast('💥 CUL SEC pour $loser !');
      } else {
        _showToast('Raté ($real) ! Il reste $_kinitoAttemptsLeft essai(s) !');
      }
      return;
    }

    setState(() {
      _isRolling = false;
      _isHoldingCup = false;
      _cupDragOffset = Offset.zero;
      _phase = _KinitoPhase.readyToPeek;
    });
  }

  void _revealCupPrivate() {
    if (_isUiLocked || _phase != _KinitoPhase.readyToPeek) return;
    HapticFeedback.lightImpact();

    final real = _realScore;
    final allowed = _allowedClaims;
    final defaultClaim = allowed.contains(real) ? real : allowed.first;

    String? banner;
    if (real == 31) {
      banner = '31 : Tu peux relancer gratuitement !';
    } else if (real == 41) {
      final sips = 1 * _sipsMultiplier;
      _sipsTracker[_currentPlayer] = (_sipsTracker[_currentPlayer] ?? 0) + sips;
      _syncMixSips();
      banner = '41 : $_currentPlayer prend $sips gorgée(s) !';
    } else if (real == 51) {
      final sips = 1 * _sipsMultiplier;
      for (final p in _players) {
        _sipsTracker[p] = (_sipsTracker[p] ?? 0) + sips;
      }
      _syncMixSips();
      _direction = -_direction;
      banner = '51 : Tout le monde boit $sips gorgée(s) + changement de sens !';
    } else if (real == 61) {
      _doubleSipsTurnsLeft = _players.length;
      banner = '61 : Gorgées DOUBLÉES (x2) pendant 1 tour complet !';
    } else if (real % 11 == 0) {
      final sips = (real ~/ 11) * _sipsMultiplier;
      banner = 'Double ${real ~/ 11} : enjeu $sips gorgée(s) !';
    } else if (real == 21) {
      banner = '21 • KINITO ! Enjeu : CUL SEC !';
    }

    setState(() {
      _phase = _KinitoPhase.rolledPrivate;
      _selectedClaim = defaultClaim;
      _specialEffectBanner = banner;
    });
  }

  void _onCupPanStart(DragStartDetails details) {
    final canRoll = _phase == _KinitoPhase.readyToRoll ||
        _phase == _KinitoPhase.kinitoChallenge;
    if (!canRoll || _isUiLocked) return;
    setState(() {
      _isHoldingCup = true;
      _cupShakeEnergy = 0;
    });
  }

  void _onCupPanUpdate(DragUpdateDetails details) {
    final canRoll = _phase == _KinitoPhase.readyToRoll ||
        _phase == _KinitoPhase.kinitoChallenge;
    if (!canRoll || _isUiLocked) return;
    setState(() {
      _cupDragOffset = Offset(
        (_cupDragOffset.dx + details.delta.dx).clamp(-65.0, 65.0),
        (_cupDragOffset.dy + details.delta.dy).clamp(-45.0, 45.0),
      );
      _cupShakeEnergy += details.delta.distance;
      if (details.delta.distance > 2) {
        _die1 = _rng.nextInt(6) + 1;
        _die2 = _rng.nextInt(6) + 1;
      }
    });
  }

  void _onCupPanEnd(DragEndDetails details) {
    if (!_isHoldingCup) return;
    final shookEnough = _cupShakeEnergy > 45;
    setState(() {
      _isHoldingCup = false;
      _cupDragOffset = Offset.zero;
      _cupShakeEnergy = 0;
    });
    if (shookEnough) {
      _finalizeRoll();
    }
  }

  void _confirmClaim() {
    if (_isUiLocked) return;
    HapticFeedback.lightImpact();
    setState(() {
      _currentAnnounced = _selectedClaim;
      _phase = _KinitoPhase.waitingDecision;
      _currentPlayerIndex =
          (_currentPlayerIndex + _direction + _players.length) % _players.length;
      if (_doubleSipsTurnsLeft > 0) {
        _doubleSipsTurnsLeft--;
      }
    });
    _triggerTurnWatermark(_currentPlayer);
    _showTurnChangeBadge('🎲 Au tour de $_currentPlayer');
  }

  void _believe() {
    if (_isUiLocked) return;
    HapticFeedback.selectionClick();
    if (_currentAnnounced == 21) {
      setState(() {
        _kinitoTargetPlayer = _currentPlayer;
        _kinitoAttackerPlayer = _previousPlayer;
        _kinitoAttemptsLeft = 3;
        _phase = _KinitoPhase.kinitoChallenge;
      });
      _showToast('🔥 KINITO ! 3 essais pour $_currentPlayer !', color: const Color(0xFFFFB800));
      return;
    }

    setState(() {
      _previousAnnounced = _currentAnnounced;
      _phase = _KinitoPhase.readyToRoll;
    });
  }

  void _callLiar() {
    if (_isUiLocked) return;
    HapticFeedback.heavyImpact();
    final announced = _currentAnnounced ?? 0;
    final real = _realScore;
    final toldTruth = _rankOf(real) >= _rankOf(announced);

    if (announced == 21 && toldTruth) {
      setState(() {
        _kinitoTargetPlayer = _currentPlayer;
        _kinitoAttackerPlayer = _previousPlayer;
        _kinitoAttemptsLeft = 1;
        _phase = _KinitoPhase.kinitoChallenge;
      });
      _showToast('😱 VRAI 21 ! 1 seule chance !', color: const Color(0xFFFFB800));
      return;
    }

    final penalty = _sipsForScore(announced);
    final loser = toldTruth ? _currentPlayer : _previousPlayer;
    final loserIdx = toldTruth ? _currentPlayerIndex : _previousPlayerIndex;

    _sipsTracker[loser] = (_sipsTracker[loser] ?? 0) + penalty;
    _syncMixSips();

    setState(() {
      _phase = _KinitoPhase.revealed;
      _verdictLiarCaught = !toldTruth;
      _nextStarterIndex = loserIdx;

      final penaltyLabel =
          announced == 21 ? 'un CUL SEC' : '$penalty gorgée(s)';

      if (toldTruth) {
        _verdictTitle = 'Aïe ! $_previousPlayer disait vrai !';
        _verdictSubtitle =
            'Il y avait $real (annoncé $announced).\n$loser boit $penaltyLabel et relance ! 🍺';
      } else {
        _verdictTitle = 'BLUFF DÉMASQUÉ !';
        _verdictSubtitle =
            'Il y avait $real au lieu de $announced.\n$loser boit $penaltyLabel et relance ! 🍺';
      }
    });
    _showToast('💥 $loser perd ! Il relance !');
  }

  void _nextRound() {
    if (_isUiLocked) return;
    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _finishGame();
      return;
    }

    _roundsPlayed++;
    if (mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer) {
      _syncMixSips();
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) return;
    }

    if (widget.maxRounds != null && _roundsPlayed >= widget.maxRounds!) {
      _finishGame();
      return;
    }
    setState(() {
      if (_nextStarterIndex != null) {
        _currentPlayerIndex = _nextStarterIndex!;
        _nextStarterIndex = null;
      }
      _previousAnnounced = null;
      _currentAnnounced = null;
      _verdictTitle = null;
      _verdictSubtitle = null;
      _specialEffectBanner = null;
      _phase = _KinitoPhase.readyToRoll;
    });
    _triggerTurnWatermark(_currentPlayer);
    _showTurnChangeBadge('🎲 Au tour de $_currentPlayer');
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('📜 Règles : Kinito (Bluff)',
            style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Ordre de force des scores :",
                  style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text(
                "1. 21 (Kinito) est le score LE PLUS FORT !\n"
                "2. Juste derrière viennent les DOUBLES :\n"
                "   66 > 55 > 44 > 33 > 22 > 11\n"
                "3. Puis les autres scores : 65 > 64 > ... > 32 > 31",
                style: TextStyle(color: Colors.white, height: 1.4, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12),
              Text("• Maintiens appuyé sur le gobelet et secoue-le (ou secoue ton téléphone).",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 4),
              Text("• Clique ensuite sur le gobelet pour le soulever et découvrir tes dés !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 4),
              Text("• Annonce ton score (vérité ou bluff). Le perdant boit et relance !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 10),
              Text("Règles spéciales :",
                  style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text("• 31 : le lanceur peut relancer",
                  style: TextStyle(color: Colors.white70, height: 1.35)),
              Text("• 41 : le lanceur prend 1 gorgée",
                  style: TextStyle(color: Colors.white70, height: 1.35)),
              Text("• 51 : tout le monde boit 1 gorgée + changement de sens",
                  style: TextStyle(color: Colors.white70, height: 1.35)),
              Text("• 61 : gorgées doublées (x2) pendant 1 tour",
                  style: TextStyle(color: Colors.white70, height: 1.35)),
              Text("• Doubles (11 à 66) : la valeur du dé en gorgées !",
                  style: TextStyle(color: Colors.white70, height: 1.35)),
              Text("• 21 (Kinito) : CUL SEC ! 3 essais pour refaire 21 si tu crois, 1 seul si tu regardes.",
                  style: TextStyle(color: Color(0xFFFF2A75), height: 1.35, fontWeight: FontWeight.bold)),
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
    final sortedEntries = _sipsTracker.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🏆 Compteur de Gorgées',
            style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sortedEntries.length,
            itemBuilder: (context, index) {
              final entry = sortedEntries[index];
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: index == 0 ? const Color(0xFFFFB800) : Colors.white10),
                ),
                child: Row(
                  children: [
                    PlayerAvatar(
                      name: entry.key,
                      size: 32,
                      borderColor: index == 0 ? const Color(0xFFFFB800) : _season.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "${index + 1}. ${entry.key}",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text("${entry.value} 🍺",
                        style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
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

  void _showAddPlayerDialog() {
    final TextEditingController newPlayerCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('👤 Ajouter un joueur',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: newPlayerCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Nom du nouveau joueur...",
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _season.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final name = newPlayerCtrl.text.trim();
              if (name.isEmpty) return;
              if (_players.any((p) => p.toLowerCase() == name.toLowerCase())) return;

              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _KinitoSavedPlayers.save(_players);

              final mix = FiestaMixManager.instance;
              if (mix.isActive && !mix.isCompleted) {
                if (!mix.players.contains(name)) mix.players.add(name);
                mix.totalSips.putIfAbsent(name, () => 0);
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ajouter',
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDie(int value) {
    return Container(
      width: 78,
      height: 78,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFECEFF1), Color(0xFFCFD8DC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$value',
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: value == 1 || value == 6
                ? const Color(0xFFB71C1C)
                : const Color(0xFF1A1A2E),
            shadows: [
              Shadow(
                color: Colors.white.withValues(alpha: 0.8),
                offset: const Offset(0, 1),
                blurRadius: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildYamsBoard() {
    final bool isCupLifted = _phase == _KinitoPhase.rolledPrivate ||
        _phase == _KinitoPhase.revealed;

    return Container(
      width: 316,
      height: 316,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF795548), Color(0xFF4E342E), Color(0xFF2E1B16)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFFD7CCC8).withValues(alpha: 0.25),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.7),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      padding: const EdgeInsets.all(15),
      child: Container(
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            center: Alignment.center,
            radius: 0.88,
            colors: [
              Color(0xFF388E3C),
              Color(0xFF1B5E20),
              Color(0xFF0A320E),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.55),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 520),
                curve: Curves.easeOutCubic,
                bottom: isCupLifted ? 26 : 50,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 420),
                  opacity: isCupLifted ? 0.3 : 0.65,
                  child: Container(
                    width: isCupLifted ? 170 : 190,
                    height: 28,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.65),
                          blurRadius: 22,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 42,
                child: IgnorePointer(
                  ignoring: !isCupLifted,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeOutCubic,
                    opacity: isCupLifted ? 1.0 : 0.0,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 460),
                      curve: Curves.easeOutBack,
                      scale: isCupLifted ? 1.0 : 0.65,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildDie(_highDie),
                          const SizedBox(width: 24),
                          _buildDie(_lowDie),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: Duration(
                    milliseconds: (_isRolling || _isHoldingCup) ? 35 : 540),
                curve: (_isRolling || _isHoldingCup)
                    ? Curves.linear
                    : Curves.easeOutCubic,
                bottom: isCupLifted ? 142 : 60 + _cupDragOffset.dy * -0.5,
                left: 52 + _cupDragOffset.dx,
                right: 52 - _cupDragOffset.dx,
                child: GestureDetector(
                  onPanStart: _onCupPanStart,
                  onPanUpdate: _onCupPanUpdate,
                  onPanEnd: _onCupPanEnd,
                  onTap: () {
                    if (_phase == _KinitoPhase.readyToPeek) {
                      _revealCupPrivate();
                    }
                  },
                  child: AnimatedRotation(
                    duration: Duration(
                        milliseconds: (_isRolling || _isHoldingCup) ? 35 : 540),
                    curve: Curves.easeOutCubic,
                    turns: isCupLifted
                        ? -0.025
                        : (_cupDragOffset.dx * 0.0014),
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 480),
                      curve: Curves.easeOutCubic,
                      scale: isCupLifted ? 0.88 : 1.0,
                      child: const SizedBox(
                        height: 156,
                        child: CustomPaint(
                          painter: _CupPainter(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    if (_isLoading) {
      return Scaffold(
        backgroundColor: s.background,
        body: Center(child: CircularProgressIndicator(color: s.primary)),
      );
    }

    final Color mainColor = _phase == _KinitoPhase.revealed
        ? (_verdictLiarCaught ? const Color(0xFF10B981) : const Color(0xFFFF2A75))
        : (_phase == _KinitoPhase.kinitoChallenge
            ? const Color(0xFFFF2A75)
            : (_phase == _KinitoPhase.waitingDecision
                ? const Color(0xFFA855F7)
                : const Color(0xFFFF5722)));

    final String roundText = widget.maxRounds == null
        ? 'MANCHE ${_roundsPlayed + 1} • ∞'
        : 'MANCHE ${_roundsPlayed + 1} / ${widget.maxRounds}';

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
                    s.backgroundBottom.withValues(alpha: 0.8),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: _isUiLocked ? null : () => Navigator.pop(context),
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
                              Text(
                                '🎲 Kinito ${_direction == 1 ? '↻' : '↺'}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                roundText,
                                style: TextStyle(
                                  color: s.primary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_doubleSipsTurnsLeft > 0)
                          Container(
                            margin: const EdgeInsets.only(right: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFB800),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'x2',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12),
                            ),
                          ),
                        IconButton(
                            icon: Icon(Icons.help_outline_rounded, color: s.primary),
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
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PlayerAvatar(
                            name: _currentPlayer,
                            size: 44,
                            borderColor: mainColor,
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              _currentPlayer.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                shadows: [
                                  Shadow(color: mainColor.withValues(alpha: 0.9), blurRadius: 18),
                                  const Shadow(color: Colors.black, blurRadius: 8),
                                ],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_turnChangeBadge != null) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: mainColor.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: mainColor.withValues(alpha: 0.85), width: 1.4),
                        ),
                        child: Text(
                          _turnChangeBadge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_previousAnnounced != null &&
                                  _phase != _KinitoPhase.waitingDecision &&
                                  _phase != _KinitoPhase.revealed &&
                                  _phase != _KinitoPhase.kinitoChallenge)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: const Color(0xFFFFB800), width: 1.2),
                                  ),
                                  child: Text(
                                    'À battre : ${_formatScore(_previousAnnounced!)}',
                                    style: const TextStyle(
                                      color: Color(0xFFFFB800),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              _buildYamsBoard(),
                              const SizedBox(height: 18),
                              if (_phase == _KinitoPhase.readyToRoll && !_isRolling)
                                const Text(
                                  'Maintiens appuyé sur le gobelet pour le secouer\nou secoue ton téléphone !',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    height: 1.35,
                                    shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                                  ),
                                ),
                              if (_phase == _KinitoPhase.readyToPeek)
                                const Text(
                                  'Clique sur le gobelet pour\nrévéler tes dés en secret ! 👀',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFFFFB800),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    height: 1.35,
                                    shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                                  ),
                                ),
                              if (_phase == _KinitoPhase.kinitoChallenge)
                                Text(
                                  'DÉFI KINITO (21) !\n$_kinitoAttemptsLeft tentative(s) pour éviter le CUL SEC !',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFFFB800),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    height: 1.35,
                                    shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                                  ),
                                ),
                              if (_phase == _KinitoPhase.rolledPrivate) ...[
                                if (_specialEffectBanner != null)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.65),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: const Color(0xFFFFB800)),
                                    ),
                                    child: Text(
                                      _specialEffectBanner!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFFFFB800),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: mainColor,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'RÉEL : ${_formatScore(_realScore)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.black,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                                const Text(
                                  'Choisis ton annonce (Vérité ou Bluff) :',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children: _allowedClaims.map((score) {
                                    final selected = score == _selectedClaim;
                                    final isReal = score == _realScore;
                                    return ChoiceChip(
                                      label: Text(
                                        score == 21
                                            ? '21 ★'
                                            : (isReal ? '$score (Réel)' : '$score'),
                                      ),
                                      selected: selected,
                                      onSelected: (_) =>
                                          setState(() => _selectedClaim = score),
                                      selectedColor: const Color(0xFF10B981),
                                      backgroundColor: Colors.black.withValues(alpha: 0.55),
                                      side: BorderSide(
                                        color: selected
                                            ? const Color(0xFF10B981)
                                            : Colors.white30,
                                      ),
                                      labelStyle: TextStyle(
                                        color: selected ? Colors.black : Colors.white,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                              if (_phase == _KinitoPhase.waitingDecision) ...[
                                Text(
                                  '$_previousPlayer annonce :',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      shadows: [Shadow(color: Colors.black, blurRadius: 6)]),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatScore(_currentAnnounced ?? 0),
                                  style: const TextStyle(
                                    color: Color(0xFFFFB800),
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                    shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _currentAnnounced == 21
                                      ? 'Enjeu : CUL SEC ! (3 essais si tu crois, 1 si tu regardes)'
                                      : 'Enjeu : ${_sipsForScore(_currentAnnounced ?? 0)} gorgée(s) 🍺',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                                  ),
                                ),
                              ],
                              if (_phase == _KinitoPhase.revealed) ...[
                                Text(
                                  _verdictTitle ?? '',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _verdictSubtitle ?? '',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    height: 1.4,
                                    shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_phase == _KinitoPhase.readyToRoll)
                      _KinitoButton3D(
                        label: _isRolling ? 'SECOUSSE...' : 'SECOUER LES DÉS 🎲',
                        color: const Color(0xFFFF5722),
                        textColor: Colors.white,
                        onTap: _isUiLocked ? () {} : _rollDice,
                      ),
                    if (_phase == _KinitoPhase.readyToPeek)
                      _KinitoButton3D(
                        label: 'SOULEVER LE GOBELET 👀',
                        color: const Color(0xFFFFB800),
                        textColor: Colors.black,
                        onTap: _revealCupPrivate,
                      ),
                    if (_phase == _KinitoPhase.kinitoChallenge)
                      _KinitoButton3D(
                        label: _isRolling
                            ? 'SECOUSSE...'
                            : 'TENTER 21 ($_kinitoAttemptsLeft restant)',
                        color: const Color(0xFFFF2A75),
                        textColor: Colors.white,
                        onTap: _isUiLocked ? () {} : _rollDice,
                      ),
                    if (_phase == _KinitoPhase.rolledPrivate)
                      (_realScore == 31)
                          ? Row(
                              children: [
                                Expanded(
                                  child: _KinitoButton3D(
                                    label: 'RELANCER (31) 🎲',
                                    color: const Color(0xFFFFB800),
                                    textColor: Colors.black,
                                    onTap: _rollDice,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _KinitoButton3D(
                                    label: 'ANNONCER $_selectedClaim',
                                    color: const Color(0xFF10B981),
                                    textColor: Colors.black,
                                    onTap: _confirmClaim,
                                  ),
                                ),
                              ],
                            )
                          : _KinitoButton3D(
                              label: 'CACHER & ANNONCER ${_formatScore(_selectedClaim)}',
                              color: const Color(0xFF10B981),
                              textColor: Colors.black,
                              onTap: _confirmClaim,
                            ),
                    if (_phase == _KinitoPhase.waitingDecision)
                      Row(
                        children: [
                          Expanded(
                            child: _KinitoButton3D(
                              label: 'J\'Y CROIS ✅',
                              color: const Color(0xFF10B981),
                              textColor: Colors.black,
                              onTap: _believe,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _KinitoButton3D(
                              label: 'MENTEUR ! 💥',
                              color: const Color(0xFFFF2A75),
                              textColor: Colors.white,
                              onTap: _callLiar,
                            ),
                          ),
                        ],
                      ),
                    if (_phase == _KinitoPhase.revealed)
                      _KinitoButton3D(
                        label: 'NOUVELLE MANCHE 🚀',
                        color: const Color(0xFFFF5722),
                        textColor: Colors.white,
                        onTap: _nextRound,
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
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: _toastColor,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: _toastColor.withValues(alpha: 0.6),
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
                          fontWeight: FontWeight.w900),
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
                    color: Colors.black.withValues(alpha: 0.42),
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
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            (_turnWatermarkName.isEmpty
                                    ? _currentPlayer
                                    : _turnWatermarkName)
                                .toUpperCase(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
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
}

class _CupPainter extends CustomPainter {
  const _CupPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final topY = h * 0.10;
    final bottomY = h * 0.88;
    final topLeft = w * 0.18;
    final topRight = w * 0.82;
    final bottomLeft = w * 0.06;
    final bottomRight = w * 0.94;

    final bodyPath = Path()
      ..moveTo(topLeft, topY)
      ..lineTo(topRight, topY)
      ..quadraticBezierTo(w * 0.91, h * 0.5, bottomRight, bottomY)
      ..arcToPoint(
        Offset(bottomLeft, bottomY),
        radius: Radius.elliptical(w * 0.44, h * 0.11),
        clockwise: true,
      )
      ..quadraticBezierTo(w * 0.09, h * 0.5, topLeft, topY)
      ..close();

    final bodyGradient = LinearGradient(
      colors: const [
        Color(0xFF2B0E18),
        Color(0xFF7B1F3A),
        Color(0xFF9C2E4E),
        Color(0xFF5A1529),
        Color(0xFF230A13),
      ],
      stops: const [0.0, 0.25, 0.46, 0.78, 1.0],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawShadow(bodyPath, Colors.black, 14, true);
    canvas.drawPath(bodyPath, Paint()..shader = bodyGradient);

    final glossPath = Path()
      ..moveTo(w * 0.31, topY + 6)
      ..lineTo(w * 0.42, topY + 6)
      ..quadraticBezierTo(w * 0.39, h * 0.5, w * 0.35, bottomY - 4)
      ..lineTo(w * 0.24, bottomY - 4)
      ..quadraticBezierTo(w * 0.27, h * 0.5, w * 0.31, topY + 6)
      ..close();

    canvas.drawPath(
      glossPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.03),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    final bandPath = Path()
      ..moveTo(bottomLeft + 3, bottomY - 12)
      ..arcToPoint(
        Offset(bottomRight - 3, bottomY - 12),
        radius: Radius.elliptical(w * 0.44, h * 0.095),
        clockwise: false,
      );
    canvas.drawPath(
      bandPath,
      Paint()
        ..color = const Color(0xFFD4AF37)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );

    final stitchPaint = Paint()
      ..color = const Color(0xFFFFE082).withValues(alpha: 0.65)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i <= 16; i++) {
      final t = i / 16.0;
      final x = (bottomLeft + 10) + ((bottomRight - 10) - (bottomLeft + 10)) * t;
      final curveY = bottomY - 22 + sin(t * pi) * 7.5;
      canvas.drawCircle(Offset(x, curveY), 1.1, stitchPaint);
    }

    final topRect = Rect.fromCenter(
      center: Offset(w * 0.5, topY),
      width: topRight - topLeft,
      height: h * 0.16,
    );
    canvas.drawOval(
      topRect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.35),
          radius: 0.9,
          colors: const [
            Color(0xFF9C2E4E),
            Color(0xFF4A1223),
            Color(0xFF230A13),
          ],
        ).createShader(topRect),
    );
    canvas.drawOval(
      topRect,
      Paint()
        ..color = const Color(0xFFD4AF37).withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final cx = w * 0.5;
    final cy = h * 0.46;
    final emblem = Path()
      ..moveTo(cx, cy - 11)
      ..lineTo(cx + 11, cy)
      ..lineTo(cx, cy + 11)
      ..lineTo(cx - 11, cy)
      ..close();
    canvas.drawPath(
      emblem,
      Paint()..color = const Color(0xFFD4AF37).withValues(alpha: 0.85),
    );
    canvas.drawPath(
      emblem,
      Paint()
        ..color = const Color(0xFF3E101F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _KinitoButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _KinitoButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_KinitoButton3D> createState() => _KinitoButton3DState();
}

class _KinitoButton3DState extends State<_KinitoButton3D> {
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
        height: 58,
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
                  borderRadius: BorderRadius.circular(18),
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
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: widget.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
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