import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../season_theme.dart';
import '../select_players_screen.dart';

class _BombeSavedPlayers {
  static const String _key = 'fiesta_saved_players';

  static Future<void> save(List<String> players) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, players);
  }
}

Future<SeasonConfig> _loadBombeSeason() async {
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

class BombeScreen extends StatelessWidget {
  const BombeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectPlayersScreen(
      title: '💣 La Bombe',
      startButtonLabel: 'LANCER LA PARTIE 💥',
      limitLabel: 'LIMITE DE MANCHES',
      limitOptions: const [10, 20, 30, null],
      initialLimit: 20,
      minPlayers: 2,
      onStart: (players, limit) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BombeGameBoard(
              initialPlayers: players,
              maxRounds: limit,
            ),
          ),
        );
      },
    );
  }
}

class BombeGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxRounds; // null = Illimité

  const BombeGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
    this.maxRounds,
  });

  @override
  State<BombeGameBoard> createState() => _BombeGameBoardState();
}

class _BombeGameBoardState extends State<BombeGameBoard> {
  final Random _rand = Random();
  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  Timer? _tickTimer;
  Timer? _explodeTimer;
  Timer? _countdownTimer;

  bool _isRunning = false;
  bool _exploded = false;
  bool _pulse = false;
  bool _isDialogOpen = false;
  bool _navigatedToEnd = false;
  int _remainingSeconds = 0;
  String _currentTheme = '';
  int _round = 0;
  int _currentPlayerIndex = 0;
  String? _lastVictim;

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  List<String> _themes = [
    'Marques de voitures',
    'Trucs dans une salle de bain',
    'Prénoms qui commencent par M',
    'Pays d’Europe',
    'Choses qu’on fait en soirée',
    'Marques de fast-food',
    'Objets qu’on met dans sa poche',
    'Sports olympiques',
    'Films cultes français',
    'Trucs qu’on trouve dans un frigo',
    'Chanteurs / rappeurs francophones',
    'Villes de France',
    'Animaux dangereux',
    'Boissons de bar',
    'Trucs qu’on fait sous la douche',
    'Raisons d’arriver en retard',
    'Séries Netflix populaires',
    'Marques de vêtements',
    'Fruits et légumes',
    'Choses qui coûtent trop cher',
  ];

  bool get _isUiLocked =>
      _isRunning || _isDialogOpen || _toastMessage != null || _showTurnWatermark;

