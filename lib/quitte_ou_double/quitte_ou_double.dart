import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';
import '../season_theme.dart';
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../select_players_screen.dart';

const String kQuitteJsonUrl =
    'https://raw.githubusercontent.com/juliendalle74-design/FiestaBox/refs/heads/main/data/quitte_ou_double.json';

class _QuitteDataRepository {
  static const String _cacheKey = 'fiesta_quitte_json_cache';

  static Future<Map<String, List<String>>> loadDefis({
    required List<String> fallbackFacile,
    required List<String> fallbackMoyen,
    required List<String> fallbackDifficile,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic>? remoteData;

    try {
      final response = await http
          .get(Uri.parse(kQuitteJsonUrl))
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          remoteData = decoded;
          await prefs.setString(_cacheKey, jsonEncode(decoded));
        }
      }
    } catch (_) {}

    if (remoteData == null) {
      final cached = prefs.getString(_cacheKey);
      if (cached != null) {
        try {
          final decoded = jsonDecode(cached);
          if (decoded is Map<String, dynamic>) {
            remoteData = decoded;
          }
        } catch (_) {}
      }
    }

    List<String> mergeUnique(List<String> base, dynamic extraRaw) {
      final seen = <String>{};
      final result = <String>[];

      void addIfNew(String item) {
        final trimmed = item.trim();
        if (trimmed.isEmpty) return;
        final key = trimmed.toLowerCase();
        if (seen.add(key)) {
          result.add(trimmed);
        }
      }

      if (extraRaw is List) {
        for (final e in extraRaw) {
          addIfNew(e.toString());
        }
      }
      if (result.isEmpty) {
        for (final e in base) {
          addIfNew(e);
        }
      }
      return result;
    }

    return {
      'facile': mergeUnique(fallbackFacile, remoteData?['facile']),
      'moyen': mergeUnique(fallbackMoyen, remoteData?['moyen']),
      'difficile': mergeUnique(fallbackDifficile, remoteData?['difficile']),
    };
  }
}

class _QuitteSavedPlayers {
  static const String _key = 'fiesta_saved_players';

  static Future<void> save(List<String> players) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, players);
  }
}

const List<String> _fallbackFacile = [
  "Cite 3 marques de chocolat en moins de 5 secondes.",
  "Fais 5 sauts sur place en levant les bras très haut.",
  "Imite le son d'un canard pendant 10 secondes.",
];

const List<String> _fallbackMoyen = [
  "Fais 20 squats en chantant 'Une souris verte'.",
  "Parle avec un accent anglais exagéré pendant tout le tour suivant.",
  "Raconte ton plus grand moment de solitude en public.",
];

const List<String> _fallbackDifficile = [
  "Reste en position de chaise contre le mur pendant 1 minute 30.",
  "Fais 30 pompes ou 50 squats en comptant à voix haute.",
  "Montre la photo la plus embarrassante de toi sur ton téléphone.",
];

class QuitteOuDoubleScreen extends StatelessWidget {
  const QuitteOuDoubleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectPlayersScreen(
      title: '💰 Quitte ou Double',
      startButtonLabel: 'LANCER LES DÉFIS 🔥',
      limitLabel: 'LIMITE DE MANCHES',
      limitOptions: const [50, 100, 150, null],
      initialLimit: 50,
      onStart: (players, limit) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QuitteOuDoubleGameBoard(
              initialPlayers: players,
              maxRounds: limit,
            ),
          ),
        );
      },
    );
  }
}

class QuitteOuDoubleGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxRounds;

  const QuitteOuDoubleGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
    this.maxRounds,
  });

  @override
  State<QuitteOuDoubleGameBoard> createState() => _QuitteOuDoubleGameBoardState();
}

class _QuitteOuDoubleGameBoardState extends State<QuitteOuDoubleGameBoard> {
  static const int _maxLevel = 3;

  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  final Random _rng = Random();
  List<String> _facilePool = List.from(_fallbackFacile);
  List<String> _moyenPool = List.from(_fallbackMoyen);
  List<String> _difficilePool = List.from(_fallbackDifficile);

  final Set<String> _usedFacile = {};
  final Set<String> _usedMoyen = {};
  final Set<String> _usedDifficile = {};

  int _currentPlayerIndex = 0;
  int _roundsPlayed = 0;
  int _currentSips = 2;
  int _currentLevel = 1;
  String _currentDefi = "";
  bool _defiLaunched = false;
  bool _defiSuccess = false;
  bool _isDistributionOpen = false;
  bool _navigatedToEnd = false;

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  double _rotateX = 0.0;
  double _rotateY = 0.0;

