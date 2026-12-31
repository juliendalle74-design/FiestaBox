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

// ==========================================
// 0. UTILITAIRES PARTAGÉS (JOUEURS & THÈME)
// ==========================================
class _TribunalSavedPlayers {
  static const String _key = 'fiesta_saved_players';

  static Future<void> save(List<String> players) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, players);
  }
}

Future<SeasonConfig> _loadTribunalSeason() async {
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
// 1. CONFIGURATION INITIALE (CENTRALISÉE + 10 / 20 / 30 AFFAIRES)
// ==========================================
class TribunalScreen extends StatefulWidget {
  const TribunalScreen({super.key});

  @override
  State<TribunalScreen> createState() => _TribunalScreenState();
}

class _TribunalScreenState extends State<TribunalScreen> {
  int _selectedRounds = 10;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SelectPlayersScreen(
          title: '⚖️ Le Tribunal',
          startButtonLabel: 'OUVRIR L’AUDIENCE ($_selectedRounds AFFAIRES) ⚖️',
          minPlayers: 3,
          onStart: (players, _) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TribunalGameBoard(
                  initialPlayers: players,
                  totalRounds: _selectedRounds,
                ),
              ),
            );
          },
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 92,
          child: Material(
            color: Colors.transparent,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [10, 20, 30].map((count) {
                final selected = _selectedRounds == count;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ChoiceChip(
                    label: Text(
                      '$count affaires',
                      style: TextStyle(
                        color: selected ? Colors.black : Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    selected: selected,
                    selectedColor: const Color(0xFFFACC15),
                    backgroundColor: Colors.black.withValues(alpha: 0.65),
                    onSelected: (_) => setState(() => _selectedRounds = count),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 2. PLATEAU PRINCIPAL DU TRIBUNAL (SCÈNE D'AUDIENCE)
// ==========================================
class TribunalGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final int totalRounds;
  final SeasonConfig? season;

  const TribunalGameBoard({
    super.key,
    required this.initialPlayers,
    this.totalRounds = 10,
    this.season,
  });

  @override
  State<TribunalGameBoard> createState() => _TribunalGameBoardState();
}

class _TribunalGameBoardState extends State<TribunalGameBoard> {
  final Random _rand = Random();
  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  Timer? _timer;
  int _secondsLeft = 20;
  bool _timerRunning = false;
  bool _navigatedToEnd = false;
  String? _verdict; // 'COUPABLE' ou 'INNOCENT'
  int _currentRound = 0;
  int _accusedIndex = 0;

  // Filigrane "ACCUSÉ(E) : X"
  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  // Toast temporaire
  String? _toastMessage;
  Timer? _toastTimer;

  final List<String> _defaultAccusations = const [
    'A déjà stalké son ex sur les réseaux à 3h du matin.',
    'Ment souvent quand il/elle dit « J’arrive dans 5 minutes ».',
    'A déjà fait semblant de recevoir un appel pour éviter quelqu’un.',
    'A déjà gardé une veste ou un truc emprunté sans jamais le rendre.',
    'A déjà envoyé un message à la mauvaise personne en parlant d’elle.',
    'Regarde encore son téléphone en douce aux toilettes.',
    'A déjà annulé une sortie au dernier moment pour rester sous la couette.',
    'A déjà mangé le reste de quelqu’un d’autre dans le frigo.',
    'Serait capable d’oublier son propre anniversaire.',
    'A déjà ri à une blague qu’il/elle n’a pas comprise.',
    'Tient le moins bien l’alcool de tout le groupe.',
    'Est le/la plus mauvais(e) perdant(e) de la soirée.',
  ];

  late List<String> _accusations;

  bool get _isUiLocked => _toastMessage != null || _showTurnWatermark;

  String get _accusedPlayer =>
      _players.isEmpty ? 'Joueur 1' : _players[_accusedIndex % _players.length];
  String get _judgePlayer =>
      _players.isEmpty ? 'Juge' : _players[(_accusedIndex + 1) % _players.length];
  List<String> get _juryPlayers => _players
      .where((p) => p != _accusedPlayer && p != _judgePlayer)
      .toList();
  String get _currentAccusation =>
      _accusations[_currentRound % _accusations.length];

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (final p in _players) {
      _sipsTracker[p] = 0;
    }

    _accusations = List.from(_defaultAccusations)..shuffle(_rand);
    _init();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_accusedPlayer);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    super.dispose();
  }

  void _syncMixSips() {
    final mix = FiestaMixManager.instance;
    if (mix.isActive && !mix.isCompleted) {
      mix.recordCurrentGameSips(Map<String, int>.from(_sipsTracker));
    }
  }

  Future<void> _init() async {
    if (widget.season == null) {
      final season = await _loadTribunalSeason();
      if (mounted) setState(() => _season = season);
    }
    await _loadAccusationsFromJson();
    await PlayerAvatarService.loadAll();
    if (mounted) setState(() {});
  }

  Future<void> _loadAccusationsFromJson() async {
    try {
      final raw = await rootBundle.loadString('data/tribunal.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final rawList = data['accusations'] as List?;
      debugPrint(
          '✅ tribunal.json chargé : ${rawList?.length ?? 0} accusations trouvées');

      if (rawList != null && rawList.isNotEmpty) {
        final loaded = rawList.map((e) => e.toString()).toList()..shuffle(_rand);
        if (mounted) {
          setState(() => _accusations = loaded);
        }
      }
    } catch (e) {
      debugPrint('❌ ERREUR chargement data/tribunal.json : $e');
    }
  }

  void _triggerTurnWatermark(String playerName) {
    _watermarkTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _turnWatermarkName = playerName;
      _showTurnWatermark = true;
    });
    _watermarkTimer = Timer(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      setState(() => _showTurnWatermark = false);
    });
  }

  void _showToast(String msg) {
    _toastTimer?.cancel();
    setState(() => _toastMessage = msg);
    _toastTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
    });
  }

  void _showAccusationZoomDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Text('📋 ', style: TextStyle(fontSize: 22)),
            Expanded(
              child: Text(
                'CHEF D’ACCUSATION',
                style: TextStyle(
                  color: Color(0xFFFACC15),
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PlayerAvatar(
              name: _accusedPlayer,
              size: 64,
              borderColor: const Color(0xFFDC2626),
            ),
            const SizedBox(height: 12),
            Text(
              _accusedPlayer.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFEF4444),
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _currentAccusation,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFACC15),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'FERMER',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startDefenseTimer() {
    if (_isUiLocked) return;
    _timer?.cancel();
    HapticFeedback.lightImpact();
    setState(() {
      _secondsLeft = 20;
      _timerRunning = true;
      _verdict = null;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        HapticFeedback.heavyImpact();
        setState(() {
          _secondsLeft = 0;
          _timerRunning = false;
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _setVerdict(String verdict) {
    if (_isUiLocked) return;
    _timer?.cancel();
    HapticFeedback.heavyImpact();
    final accused = _accusedPlayer;

    setState(() {
      _timerRunning = false;
      _verdict = verdict;
      if (verdict == 'COUPABLE') {
        _sipsTracker[accused] = (_sipsTracker[accused] ?? 0) + 4;
      } else {
        for (final p in _players) {
          if (p != accused) {
            _sipsTracker[p] = (_sipsTracker[p] ?? 0) + 2;
          }
        }
      }
    });
    _syncMixSips();

    _showToast(
      verdict == 'COUPABLE'
          ? '🔨 $accused boit 4 gorgées !'
          : '⚖️ Le jury boit 2 gorgées !',
    );
  }

  void _nextCase() {
    if (_isUiLocked) return;
    _timer?.cancel();

    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _finishGame();
      return;
    }

    if (mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer) {
      _syncMixSips();
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) return;
    }

    if (_currentRound + 1 >= widget.totalRounds) {
      _finishGame();
      return;
    }

    setState(() {
      _currentRound++;
      _accusedIndex = (_accusedIndex + 1) % _players.length;
      _secondsLeft = 20;
      _timerRunning = false;
      _verdict = null;
    });
    _triggerTurnWatermark(_accusedPlayer);
  }

  void _finishGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _timer?.cancel();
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
          gameTitle: '⚖️ Le Tribunal',
          gameKey: 'tribunal',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => TribunalGameBoard(
                  initialPlayers: _players,
                  totalRounds: widget.totalRounds,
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
        title: Text('📜 Règles : Le Tribunal',
            style: TextStyle(
                color: _season.primary, fontWeight: FontWeight.bold)),
        content: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
                '• L’accusé(e) lit le chef d’accusation (appuie sur PREUVES pour agrandir).',
                style: TextStyle(color: Colors.white70, height: 1.4)),
            Text('• Il/elle a 20s pour se défendre.',
                style: TextStyle(color: Colors.white70, height: 1.4)),
            Text('• COUPABLE : l’accusé(e) boit 4 gorgées.',
                style: TextStyle(
                    color: Color(0xFFEF4444),
                    height: 1.4,
                    fontWeight: FontWeight.bold)),
            Text('• INNOCENT : tout le jury boit 2 gorgées !',
                style: TextStyle(
                    color: Color(0xFF22C55E),
                    height: 1.4,
                    fontWeight: FontWeight.bold)),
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
              if (name.isEmpty) return;
              if (_players.any((p) => p.toLowerCase() == name.toLowerCase())) {
                return;
              }
              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _TribunalSavedPlayers.save(_players);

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

  Widget _nameTag(String text,
      {Color bg = Colors.white, Color fg = Colors.black}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.black87, width: 1.2),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: fg,
          fontSize: 9.0,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final jury = _juryPlayers;
    const juryPositions = <Offset>[
      Offset(0.108, 0.722),
      Offset(0.302, 0.722),
      Offset(0.500, 0.722),
      Offset(0.696, 0.722),
      Offset(0.892, 0.722),
      Offset(0.108, 0.840),
      Offset(0.302, 0.840),
      Offset(0.500, 0.840),
      Offset(0.696, 0.840),
      Offset(0.892, 0.840),
    ];

    return Scaffold(
      backgroundColor: s.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final judgeSize = (w * 0.14).clamp(44.0, 72.0);
          final accusedSize = (w * 0.165).clamp(50.0, 82.0);
          final jurySize = (w * 0.105).clamp(34.0, 54.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. IMAGE SAISONNIÈRE EN ARRIÈRE-PLAN
              Positioned.fill(
                child: Image.asset(
                  s.backgroundAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              Positioned.fill(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.25),
                ),
              ),

              // 2. IMAGE DE FOND DE LA SALLE D'AUDIENCE (PNG)
              Positioned.fill(
                child: Image.asset(
                  'assets/images/tribunal_bg.png',
                  fit: BoxFit.fill,
                  errorBuilder: (_, _, _) => Container(
                    color: s.background.withValues(alpha: 0.85),
                    alignment: Alignment.center,
                    child: const Text(
                      'Image introuvable :\nassets/images/tribunal_bg.png',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ),

              // CONTENU INTERACTIF VERROUILLABLE
              Positioned.fill(
                child: AbsorbPointer(
                  absorbing: _isUiLocked,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // 3. PANNEAU BLANC "PREUVES" -> CHEF D'ACCUSATION (CLIQUABLE)
                      Positioned(
                        left: w * 0.042,
                        top: h * 0.205,
                        width: w * 0.238,
                        height: h * 0.175,
                        child: GestureDetector(
                          onTap: _isUiLocked ? null : _showAccusationZoomDialog,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      _currentAccusation,
                                      textAlign: TextAlign.center,
                                      maxLines: 6,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.18,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.black87,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    '🔍 Agrandir',
                                    style: TextStyle(
                                      color: Color(0xFFFACC15),
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // 4. TÊTE DU JUGE
                      Positioned(
                        left: w * 0.502 - judgeSize / 2,
                        top: h * 0.228 - judgeSize / 2,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PlayerAvatar(
                              name: _judgePlayer,
                              size: judgeSize,
                              borderColor: const Color(0xFFFACC15),
                            ),
                            const SizedBox(height: 2),
                            _nameTag('⚖️ $_judgePlayer',
                                bg: const Color(0xFFFACC15)),
                          ],
                        ),
                      ),

                      // 5. TÊTE DE L'ACCUSÉ(E)
                      Positioned(
                        left: w * 0.50 - accusedSize / 2,
                        top: h * 0.502 - accusedSize / 2,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PlayerAvatar(
                              name: _accusedPlayer,
                              size: accusedSize,
                              borderColor: const Color(0xFFDC2626),
                            ),
                            const SizedBox(height: 2),
                            _nameTag(_accusedPlayer,
                                bg: const Color(0xFFDC2626), fg: Colors.white),
                          ],
                        ),
                      ),

                      // 6. LES MEMBRES DU JURY SUR LES BANCS
                      for (int i = 0;
                          i < jury.length && i < juryPositions.length;
                          i++)
                        Positioned(
                          left: w * juryPositions[i].dx - jurySize / 2,
                          top: h * juryPositions[i].dy - jurySize / 2,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PlayerAvatar(
                                name: jury[i],
                                size: jurySize,
                                borderColor: Colors.white,
                              ),
                              const SizedBox(height: 1),
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: w * 0.16),
                                child: _nameTag(jury[i]),
                              ),
                            ],
                          ),
                        ),

                      // 7. HEADER UNIFIÉ EN HAUT
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 2, 8, 0),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: _isUiLocked
                                      ? null
                                      : () => Navigator.pop(context),
                                  icon: const Icon(Icons.arrow_back_rounded,
                                      color: Colors.white),
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.45),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${_currentRound + 1}/${widget.totalRounds}',
                                    style: const TextStyle(
                                      color: Color(0xFFFFB800),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.help_outline_rounded,
                                      color: Colors.white),
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.45),
                                  ),
                                  onPressed:
                                      _isUiLocked ? null : _showRulesDialog,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.person_add_alt_1_rounded,
                                      color: Color(0xFF10B981)),
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.45),
                                  ),
                                  onPressed: _isUiLocked
                                      ? null
                                      : _showAddPlayerDialog,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.emoji_events_outlined,
                                      color: Color(0xFFFFB800)),
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.45),
                                  ),
                                  onPressed: _isUiLocked
                                      ? null
                                      : _showLeaderboardDialog,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.stop_circle_outlined,
                                      color: Color(0xFFFF2A75)),
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.45),
                                  ),
                                  tooltip: 'Arrêter la partie',
                                  onPressed: _isUiLocked ? null : _finishGame,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // 8. CONTRÔLES EN BAS
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 8,
                        child: SafeArea(
                          top: false,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_verdict == null) ...[
                                SizedBox(
                                  width: double.infinity,
                                  height: 36,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      backgroundColor: _timerRunning
                                          ? const Color(0xFFEF4444)
                                          : Colors.black.withValues(alpha: 0.80),
                                      foregroundColor: Colors.white,
                                      side: BorderSide(
                                        color: _timerRunning
                                            ? const Color(0xFFFECACA)
                                            : const Color(0xFFFACC15),
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: (_timerRunning || _isUiLocked)
                                        ? null
                                        : _startDefenseTimer,
                                    icon: const Icon(Icons.timer_rounded,
                                        size: 16),
                                    label: Text(
                                      _timerRunning
                                          ? 'PLAIDOIRIE : $_secondsLeft s'
                                          : 'CHRONO 20s',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 12.5),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 44,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6),
                                            backgroundColor:
                                                const Color(0xFFDC2626),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          onPressed: _isUiLocked
                                              ? null
                                              : () => _setVerdict('COUPABLE'),
                                          child: const Text(
                                            'COUPABLE (+4 🍺)',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: SizedBox(
                                        height: 44,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6),
                                            backgroundColor:
                                                const Color(0xFF16A34A),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          onPressed: _isUiLocked
                                              ? null
                                              : () => _setVerdict('INNOCENT'),
                                          child: const Text(
                                            'INNOCENT (+2 jury)',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                SizedBox(
                                  width: double.infinity,
                                  height: 44,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFACC15),
                                      foregroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    onPressed: _isUiLocked ? null : _nextCase,
                                    child: Text(
                                      _currentRound + 1 >= widget.totalRounds
                                          ? 'VOIR LES RÉSULTATS 🏆'
                                          : 'AFFAIRE SUIVANTE ➜',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 9. TOAST TEMPORAIRE
              if (_toastMessage != null)
                Positioned.fill(
                  child: AbsorbPointer(
                    absorbing: true,
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      alignment: Alignment.center,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 28),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 20),
                        decoration: BoxDecoration(
                          color: _verdict == 'COUPABLE'
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF16A34A),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          _toastMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // 10. FILIGRANE "ACCUSÉ(E) : X"
              if (_showTurnWatermark && _players.isNotEmpty)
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
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PlayerAvatar(
                                  name: _turnWatermarkName.isEmpty
                                      ? _accusedPlayer
                                      : _turnWatermarkName,
                                  size: 86,
                                  borderColor: const Color(0xFFFACC15),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'ACCUSÉ(E) À LA BARRE',
                                  style: TextStyle(
                                    color: Color(0xFFFACC15),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 3.0,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (_turnWatermarkName.isEmpty
                                          ? _accusedPlayer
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
                ),
            ],
          );
        },
      ),
    );
  }
}