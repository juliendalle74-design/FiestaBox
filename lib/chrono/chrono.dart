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

// ==========================================
// 0. UTILITAIRES PARTAGÉS (JOUEURS & THÈME)
// ==========================================
class _ChronoSavedPlayers {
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

// ==========================================
// 0b. ILLUSTRATIONS CARTOON 3D (FLUENT EMOJI)
// ==========================================
class _ChronoImageHelper {
  static const Map<String, String> _keywordToFluent3D = {
    'bière': 'beer_mug_3d.png',
    'cocktail': 'tropical_drink_3d.png',
    'alcool': 'clinking_beer_mugs_3d.png',
    'boisson': 'cup_with_straw_3d.png',
    'soirée': 'partying_face_3d.png',
    'fête': 'party_popper_3d.png',
    'pizza': 'pizza_3d.png',
    'burger': 'hamburger_3d.png',
    'kebab': 'stuffed_flatbread_3d.png',
    'fruit': 'strawberry_3d.png',
    'fruits': 'strawberry_3d.png',
    'légume': 'broccoli_3d.png',
    'légumes': 'broccoli_3d.png',
    'fromage': 'cheese_wedge_3d.png',
    'glace': 'ice_cream_3d.png',
    'gâteau': 'birthday_cake_3d.png',
    'chocolat': 'chocolate_bar_3d.png',
    'café': 'hot_beverage_3d.png',
    'pain': 'baguette_bread_3d.png',
    'téléphone': 'mobile_phone_3d.png',
    'appli': 'mobile_phone_3d.png',
    'application': 'mobile_phone_3d.png',
    'message': 'speech_balloon_3d.png',
    'photo': 'camera_with_flash_3d.png',
    'jeu': 'video_game_3d.png',
    'jeux': 'video_game_3d.png',
    'console': 'video_game_3d.png',
    'film': 'clapper_board_3d.png',
    'films': 'clapper_board_3d.png',
    'série': 'television_3d.png',
    'séries': 'television_3d.png',
    'musique': 'headphone_3d.png',
    'chanson': 'microphone_3d.png',
    'rappeur': 'microphone_3d.png',
    'pays': 'globe_showing_europe-africa_3d.png',
    'capitale': 'globe_showing_europe-africa_3d.png',
    'ville': 'cityscape_3d.png',
    'villes': 'cityscape_3d.png',
    'animal': 'lion_3d.png',
    'animaux': 'lion_3d.png',
    'chien': 'dog_face_3d.png',
    'chiens': 'dog_face_3d.png',
    'chat': 'cat_face_3d.png',
    'chats': 'cat_face_3d.png',
    'sport': 'soccer_ball_3d.png',
    'sports': 'soccer_ball_3d.png',
    'football': 'soccer_ball_3d.png',
    'voiture': 'automobile_3d.png',
    'voitures': 'automobile_3d.png',
    'avion': 'airplane_3d.png',
    'ski': 'skis_3d.png',
    'soleil': 'sun_3d.png',
    'plage': 'beach_with_umbrella_3d.png',
    'amour': 'red_heart_3d.png',
    'relation': 'broken_heart_3d.png',
    'ex': 'broken_heart_3d.png',
    'argent': 'money_bag_3d.png',
    'peur': 'face_screaming_in_fear_3d.png',
  };

  static String pickImageUrl(String text) {
    final lower = text.toLowerCase();
    for (final entry in _keywordToFluent3D.entries) {
      final pattern = RegExp('(^|[^a-zà-ÿ])${RegExp.escape(entry.key)}([^a-zà-ÿ]|\$)');
      if (pattern.hasMatch(lower)) {
        return 'https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/${_formatFolder(entry.value)}/3D/${entry.value}';
      }
    }
    return 'https://raw.githubusercontent.com/microsoft/fluentui-emoji/main/assets/Stopwatch/3D/stopwatch_3d.png';
  }

  static String _formatFolder(String filename) {
    final name = filename
        .replaceAll('_3d_default.png', '')
        .replaceAll('_3d.png', '')
        .replaceAll('_', ' ');
    return Uri.encodeComponent(name[0].toUpperCase() + name.substring(1));
  }
}

// ==========================================
// 1. MODÈLE DE THÈME & SECOURS LOCAL
// ==========================================
class ChronoTheme {
  final String id;
  final String text;

  ChronoTheme({required this.id, required this.text});

  factory ChronoTheme.fromJson(Map<String, dynamic> json) {
    return ChronoTheme(
      id: json['id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
    );
  }
}

final List<ChronoTheme> _fallbackThemes = [
  ChronoTheme(id: 'fb_c1', text: 'Cite 3 marques de bière !'),
  ChronoTheme(id: 'fb_c2', text: 'Cite 3 excuses bidons pour arriver en retard !'),
  ChronoTheme(id: 'fb_c3', text: 'Cite 3 séries disponibles sur Netflix !'),
  ChronoTheme(id: 'fb_c4', text: 'Cite 3 ingrédients pour faire une pizza !'),
];

// ==========================================
// 2. ÉCRAN DE CONFIGURATION (CENTRALISÉ)
// ==========================================
class ChronoScreen extends StatelessWidget {
  const ChronoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectPlayersScreen(
      title: '⏱️ Le Chrono 5s',
      startButtonLabel: 'LANCER LE CHRONO ⚡',
      limitLabel: 'LIMITE DE TOURS',
      limitOptions: const [50, 100, 150, null],
      initialLimit: 50,
      onStart: (players, limit) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChronoGameBoard(
              initialPlayers: players,
              maxRounds: limit,
            ),
          ),
        );
      },
    );
  }
}