  String get _currentPlayer =>
      _players.isEmpty ? 'Joueur 1' : _players[_currentPlayerIndex % _players.length];

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (final p in _players) {
      _sipsTracker[p] = 0;
    }
    _init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentPlayer);
      }
    });
  }

  @override
  void dispose() {
    _cancelTimers();
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    if (widget.season == null) {
      final season = await _loadBombeSeason();
      if (mounted) setState(() => _season = season);
    }
    await _loadThemesFromJson();
    await PlayerAvatarService.loadAll();
    if (mounted) setState(() {});
  }

  Future<void> _loadThemesFromJson() async {
    try {
      final raw = await rootBundle.loadString('data/bombe.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final rawThemes = (data['themes'] as List?) ?? [];
      final loaded = rawThemes
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (loaded.isNotEmpty && mounted) {
        setState(() {
          _themes = loaded;
        });
      }
      debugPrint('✅ bombe.json chargé : ${loaded.length} thèmes');
    } catch (e) {
      debugPrint('❌ ERREUR chargement data/bombe.json : $e');
    }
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

  void _showToast(String message, {Color color = const Color(0xFFFF2A75)}) {
    _toastTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _toastMessage = message;
      _toastColor = color;
    });
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
    });
  }

  void _startBomb() {
    if (_isUiLocked) return;

    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _cancelTimers();
      _syncMixSips();
      mix.finishCurrentGame(context);
      return;
    }

    if (widget.maxRounds != null && _round >= widget.maxRounds!) {
      _finishGame();
      return;
    }

    _cancelTimers();
    final theme = _themes[_rand.nextInt(_themes.length)];
    final durationSec = 8 + _rand.nextInt(18);

    setState(() {
      _round++;
      _currentTheme = theme;
      _remainingSeconds = durationSec;
      _isRunning = true;
      _exploded = false;
      _pulse = false;
      _lastVictim = null;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isRunning) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
      }
    });

    _explodeTimer = Timer(Duration(seconds: durationSec), () {
      _cancelTimers();
      HapticFeedback.heavyImpact();
      if (mounted) {
        setState(() {
          _isRunning = false;
          _exploded = true;
          _remainingSeconds = 0;
        });
        _showVictimPickerDialog();
      }
    });

    _scheduleTick();
  }

  void _scheduleTick() {
    if (!_isRunning) return;
    final delayMs = _remainingSeconds <= 4
        ? 250
        : _remainingSeconds <= 8
            ? 450
            : 800;

    _tickTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted || !_isRunning) return;
      HapticFeedback.selectionClick();
      setState(() => _pulse = !_pulse);
      _scheduleTick();
    });
  }

  void _showVictimPickerDialog() {
    const int penalty = 4;
    _isDialogOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '💥 BOUM ! Qui avait la bombe ?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFF2A75),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'La victime boit 4 gorgées !',
                style: TextStyle(color: Colors.white70, fontSize: 13.5),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.42,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _players.length,
                  itemBuilder: (context, index) {
                    final player = _players[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: ListTile(
                        leading: PlayerAvatar(
                          name: player,
                          size: 36,
                          borderColor: const Color(0xFFFF2A75),
                        ),
                        title: Text(
                          player,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        trailing: const Text(
                          '+$penalty 🍺',
                          style: TextStyle(
                            color: Color(0xFFFACC15),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            _sipsTracker[player] =
                                (_sipsTracker[player] ?? 0) + penalty;
                            _lastVictim = player;
                            _currentPlayerIndex =
                                (_currentPlayerIndex + 1) % _players.length;
                          });
                          _syncMixSips();
                          Navigator.pop(ctx);
                          _isDialogOpen = false;

                          final mix = FiestaMixManager.instance;
                          if (mix.isActive &&
                              mix.mode == FiestaMixMode.fiveMinutes &&
                              mix.gameEndTime != null &&
                              DateTime.now().isAfter(mix.gameEndTime!)) {
                            _cancelTimers();
                            _syncMixSips();
                            mix.finishCurrentGame(context);
                            return;
                          }
                          if (mix.isActive &&
                              mix.mode == FiestaMixMode.oneRoundPerPlayer) {
                            _syncMixSips();
                            mix.registerTurn(context);
                            if (!mounted || mix.currentTurn >= mix.players.length) {
                              return;
                            }
                          }

                          if (widget.maxRounds != null &&
                              _round >= widget.maxRounds!) {
                            _finishGame();
                            return;
                          }

                          _showToast(
                            '💥 $player prend $penalty gorgées ! 🍺',
                            color: const Color(0xFFFF2A75),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      _isDialogOpen = false;
    });
  }

  void _cancelTimers() {
    _tickTimer?.cancel();
    _explodeTimer?.cancel();
    _countdownTimer?.cancel();
    _tickTimer = null;
    _explodeTimer = null;
    _countdownTimer = null;
  }

  void _finishGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _cancelTimers();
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
          gameTitle: '💣 La Bombe',
          gameKey: 'bombe',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => BombeGameBoard(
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

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('📜 Règles : La Bombe',
            style: TextStyle(
                color: _season.primary, fontWeight: FontWeight.bold)),
        content: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('• Un thème s’affiche à l’écran.',
                style: TextStyle(color: Colors.white70, height: 1.4)),
            Text('• Donne une réponse valable et passe vite le téléphone.',
                style: TextStyle(color: Colors.white70, height: 1.4)),
            Text('• Le chrono est caché (8 à 25s) et les vibrations accélèrent.',
                style: TextStyle(color: Color(0xFFFFB800), height: 1.4, fontWeight: FontWeight.bold)),
            Text('• BOUM ! Celui qui tient le téléphone boit 4 gorgées !',
                style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold)),
          ],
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
                      color: index == 0
                          ? const Color(0xFFFFB800)
                          : Colors.white10),
                ),
                child: Row(
                  children: [
                    PlayerAvatar(
                      name: entry.key,
                      size: 32,
                      borderColor: index == 0
                          ? const Color(0xFFFFB800)
                          : _season.primary,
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
              await _BombeSavedPlayers.save(_players);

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
    final roundText = widget.maxRounds == null
        ? 'MANCHE $_round • ∞'
        : 'MANCHE $_round / ${widget.maxRounds}';
    final isLimitReached =
        widget.maxRounds != null && _round >= widget.maxRounds! && !_isRunning;

    final bgTint = _exploded
        ? const Color(0xFF7F1D1D).withValues(alpha: 0.78)
        : _isRunning
            ? (_pulse
                ? const Color(0xFF450A0A).withValues(alpha: 0.85)
                : s.backgroundBottom.withValues(alpha: 0.88))
            : s.backgroundBottom.withValues(alpha: 0.90);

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
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    bgTint,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 18),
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
                                '💣 La Bombe',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '$roundText • ${_players.length} JOUEURS',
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
                          icon: Icon(Icons.help_outline_rounded, color: s.primary),
                          onPressed: _isUiLocked ? null : _showRulesDialog,
                        ),
                        IconButton(
                          icon: const Icon(Icons.person_add_alt_1_rounded,
                              color: Color(0xFF10B981)),
                          onPressed: _isUiLocked ? null : _showAddPlayerDialog,
                        ),
                        IconButton(
                          icon: const Icon(Icons.emoji_events_outlined,
                              color: Color(0xFFFFB800)),
                          onPressed: _isUiLocked ? null : _showLeaderboardDialog,
                        ),
                        IconButton(
                          icon: const Icon(Icons.stop_circle_outlined,
                              color: Color(0xFFFF2A75)),
                          tooltip: 'Arrêter la partie',
                          onPressed: _isUiLocked ? null : _finishGame,
                        ),
                      ],
                    ),
                    const Spacer(),
                    AnimatedScale(
                      scale: _isRunning && _pulse ? 1.14 : 1.0,
                      duration: const Duration(milliseconds: 180),
                      child: Text(
                        _exploded ? '💥' : '💣',
                        style: const TextStyle(fontSize: 120),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (!_isRunning && !_exploded) ...[
                      const Text(
                        'Prêts à passer le téléphone ?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Un thème s’affiche. Donne une réponse puis passe vite le téléphone avant que la bombe n’explose !',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 15,
                        ),
                      ),
                    ],
                    if (_isRunning) ...[
                      Text(
                        'THÈME',
                        style: TextStyle(
                          color: s.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: s.primary.withValues(alpha: 0.7),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          _currentTheme,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'TIC... TAC... PASSE LE TÉLÉPHONE !',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                    if (_exploded) ...[
                      const Text(
                        'BOUM !',
                        style: TextStyle(
                          color: Color(0xFFFACC15),
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _lastVictim != null
                            ? '$_lastVictim a pris 4 gorgées ! 🍺'
                            : 'Celui qui tient le téléphone boit 4 gorgées !',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isLimitReached ? const Color(0xFFFFB800) : s.primary,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: _isUiLocked
                              ? null
                              : (isLimitReached ? _finishGame : _startBomb),
                          child: Text(
                            isLimitReached
                                ? 'VOIR LE CLASSEMENT FINAL 🏆'
                                : (_exploded
                                    ? 'NOUVELLE BOMBE'
                                    : (_isRunning ? 'EN COURS...' : 'LANCER LA BOMBE')),
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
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
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: _toastColor,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: _toastColor.withValues(alpha: 0.55), blurRadius: 28),
                      ],
                    ),
                    child: Text(
                      _toastMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900),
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
                            name: _turnWatermarkName.isEmpty ? _currentPlayer : _turnWatermarkName,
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
                            (_turnWatermarkName.isEmpty ? _currentPlayer : _turnWatermarkName).toUpperCase(),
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