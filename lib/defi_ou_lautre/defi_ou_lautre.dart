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

class _DefiSavedPlayers {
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

class _DefiImageHelper {
  static const Map<String, String> _keywordToFluent3D = {
    'pompe': 'person_lifting_weights_3d_default.png',
    'pompes': 'person_lifting_weights_3d_default.png',
    'squat': 'person_lifting_weights_3d_default.png',
    'squats': 'person_lifting_weights_3d_default.png',
    'danse': 'woman_dancing_3d_default.png',
    'chanson': 'microphone_3d.png',
    'chante': 'musical_notes_3d.png',
    'imite': 'performing_arts_3d.png',
    'mime': 'performing_arts_3d.png',
    'compliment': 'smiling_face_with_hearts_3d.png',
    'qualité': 'smiling_face_with_hearts_3d.png',
    'qualités': 'smiling_face_with_hearts_3d.png',
    'bisou': 'kiss_mark_3d.png',
    'câlin': 'smiling_face_with_open_hands_3d.png',
    'embarrassant': 'flushed_face_3d.png',
    'embarrassante': 'flushed_face_3d.png',
    'honte': 'see-no-evil_monkey_3d.png',
    'secret': 'shushing_face_3d.png',
    'mensonge': 'lying_face_3d.png',
    'téléphone': 'mobile_phone_3d.png',
    'message': 'speech_balloon_3d.png',
    'photo': 'camera_with_flash_3d.png',
    'selfie': 'selfie_3d_default.png',
    'alcool': 'clinking_beer_mugs_3d.png',
    'bière': 'beer_mug_3d.png',
    'verre': 'clinking_glasses_3d.png',
    'bois': 'clinking_beer_mugs_3d.png',
    'tatouage': 'crayon_3d.png',
    'dessiner': 'crayon_3d.png',
    'visage': 'smiling_face_with_tear_3d.png',
    'accent': 'speaking_head_3d.png',
    'poule': 'chicken_3d.png',
    'chat': 'cat_face_3d.png',
    'chien': 'dog_face_3d.png',
    'rire': 'face_with_tears_of_joy_3d.png',
    'grimace': 'zany_face_3d.png',
    'ex': 'broken_heart_3d.png',
    'crush': 'smiling_face_with_heart-eyes_3d.png',
    'amour': 'red_heart_3d.png',
  };

  static String pickImageUrl(String text, {bool isMystery = false}) {
    final lower = text.toLowerCase();
    for (final entry in _keywordToFluent3D.entries) {
      final pattern = RegExp('(^|[^a-zà-ÿ])${RegExp.escape(entry.key)}([^a-zà-ÿ]|\$)');
      if (pattern.hasMatch(lower)) {
        return 'https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/${_formatFolder(entry.value)}/3D/${entry.value}';
      }
    }
    return isMystery
        ? 'https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Performing%20arts/3D/performing_arts_3d.png'
        : 'https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Fire/3D/fire_3d.png';
  }

  static String _formatFolder(String filename) {
    final name = filename
        .replaceAll('_3d_default.png', '')
        .replaceAll('_3d.png', '')
        .replaceAll('_', ' ');
    return Uri.encodeComponent(name[0].toUpperCase() + name.substring(1));
  }
}

class DefiPair {
  final String id;
  final String defiA;
  final int sipsA;
  final String defiB;
  final int sipsB;

  DefiPair({
    required this.id,
    required this.defiA,
    required this.sipsA,
    required this.defiB,
    required this.sipsB,
  });

  factory DefiPair.fromJson(Map<String, dynamic> json) {
    return DefiPair(
      id: json['id']?.toString() ?? '',
      defiA: json['defiA']?.toString() ?? '',
      sipsA: json['sipsA'] is int ? json['sipsA'] : 2,
      defiB: json['defiB']?.toString() ?? '',
      sipsB: json['sipsB'] is int ? json['sipsB'] : 3,
    );
  }
}

final List<DefiPair> _fallbackPairs = [
  DefiPair(
    id: 'fb_1',
    defiA: "Fais 10 pompes ou 15 squats en comptant très fort.",
    sipsA: 2,
    defiB: "Laisse le joueur à ta droite te dessiner un tatouage au stylo sur le visage.",
    sipsB: 4,
  ),
  DefiPair(
    id: 'fb_2',
    defiA: "Cite 3 qualités de la personne en face de toi.",
    sipsA: 2,
    defiB: "Raconte la chose la plus embarrassante que tu as faite sous l'effet de l'alcool.",
    sipsB: 5,
  ),
];

class DefiOuLautreSetupScreen extends StatelessWidget {
  const DefiOuLautreSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectPlayersScreen(
      title: '🎭 Défi ou L\'Autre',
      startButtonLabel: 'COMMENCER LA SOIRÉE 🎭',
      limitLabel: 'LIMITE DE DÉFIS',
      limitOptions: const [50, 100, 150, null],
      initialLimit: 50,
      onStart: (players, limit) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DefiOuLautreGameBoard(
              initialPlayers: players,
              maxRounds: limit,
            ),
          ),
        );
      },
    );
  }
}

class DefiOuLautreGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxRounds;

  const DefiOuLautreGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
    this.maxRounds,
  });

  @override
  State<DefiOuLautreGameBoard> createState() => _DefiOuLautreGameBoardState();
}

class _DefiOuLautreGameBoardState extends State<DefiOuLautreGameBoard> {
  static const String _jsonUrl =
      'https://raw.githubusercontent.com/juliendalle74-design/FiestaBox/refs/heads/main/data/defi_ou_lautre.json';

  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  List<DefiPair> _allPairs = [];
  bool _isLoading = true;
  bool _navigatedToEnd = false;

  int _currentPlayerIndex = 0;
  int _roundsPlayed = 0;
  late DefiPair _currentPair;

  bool _isMysteryRevealed = false;
  bool _hasChosenChoice = false;

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _turnChangeBadge;
  Timer? _turnBadgeTimer;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  double _rotateX = 0.0;
  double _rotateY = 0.0;

  bool get _isUiLocked => _toastMessage != null || _showTurnWatermark;

  String get _currentPlayer =>
      _players.isEmpty ? 'Joueur 1' : _players[_currentPlayerIndex % _players.length];

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
    _loadDefis();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentPlayer);
        _showTurnChangeBadge('🎭 Au tour de $_currentPlayer');
      }
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    _turnBadgeTimer?.cancel();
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

  Future<void> _loadDefis() async {
    await PlayerAvatarService.loadAll();
    if (widget.season == null) {
      _season = await _loadCurrentSeason();
    }
    final prefs = await SharedPreferences.getInstance();
    String? rawJson;

    try {
      final res = await http.get(Uri.parse(_jsonUrl)).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        rawJson = res.body;
        await prefs.setString('cache_defi_ou_lautre', rawJson);
      }
    } catch (_) {
      rawJson = prefs.getString('cache_defi_ou_lautre');
    }

    if (rawJson != null) {
      final decoded = jsonDecode(rawJson);
      if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);
        final rawPairs = (map['paires'] as List? ?? []).whereType();
        _allPairs = rawPairs
            .map((e) => DefiPair.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }

    if (_allPairs.isEmpty) _allPairs = List.from(_fallbackPairs);

    await _pickNewPair();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickNewPair() async {
    if (_allPairs.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    const seenKey = 'seen_defi_ou_lautre';
    final seen = prefs.getStringList(seenKey) ?? [];

    var available = _allPairs.where((p) => !seen.contains(p.id)).toList();
    if (available.isEmpty) {
      await prefs.remove(seenKey);
      seen.clear();
      available = List.from(_allPairs);
    }

    final picked = available[Random().nextInt(available.length)];
    seen.add(picked.id);
    await prefs.setStringList(seenKey, seen);

    if (mounted) {
      setState(() {
        _currentPair = picked;
        _isMysteryRevealed = false;
        _hasChosenChoice = false;
      });
    }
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
          gameTitle: '🎭 Ce Défi ou L\'Autre ?',
          gameKey: 'defi_ou_lautre',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => DefiOuLautreGameBoard(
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
    });
    _triggerTurnWatermark(_currentPlayer);
    _showTurnChangeBadge('🎭 Au tour de $_currentPlayer');
    _pickNewPair();
  }

  void _acceptDefiA() {
    if (_isUiLocked) return;
    setState(() {
      _hasChosenChoice = true;
      _isMysteryRevealed = false;
    });
  }

  void _chooseMysteryDefiB() {
    if (_isUiLocked) return;
    setState(() {
      _hasChosenChoice = true;
      _isMysteryRevealed = true;
    });
  }

  void _onChallengeFail() {
    if (_isUiLocked) return;
    final player = _currentPlayer;
    final int penalty = _isMysteryRevealed ? _currentPair.sipsB : _currentPair.sipsA;
    _sipsTracker[player] = (_sipsTracker[player] ?? 0) + penalty;
    _syncMixSips();

    _toastTimer?.cancel();
    setState(() {
      _toastMessage = "💥 $player prend $penalty gorgée(s) ! 🍺";
      _toastColor = const Color(0xFFFF2A75);
    });

    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
      _nextPlayer();
    });
  }

  void _onChallengeSuccess() {
    if (_isUiLocked) return;
    final winner = _currentPlayer;
    final int sipsToGive = _isMysteryRevealed ? _currentPair.sipsB : _currentPair.sipsA;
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
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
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
                                const Text('🎉', style: TextStyle(fontSize: 44)),
                                const SizedBox(height: 6),
                                const Text(
                                  'DÉFI RÉUSSI !',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$winner distribue $sipsToGive gorgée(s)',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 14),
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
                                const SizedBox(height: 16),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: MediaQuery.of(context).size.height * 0.48,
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
                                const SizedBox(height: 16),
                                Opacity(
                                  opacity: remainingSips == 0 ? 1.0 : 0.45,
                                  child: _DefiButton3D(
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
    );
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('📜 Règles : Ce Défi ou L\'Autre ?', style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("1. À chaque tour, un premier défi est proposé visiblement.", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("2. Accepte CE DÉFI 🔥 ou prends un risque et tente L'AUTRE DÉFI 🎭 (mystère, souvent plus corsé).", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("3. Réussi ➔ Tu distribues les gorgées en jeu ! 🎉", style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text("4. Échoué / Refusé ➔ Tu bois les gorgées indiquées ! 💥", style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold)),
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
              final name = newPlayerCtrl.text.trim();
              if (name.isEmpty) return;
              if (_players.any((p) => p.toLowerCase() == name.toLowerCase())) return;

              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _DefiSavedPlayers.save(_players);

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
      _rotateY = dx * 0.16;
      _rotateX = -dy * 0.16;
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
    if (_isLoading) {
      return Scaffold(
        backgroundColor: s.background,
        body: Center(child: CircularProgressIndicator(color: s.primary)),
      );
    }

    final currentPlayerName = _currentPlayer;
    final Color mainColor = _isMysteryRevealed ? const Color(0xFFA855F7) : const Color(0xFFFF5722);
    final String roundText = widget.maxRounds == null
        ? 'TOUR ${_roundsPlayed + 1} • ∞'
        : 'TOUR ${_roundsPlayed + 1} / ${widget.maxRounds}';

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
                              const Text(
                                '🎭 Défi ou L\'Autre',
                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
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
                      padding: const EdgeInsets.only(top: 8, bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PlayerAvatar(
                            name: currentPlayerName,
                            size: 46,
                            borderColor: mainColor,
                          ),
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
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 420),
                                  transitionBuilder: (child, animation) {
                                    final rotate = Tween(begin: pi / 2, end: 0.0).animate(
                                      CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                                    );
                                    return AnimatedBuilder(
                                      animation: rotate,
                                      child: child,
                                      builder: (context, child) {
                                        return Transform(
                                          alignment: Alignment.center,
                                          transform: Matrix4.identity()
                                            ..setEntry(3, 2, 0.0014)
                                            ..rotateY(rotate.value),
                                          child: child,
                                        );
                                      },
                                    );
                                  },
                                  child: _buildCard3DFace(
                                    key: ValueKey('$_roundsPlayed-$_isMysteryRevealed'),
                                    mainColor: mainColor,
                                    season: s,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (!_hasChosenChoice) ...[
                      Row(
                        children: [
                          Expanded(
                            child: _DefiButton3D(
                              label: 'ACCEPTER 🔥',
                              color: const Color(0xFFFF5722),
                              textColor: Colors.white,
                              onTap: _acceptDefiA,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _DefiButton3D(
                              label: 'L\'AUTRE 🎭',
                              color: const Color(0xFFA855F7),
                              textColor: Colors.white,
                              onTap: _chooseMysteryDefiB,
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: _DefiButton3D(
                              label: 'REFUSÉ 💥',
                              color: const Color(0xFFFF2A75),
                              textColor: Colors.white,
                              onTap: _onChallengeFail,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _DefiButton3D(
                              label: 'RÉUSSI 🎉',
                              color: const Color(0xFF10B981),
                              textColor: Colors.black,
                              onTap: _onChallengeSuccess,
                            ),
                          ),
                        ],
                      ),
                    ],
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
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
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

  Widget _buildCard3DFace({
    required Key key,
    required Color mainColor,
    required SeasonConfig season,
  }) {
    const double depth = 8.0;
    final String text = _isMysteryRevealed ? _currentPair.defiB : _currentPair.defiA;
    final int sips = _isMysteryRevealed ? _currentPair.sipsB : _currentPair.sipsA;

    return Stack(
      key: key,
      children: [
        Positioned(
          top: depth,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: mainColor.withValues(alpha: 0.45),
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
                  mainColor.withValues(alpha: 0.35),
                  season.surface,
                  const Color(0xFF090717),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: mainColor.withValues(alpha: 0.85), width: 2.2),
              boxShadow: [
                BoxShadow(color: mainColor.withValues(alpha: 0.35), blurRadius: 24, spreadRadius: 1),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.network(
                      _DefiImageHelper.pickImageUrl(text, isMystery: _isMysteryRevealed),
                      height: 130,
                      width: 130,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Text(
                        _isMysteryRevealed ? '🎭' : '🔥',
                        style: const TextStyle(fontSize: 90),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      decoration: BoxDecoration(
                        color: mainColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _isMysteryRevealed ? "DÉFI MYSTÈRE" : "CE DÉFI",
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        height: 1.35,
                        fontWeight: FontWeight.w900,
                        shadows: [Shadow(color: Colors.black87, blurRadius: 12)],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFFB800), width: 1.2),
                      ),
                      child: Text(
                        "🍺 Enjeu : $sips gorgée(s)",
                        style: const TextStyle(
                          color: Color(0xFFFFB800),
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DefiButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _DefiButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_DefiButton3D> createState() => _DefiButton3DState();
}

class _DefiButton3DState extends State<_DefiButton3D> {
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