// ==========================================
// 3. ÉCRAN PRINCIPAL DU JEU (DESIGN 3D)
// ==========================================
class ChronoGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxRounds; // null = Illimité

  const ChronoGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
    this.maxRounds,
  });

  @override
  State<ChronoGameBoard> createState() => _ChronoGameBoardState();
}

class _ChronoGameBoardState extends State<ChronoGameBoard> {
  static const String _jsonUrl =
      'https://raw.githubusercontent.com/juliendalle74-design/FiestaBox/refs/heads/main/data/chrono.json';
  static const int _readingDelaySeconds = 3;
  static const int _chronoSeconds = 5;

  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  List<ChronoTheme> _themes = [];
  bool _isLoading = true;
  bool _navigatedToEnd = false;

  int _currentPlayerIndex = 0;
  int _roundsPlayed = 0;
  String _currentQuestion = '';
  int _secondsLeft = _chronoSeconds;
  int _readingLeft = 0;
  Timer? _timer;
  Timer? _readingTimer;
  bool _isReadingDelay = false;
  bool _isTimerRunning = false;
  bool _timeOver = false;
  bool _hasRevealed = false;

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _toastMessage;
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
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentPlayer);
      }
    });
  }

  @override
  void dispose() {
    _cancelRoundTimers();
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    super.dispose();
  }

  void _cancelRoundTimers() {
    _timer?.cancel();
    _timer = null;
    _readingTimer?.cancel();
    _readingTimer = null;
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

  Future<void> _loadData() async {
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
        await prefs.setString('cache_chrono', rawJson);
      }
    } catch (_) {
      rawJson = prefs.getString('cache_chrono');
    }

    if (rawJson != null) {
      final decoded = jsonDecode(rawJson);
      if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);
        final rawThemes = (map['themes'] as List? ?? []).whereType();
        _themes = rawThemes
            .map((e) => ChronoTheme.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }

    if (_themes.isEmpty) _themes = List.from(_fallbackThemes);
    await _pickNewQuestion();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickNewQuestion() async {
    _cancelRoundTimers();
    final prefs = await SharedPreferences.getInstance();
    const seenKey = 'seen_chrono_themes';
    final seen = prefs.getStringList(seenKey) ?? [];

    var available = _themes.where((t) => !seen.contains(t.id)).toList();
    if (available.isEmpty) {
      await prefs.remove(seenKey);
      seen.clear();
      available = List.from(_themes);
    }

    final picked = available[Random().nextInt(available.length)];
    seen.add(picked.id);
    await prefs.setStringList(seenKey, seen);

    if (!mounted) return;
    setState(() {
      _currentQuestion = picked.text;
      _secondsLeft = _chronoSeconds;
      _readingLeft = 0;
      _isReadingDelay = false;
      _isTimerRunning = false;
      _timeOver = false;
      _hasRevealed = false;
    });
  }

  void _startTimer() {
    if (_isUiLocked || _isTimerRunning || _isReadingDelay) return;

    setState(() {
      _secondsLeft = _chronoSeconds;
      _readingLeft = _readingDelaySeconds;
      _isReadingDelay = true;
      _isTimerRunning = false;
      _timeOver = false;
      _hasRevealed = true;
    });

    _readingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_readingLeft > 1) {
        setState(() => _readingLeft--);
      } else {
        timer.cancel();
        _readingTimer = null;
        _beginChronoCountdown();
      }
    });
  }

  void _beginChronoCountdown() {
    if (!mounted) return;
    setState(() {
      _isReadingDelay = false;
      _readingLeft = 0;
      _isTimerRunning = true;
      _secondsLeft = _chronoSeconds;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        _timer = null;
        setState(() {
          _secondsLeft = 0;
          _isTimerRunning = false;
          _timeOver = true;
        });
        _onTimeOut();
      }
    });
  }

  void _onTimeOut() {
    if (_isUiLocked) return;
    _cancelRoundTimers();
    final player = _currentPlayer;
    _sipsTracker[player] = (_sipsTracker[player] ?? 0) + 3;
    _syncMixSips();

    _toastTimer?.cancel();
    setState(() {
      _isReadingDelay = false;
      _isTimerRunning = false;
      _timeOver = true;
      _toastMessage = "💥 $player prend 3 gorgées ! 🍺";
    });

    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
      _nextPlayer();
    });
  }

  void _onSuccess() {
    if (_isUiLocked) return;
    _cancelRoundTimers();
    setState(() {
      _isReadingDelay = false;
      _isTimerRunning = false;
    });
    final winner = _currentPlayer;
    const int sipsToGive = 3;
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
                                  'RÉUSSI !',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$winner distribue $sipsToGive gorgées',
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
                                  child: _ChronoButton3D(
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

  void _finishGame() {
    if (_navigatedToEnd || !mounted) return;
    _navigatedToEnd = true;
    _cancelRoundTimers();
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
          gameTitle: '⏱️ Le Chrono 5s',
          gameKey: 'chrono',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ChronoGameBoard(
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
    _pickNewQuestion();
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('📜 Règles : Le Chrono 5s', style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("1. Appuie sur 'LANCER LE CHRONO' pour révéler la question.", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("2. 3 secondes de lecture s'affichent, puis tu as 5 SECONDES pour donner 3 réponses valides !", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("3. Réussi à temps ➔ Tu distribues 3 gorgées !", style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text("4. Temps écoulé / échoué ➔ Tu bois 3 gorgées !", style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold)),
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
              await _ChronoSavedPlayers.save(_players);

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
    final Color timerColor = _timeOver
        ? const Color(0xFFFF2A75)
        : (_isReadingDelay
            ? const Color(0xFFFFB800)
            : (_isTimerRunning ? const Color(0xFF00F0FF) : s.primary));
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
                                '⏱️ Le Chrono 5s',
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

                    // PRÉNOM EN HAUT UNIQUEMENT APRÈS LANCEMENT
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      child: _hasRevealed
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 12),
                              child: Text(
                                currentPlayerName.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                  shadows: [
                                    Shadow(color: timerColor.withValues(alpha: 0.9), blurRadius: 18),
                                    const Shadow(color: Colors.black, blurRadius: 8),
                                  ],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : const SizedBox(height: 14),
                    ),

                    // GRANDE CARTE 3D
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
                                child: _buildCard3DFace(
                                  timerColor: timerColor,
                                  season: s,
                                  playerName: currentPlayerName,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),

                    if (!_isTimerRunning && !_isReadingDelay && !_hasRevealed)
                      _ChronoButton3D(
                        label: 'LANCER LE CHRONO ⏱️',
                        color: const Color(0xFF00F0FF),
                        textColor: Colors.black,
                        onTap: _startTimer,
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: _ChronoButton3D(
                              label: 'ÉCHOUÉ 💥',
                              color: const Color(0xFFFF2A75),
                              textColor: Colors.white,
                              onTap: _onTimeOut,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _ChronoButton3D(
                              label: 'RÉUSSI 🎉',
                              color: const Color(0xFF10B981),
                              textColor: Colors.black,
                              onTap: _onSuccess,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),

          // BANNIÈRE TEMPORAIRE ÉCHEC (2 SECONDES)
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
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ),
            ),

          // FILIGRANE "AU TOUR DE X"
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
    required Color timerColor,
    required SeasonConfig season,
    required String playerName,
  }) {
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
              color: timerColor.withValues(alpha: 0.45),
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
                  timerColor.withValues(alpha: _hasRevealed ? 0.38 : 0.22),
                  season.surface,
                  const Color(0xFF090717),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: timerColor.withValues(alpha: 0.85), width: 2.2),
              boxShadow: [
                BoxShadow(color: timerColor.withValues(alpha: 0.35), blurRadius: 24, spreadRadius: 1),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: !_hasRevealed
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PlayerAvatar(
                            name: playerName,
                            size: 112,
                            borderColor: timerColor,
                          ),
                          const SizedBox(height: 22),
                          Text(
                            "PRÉPARE-TOI",
                            style: TextStyle(
                              color: timerColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            playerName.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              shadows: [
                                Shadow(color: timerColor.withValues(alpha: 0.9), blurRadius: 20),
                                const Shadow(color: Colors.black, blurRadius: 8),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "3s de lecture puis 5s top chrono !",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 112,
                            height: 112,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: timerColor.withValues(alpha: 0.14),
                              border: Border.all(color: timerColor, width: 4),
                              boxShadow: [
                                BoxShadow(color: timerColor.withValues(alpha: 0.45), blurRadius: 22),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _isReadingDelay ? '${_readingLeft}s' : '$_secondsLeft',
                                style: TextStyle(
                                  color: timerColor,
                                  fontSize: _isReadingDelay ? 42 : 56,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Image.network(
                            _ChronoImageHelper.pickImageUrl(_currentQuestion),
                            height: 90,
                            width: 90,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Text('⏱️', style: TextStyle(fontSize: 64)),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: timerColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _isReadingDelay ? 'LECTURE ($_readingLeft s)...' : '3 RÉPONSES EN 5S',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.black,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _currentQuestion,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              height: 1.35,
                              fontWeight: FontWeight.w900,
                              shadows: [Shadow(color: Colors.black87, blurRadius: 12)],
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

// ==========================================
// BOUTON 3D STYLE FIESTABOX
// ==========================================
class _ChronoButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _ChronoButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_ChronoButton3D> createState() => _ChronoButton3DState();
}

class _ChronoButton3DState extends State<_ChronoButton3D> {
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