  bool get _isUiLocked =>
      _isDistributionOpen || _toastMessage != null || _showTurnWatermark;

  String get _currentPlayer =>
      _players.isEmpty ? 'Joueur 1' : _players[_currentPlayerIndex % _players.length];

  bool get _canDouble => _currentLevel < _maxLevel;

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
    _loadAvatars();
    _loadRemoteDefis();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentPlayer);
      }
    });
  }

  Future<void> _loadAvatars() async {
    await PlayerAvatarService.loadAll();
    if (mounted) setState(() {});
  }

  Future<void> _loadRemoteDefis() async {
    final pools = await _QuitteDataRepository.loadDefis(
      fallbackFacile: _fallbackFacile,
      fallbackMoyen: _fallbackMoyen,
      fallbackDifficile: _fallbackDifficile,
    );
    if (!mounted) return;
    setState(() {
      _facilePool = pools['facile']!;
      _moyenPool = pools['moyen']!;
      _difficilePool = pools['difficile']!;
    });
  }

  @override
  void dispose() {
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

  void _showToast(String msg, {Color color = const Color(0xFFFF2A75)}) {
    _toastTimer?.cancel();
    if (!mounted) return;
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
          gameTitle: '💰 Quitte ou Double',
          gameKey: 'quitte_ou_double',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => QuitteOuDoubleGameBoard(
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

  String _pickUniqueDefi(List<String> pool, Set<String> used) {
    if (pool.isEmpty) return "Fais 10 squats et bois une gorgée !";
    final available = pool.where((d) => !used.contains(d)).toList();
    if (available.isEmpty) {
      used.clear();
      return _pickUniqueDefi(pool, used);
    }
    final chosen = available[_rng.nextInt(available.length)];
    used.add(chosen);
    return chosen;
  }

  void _flipAndGenerateDefi() {
    if (_isUiLocked || _defiLaunched) return;
    final String defi = _currentLevel <= 1
        ? _pickUniqueDefi(_facilePool, _usedFacile)
        : (_currentLevel == 2
            ? _pickUniqueDefi(_moyenPool, _usedMoyen)
            : _pickUniqueDefi(_difficilePool, _usedDifficile));

    setState(() {
      _currentDefi = defi;
      _defiLaunched = true;
      _defiSuccess = false;
    });
  }

  void _onDefiSuccess() {
    if (_isUiLocked) return;
    setState(() => _defiSuccess = true);
  }

  void _onDefiFail() {
    if (_isUiLocked) return;
    final String player = _currentPlayer;
    _sipsTracker[player] = (_sipsTracker[player] ?? 0) + _currentSips;
    _syncMixSips();

    _toastTimer?.cancel();
    setState(() {
      _toastMessage = "💥 PERDU !\n$player boit $_currentSips gorgée(s) 🍺";
      _toastColor = const Color(0xFFFF2A75);
    });

    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
      _nextPlayer();
    });
  }

  void _quitter() {
    if (_isUiLocked) return;
    final String winner = _currentPlayer;
    final Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = _currentSips;
    const Color accent = Color(0xFF10B981);

    _isDistributionOpen = true;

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
                              boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 30)],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🎉', style: TextStyle(fontSize: 42)),
                                const SizedBox(height: 6),
                                const Text(
                                  'TU QUITTES !',
                                  style: TextStyle(color: accent, fontSize: 23, fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$winner distribue $_currentSips gorgée(s)',
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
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
                                            PlayerAvatar(
                                              name: player,
                                              size: 36,
                                              borderColor: assigned > 0 ? accent : Colors.white24,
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
                                  child: _QuitteButton3D(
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
                                      _syncMixSips();
                                      _isDistributionOpen = false;
                                      Navigator.pop(context);
                                      _nextPlayer();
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
    ).then((_) {
      _isDistributionOpen = false;
    });
  }

  void _doubler() {
    if (_isUiLocked) return;
    if (!_canDouble) {
      _quitter();
      return;
    }
    setState(() {
      _currentSips *= 2;
      _currentLevel = (_currentLevel + 1).clamp(1, _maxLevel);
      _defiLaunched = false;
      _defiSuccess = false;
      _currentDefi = "";
    });
  }

  void _nextPlayer() {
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
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _currentSips = 2;
      _currentLevel = 1;
      _currentDefi = "";
      _defiLaunched = false;
      _defiSuccess = false;
    });
    _triggerTurnWatermark(_currentPlayer);
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('📜 Règles : Quitte ou Double', style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("1. Mise de départ : 2 gorgées.", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("2. Touche la carte pour révéler ton défi (Facile → Moyen → Difficile).", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("3. Si tu réussis : Quitte ou Double jusqu'au 3e défi (2 → 4 → 8). Au 3e défi réussi, tu distribues direct !", style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text("4. Si tu échoues : tu bois toute la cagnotte accumulée !", style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold)),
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
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: index == 0 ? const Color(0xFFFFB800) : Colors.white10),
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
                        style: TextStyle(color: Colors.white, fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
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

  void _showAddPlayerDialog() {
    final TextEditingController newPlayerCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('👤 Ajouter un joueur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
              String name = newPlayerCtrl.text.trim();
              if (name.isEmpty) return;
              if (_players.any((p) => p.toLowerCase() == name.toLowerCase())) return;

              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _QuitteSavedPlayers.save(_players);

              final mix = FiestaMixManager.instance;
              if (mix.isActive && !mix.isCompleted) {
                if (!mix.players.contains(name)) mix.players.add(name);
                mix.totalSips.putIfAbsent(name, () => 0);
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ajouter', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _updateTilt(Offset localPosition, Size size) {
    final dx = (localPosition.dx / size.width) - 0.5;
    final dy = (localPosition.dy / size.height) - 0.5;
    setState(() {
      _rotateY = dx * 0.14;
      _rotateX = -dy * 0.14;
    });
  }

  void _resetTilt() {
    setState(() {
      _rotateX = 0.0;
      _rotateY = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final String currentPlayerName = _currentPlayer;
    final String roundText = widget.maxRounds == null
        ? 'MANCHE ${_roundsPlayed + 1} • ∞'
        : 'MANCHE ${_roundsPlayed + 1} / ${widget.maxRounds}';

    Color levelColor;
    String levelBadgeText;
    if (_defiSuccess && !_canDouble) {
      levelColor = const Color(0xFF10B981);
      levelBadgeText = "3/3 RÉUSSI — DISTRIBUTION 🎉";
    } else if (_defiSuccess) {
      levelColor = const Color(0xFF10B981);
      levelBadgeText = "DÉFI RÉUSSI 🎉";
    } else if (_currentLevel <= 1) {
      levelColor = const Color(0xFF10B981);
      levelBadgeText = "DÉFI FACILE";
    } else if (_currentLevel == 2) {
      levelColor = const Color(0xFFFFB800);
      levelBadgeText = "DÉFI MOYEN";
    } else {
      levelColor = const Color(0xFFFF2A75);
      levelBadgeText = "DÉFI DIFFICILE";
    }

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
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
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
                              const Text(
                                '💰 Quitte ou Double',
                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '$roundText  •  DÉFI $_currentLevel/$_maxLevel',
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
                        IconButton(icon: Icon(Icons.help_outline_rounded, color: s.primary), onPressed: _isUiLocked ? null : _showRulesDialog),
                        IconButton(icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF10B981)), onPressed: _isUiLocked ? null : _showAddPlayerDialog),
                        IconButton(icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)), onPressed: _isUiLocked ? null : _showLeaderboardDialog),
                        IconButton(
                          icon: const Icon(Icons.stop_circle_outlined, color: Color(0xFFFF2A75)),
                          tooltip: 'Arrêter la partie',
                          onPressed: _isUiLocked ? null : _finishGame,
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 10),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PlayerAvatar(name: currentPlayerName, size: 46, borderColor: levelColor),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  currentPlayerName.toUpperCase(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                    shadows: [
                                      Shadow(color: levelColor.withValues(alpha: 0.9), blurRadius: 18),
                                      const Shadow(color: Colors.black, blurRadius: 8),
                                    ],
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "CAGNOTTE : $_currentSips GORGÉE(S) 🍺",
                            style: TextStyle(
                              color: levelColor,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                              shadows: const [Shadow(color: Colors.black, blurRadius: 10)],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size = Size(constraints.maxWidth, constraints.maxHeight);
                          final tiltMatrix = Matrix4.identity()
                            ..setEntry(3, 2, 0.0014)
                            ..rotateX(_rotateX)
                            ..rotateY(_rotateY);

                          return MouseRegion(
                            onHover: (e) => _updateTilt(e.localPosition, size),
                            onExit: (_) => _resetTilt(),
                            child: GestureDetector(
                              onTap: !_defiLaunched ? _flipAndGenerateDefi : null,
                              onPanUpdate: (d) => _updateTilt(d.localPosition, size),
                              onPanEnd: (_) => _resetTilt(),
                              onTapCancel: _resetTilt,
                              child: TweenAnimationBuilder<Matrix4>(
                                duration: const Duration(milliseconds: 160),
                                curve: Curves.easeOutCubic,
                                tween: Matrix4Tween(begin: tiltMatrix, end: tiltMatrix),
                                builder: (context, matrix, child) => Transform(
                                  alignment: Alignment.center,
                                  transform: matrix,
                                  child: child,
                                ),
                                child: _buildCard3D(levelColor, levelBadgeText, s),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_defiLaunched && !_defiSuccess)
                      Row(
                        children: [
                          Expanded(
                            child: _QuitteButton3D(
                              label: 'ÉCHOUÉ 💥',
                              color: const Color(0xFFFF2A75),
                              textColor: Colors.white,
                              onTap: _onDefiFail,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuitteButton3D(
                              label: 'RÉUSSI 🎉',
                              color: const Color(0xFF10B981),
                              textColor: Colors.black,
                              onTap: _onDefiSuccess,
                            ),
                          ),
                        ],
                      )
                    else if (!_defiLaunched)
                      _QuitteButton3D(
                        label: 'RÉVÉLER LE DÉFI 🎴',
                        color: s.primary,
                        textColor: Colors.black,
                        onTap: _flipAndGenerateDefi,
                      )
                    else if (_canDouble)
                      Row(
                        children: [
                          Expanded(
                            child: _QuitteButton3D(
                              label: 'QUITTER (${_currentSips}g) 🚪',
                              color: const Color(0xFF10B981),
                              textColor: Colors.black,
                              onTap: _quitter,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuitteButton3D(
                              label: 'DOUBLER (${_currentSips * 2}g) 🚀',
                              color: const Color(0xFFA855F7),
                              textColor: Colors.white,
                              onTap: _doubler,
                            ),
                          ),
                        ],
                      )
                    else
                      _QuitteButton3D(
                        label: 'DISTRIBUER (${_currentSips}g) 🎉',
                        color: const Color(0xFF10B981),
                        textColor: Colors.black,
                        onTap: _quitter,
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
                  color: Colors.black.withValues(alpha: 0.48),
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
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ),
            ),
          if (_showTurnWatermark && _players.isNotEmpty)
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
                            name: _turnWatermarkName.isEmpty ? currentPlayerName : _turnWatermarkName,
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
                            (_turnWatermarkName.isEmpty ? currentPlayerName : _turnWatermarkName).toUpperCase(),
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

  Widget _buildCard3D(Color levelColor, String levelBadgeText, SeasonConfig season) {
    const double depth = 8.0;
    return Stack(
      children: [
        Positioned(
          top: depth,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: levelColor.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(28),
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
              gradient: RadialGradient(
                center: const Alignment(0, -0.3),
                radius: 1.1,
                colors: [
                  levelColor.withValues(alpha: 0.30),
                  season.surface,
                  const Color(0xFF090717),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: levelColor.withValues(alpha: 0.85), width: 2.2),
              boxShadow: [
                BoxShadow(color: levelColor.withValues(alpha: 0.35), blurRadius: 24, spreadRadius: 1),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    decoration: BoxDecoration(
                      color: levelColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _defiLaunched ? levelBadgeText : "TOUCHE LA CARTE",
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: !_defiLaunched
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.touch_app_rounded, size: 68, color: levelColor),
                                  const SizedBox(height: 14),
                                  const Text(
                                    "Touche pour révéler ton défi !",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900),
                                  ),
                                ],
                              )
                            : Text(
                                _defiSuccess
                                    ? (_canDouble
                                        ? "Bravo !\n\nChoisis en bas : QUITTER pour distribuer tes $_currentSips gorgées, ou DOUBLER pour tenter ${_currentSips * 2} gorgées !"
                                        : "Grand chelem (3/3) !\n\nAppuie sur DISTRIBUER pour répartir tes $_currentSips gorgées.")
                                    : _currentDefi,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w900,
                                  height: 1.35,
                                  shadows: [Shadow(color: Colors.black87, blurRadius: 12)],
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
      ],
    );
  }
}

class _QuitteButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _QuitteButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_QuitteButton3D> createState() => _QuitteButton3DState();
}

class _QuitteButton3DState extends State<_QuitteButton3D> {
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
                ),
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.textColor,
                    fontSize: 14,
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