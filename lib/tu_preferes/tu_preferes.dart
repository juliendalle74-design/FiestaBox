import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../season_theme.dart';
import '../game_end_screen.dart';

// ==========================================
// 0. UTILITAIRES PARTAGÉS (JOUEURS & THÈME)
// ==========================================
class _TuPreferesSavedPlayers {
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
// 1. MODÈLE DE DILEMME & CHARGEMENT GITHUB + CACHE
// ==========================================
class Dilemma {
  final String id;
  final String optionA;
  final String optionB;
  final int sips;
  final List<String> tags;

  Dilemma({
    required this.id,
    required this.optionA,
    required this.optionB,
    required this.sips,
    this.tags = const [],
  });

  factory Dilemma.fromJson(Map<String, dynamic> json, int index) {
    final String rawA = (json['a'] ?? json['optionA'] ?? '').toString().trim();
    final String rawB = (json['b'] ?? json['optionB'] ?? '').toString().trim();
    final String formattedA = rawA.isNotEmpty
        ? rawA[0].toUpperCase() + rawA.substring(1)
        : rawA;
    final String formattedB = rawB.isNotEmpty
        ? rawB[0].toUpperCase() + rawB.substring(1)
        : rawB;

    final int sips = (json['sips'] is int)
        ? json['sips'] as int
        : (2 + (index % 3)); // 2, 3 ou 4 gorgées si absent du JSON

    final List<String> tags = (json['tags'] is List)
        ? (json['tags'] as List).map((e) => e.toString()).toList()
        : const [];

    return Dilemma(
      id: (json['id'] ?? 'tp_$index').toString(),
      optionA: formattedA,
      optionB: formattedB,
      sips: sips,
      tags: tags,
    );
  }
}

class _TuPreferesRepository {
  static const String _url =
      'https://raw.githubusercontent.com/juliendalle74-design/FiestaBox/refs/heads/main/data/tu_preferes.json';
  static const String _cacheKey = 'tu_preferes_json_cache';

  static final List<Dilemma> _fallback = [
    Dilemma(
      id: 'fb_1',
      optionA: 'Ne plus jamais manger de pizza',
      optionB: 'Ne plus jamais manger de burgers',
      sips: 2,
    ),
    Dilemma(
      id: 'fb_2',
      optionA: 'Ne plus jamais écouter de musique',
      optionB: 'Ne plus jamais regarder de films/séries',
      sips: 3,
    ),
    Dilemma(
      id: 'fb_3',
      optionA: 'Vivre sans Internet',
      optionB: 'Ne plus jamais utiliser de téléphone',
      sips: 4,
    ),
  ];

  static List<Dilemma> _parse(String jsonBody) {
    final decoded = jsonDecode(jsonBody);
    final List<dynamic> rawList;
    if (decoded is Map<String, dynamic> && decoded['dilemmes'] is List) {
      rawList = decoded['dilemmes'] as List<dynamic>;
    } else if (decoded is List) {
      rawList = decoded;
    } else {
      return [];
    }

    final List<Dilemma> result = [];
    for (int i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      if (item is Map<String, dynamic>) {
        final d = Dilemma.fromJson(item, i);
        if (d.optionA.isNotEmpty && d.optionB.isNotEmpty) {
          result.add(d);
        }
      }
    }
    return result;
  }

  static Future<List<Dilemma>> load() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Essaie de charger la dernière version depuis GitHub
    try {
      final response = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 6));
      debugPrint('TuPreferes HTTP status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final body = utf8.decode(response.bodyBytes);
        final parsed = _parse(body);
        debugPrint('TuPreferes loaded from GitHub: ${parsed.length}');
        if (parsed.isNotEmpty) {
          await prefs.setString(_cacheKey, body);
          return parsed;
        }
      }
    } catch (e) {
      debugPrint('TuPreferes HTTP error: $e');
    }

    // 2. Essaie le cache local
    final cached = prefs.getString(_cacheKey);
    if (cached != null && cached.isNotEmpty) {
      try {
        final parsed = _parse(cached);
        debugPrint('TuPreferes loaded from cache: ${parsed.length}');
        if (parsed.isNotEmpty) return parsed;
      } catch (_) {}
    }

    // 3. Secours hors ligne
    debugPrint('TuPreferes using FALLBACK (3 items)');
    return _fallback;
  }
}

// ==========================================
// 2. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class TuPreferesScreen extends StatefulWidget {
  const TuPreferesScreen({super.key});

  @override
  State<TuPreferesScreen> createState() => _TuPreferesScreenState();
}

class _TuPreferesScreenState extends State<TuPreferesScreen> {
  final List<String> _players = [];
  final TextEditingController _controller = TextEditingController();
  SeasonConfig _season = SeasonManager.getCurrentSeason();
  bool _isLoadingPlayers = true;
  bool _isLoadingDilemmas = true;
  List<Dilemma> _dilemmas = [];
  int? _maxRounds = 50; // null = Illimité

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final season = await _loadCurrentSeason();
    final saved = await _TuPreferesSavedPlayers.load();
    final loadedDilemmas = await _TuPreferesRepository.load();
    if (!mounted) return;
    setState(() {
      _season = season;
      _players.addAll(saved);
      _dilemmas = loadedDilemmas;
      _isLoadingPlayers = false;
      _isLoadingDilemmas = false;
    });
  }

  Future<void> _addPlayer() async {
    final name = _controller.text.trim();
    if (name.isNotEmpty && !_players.contains(name)) {
      setState(() {
        _players.add(name);
        _controller.clear();
      });
      await _TuPreferesSavedPlayers.save(_players);
    }
  }

  Future<void> _removePlayer(int index) async {
    setState(() => _players.removeAt(index));
    await _TuPreferesSavedPlayers.save(_players);
  }

  Future<void> _clearAllPlayers() async {
    setState(() => _players.clear());
    await _TuPreferesSavedPlayers.save(_players);
  }

  Future<void> _startGame() async {
    if (_players.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Il faut au moins 2 joueurs pour jouer à Tu Préfères !'),
          backgroundColor: _season.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    if (_dilemmas.isEmpty) return;

    await _TuPreferesSavedPlayers.save(_players);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TuPreferesGameBoard(
          initialPlayers: _players,
          dilemmas: _dilemmas,
          season: _season,
          maxRounds: _maxRounds,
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '🤷‍♂️ Tu Préfères',
                              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                            ),
                            if (!_isLoadingDilemmas)
                              Text(
                                '${_dilemmas.length} dilemmes chargés',
                                style: TextStyle(
                                  color: s.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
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
                  const SizedBox(height: 12),
                  Text(
                    'LIMITE DE DILEMMES',
                    style: TextStyle(
                      color: s.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final option in [50, 100, 150, null])
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _maxRounds = option),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: _maxRounds == option
                                    ? s.primary
                                    : s.surface.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _maxRounds == option
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.14),
                                  width: _maxRounds == option ? 1.8 : 1,
                                ),
                              ),
                              child: Text(
                                option == null ? '∞' : '$option',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _maxRounds == option ? Colors.black : Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: option == null ? 18 : 15,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _TuPreferesButton3D(
                    label: _isLoadingDilemmas ? 'CHARGEMENT...' : 'LANCER LES DILEMMES 🚀',
                    color: _isLoadingDilemmas ? Colors.grey.shade700 : s.primary,
                    textColor: Colors.black,
                    onTap: _isLoadingDilemmas ? () {} : _startGame,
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
// 3. ÉCRAN PRINCIPAL DU JEU (DESIGN 3D)
// ==========================================
class TuPreferesGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final List<Dilemma> dilemmas;
  final SeasonConfig? season;
  final int? maxRounds; // null = Illimité

  const TuPreferesGameBoard({
    super.key,
    required this.initialPlayers,
    required this.dilemmas,
    this.season,
    this.maxRounds,
  });

  @override
  State<TuPreferesGameBoard> createState() => _TuPreferesGameBoardState();
}

class _TuPreferesGameBoardState extends State<TuPreferesGameBoard> {
  late SeasonConfig _season;
  late List<String> _players;
  late List<Dilemma> _pool;
  int _poolIndex = 0;
  final Map<String, int> _sipsTracker = {};

  int _currentPlayerIndex = 0;
  int _roundsPlayed = 0;
  late Dilemma _currentDilemma;
  String? _selectedOption; // 'A' ou 'B'

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    _pool = List.from(widget.dilemmas)..shuffle(Random());
    _poolIndex = 0;
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
    _nextDilemma();
  }

  void _finishGame() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameEndScreen(
          gameTitle: '🤷‍♂️ Tu Préfères ?',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => TuPreferesGameBoard(
                  initialPlayers: _players,
                  dilemmas: widget.dilemmas,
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

  void _nextDilemma() {
    if (_poolIndex >= _pool.length) {
      _pool.shuffle(Random());
      _poolIndex = 0;
    }
    setState(() {
      _currentDilemma = _pool[_poolIndex++];
      _selectedOption = null;
    });
  }

  void _nextPlayer() {
    _roundsPlayed++;
    if (widget.maxRounds != null && _roundsPlayed >= widget.maxRounds!) {
      _finishGame();
      return;
    }
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _nextDilemma();
    });
  }

  void _showDistributionDialog() {
    final int sips = _currentDilemma.sips;
    final Map<String, int> sipsAssigned = {for (var p in _players) p: 0};
    const Color accent = Color(0xFFFFB800);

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
                              boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.3), blurRadius: 30)],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🍺', style: TextStyle(fontSize: 40)),
                                const SizedBox(height: 6),
                                const Text(
                                  'LA MINORITÉ BOIT !',
                                  style: TextStyle(color: accent, fontSize: 22, fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Ajoute $sips gorgée(s) aux perdants',
                                  style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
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
                                      final count = sipsAssigned[player]!;
                                      final initial = player.isNotEmpty ? player[0].toUpperCase() : '?';

                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.05),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                            color: count > 0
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
                                                  fontWeight: count > 0 ? FontWeight.w900 : FontWeight.w600,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: count > 0
                                                  ? () {
                                                      setDialogState(() {
                                                        sipsAssigned[player] = max(0, count - sips);
                                                      });
                                                    }
                                                  : null,
                                              child: Container(
                                                width: 34,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: count > 0
                                                      ? Colors.white.withValues(alpha: 0.14)
                                                      : Colors.white.withValues(alpha: 0.04),
                                                  borderRadius: BorderRadius.circular(10),
                                                  border: Border.all(
                                                    color: count > 0 ? Colors.white38 : Colors.white12,
                                                  ),
                                                ),
                                                child: Icon(
                                                  Icons.remove_rounded,
                                                  color: count > 0 ? Colors.white : Colors.white24,
                                                  size: 22,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 32,
                                              child: Text(
                                                '$count',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color: count > 0 ? accent : Colors.white54,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 19,
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                setDialogState(() {
                                                  sipsAssigned[player] = count + sips;
                                                });
                                              },
                                              child: Container(
                                                width: 34,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: accent,
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: const Icon(
                                                  Icons.add_rounded,
                                                  color: Colors.black,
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
                                _TuPreferesButton3D(
                                  label: 'VALIDER & SUIVANT 🚀',
                                  color: accent,
                                  textColor: Colors.black,
                                  onTap: () {
                                    setState(() {
                                      sipsAssigned.forEach((player, count) {
                                        _sipsTracker[player] = (_sipsTracker[player] ?? 0) + count;
                                      });
                                    });
                                    Navigator.pop(context);
                                    _nextPlayer();
                                  },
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
        title: Text('📜 Règles : Tu Préfères ?', style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("1. À chaque tour, le joueur actif lit le dilemme.", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("2. Tout le monde vote en même temps (Option A ou Option B).", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("3. La MINORITÉ boit le nombre de gorgées indiquées !", style: TextStyle(color: Color(0xFFFF2A75), height: 1.4, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text("4. Égalité parfaite : tout le monde boit 1 gorgée !", style: TextStyle(color: Color(0xFFFFB800), height: 1.4, fontWeight: FontWeight.bold)),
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
              if (name.isNotEmpty && !_players.contains(name)) {
                setState(() {
                  _players.add(name);
                  _sipsTracker[name] = 0;
                });
                await _TuPreferesSavedPlayers.save(_players);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Ajouter', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final String currentPlayerName = _players[_currentPlayerIndex];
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
                    s.backgroundBottom.withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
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
                              '🤷‍♂️ Tu Préfères ?',
                              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '$roundText  •  🍺 ${_currentDilemma.sips} G.',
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
                      IconButton(icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF10B981)), onPressed: _showAddPlayerDialog),
                      IconButton(icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)), onPressed: _showLeaderboardDialog),
                      IconButton(
                        icon: const Icon(Icons.stop_circle_outlined, color: Color(0xFFFF2A75)),
                        tooltip: 'Arrêter la partie',
                        onPressed: _finishGame,
                      ),
                    ],
                  ),

                  // PRÉNOM EN GROS EN HAUT
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 12),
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
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // OPTION A (3D CYAN)
                  Expanded(
                    child: _OptionCard3D(
                      text: _currentDilemma.optionA,
                      accentColor: const Color(0xFF00F0FF),
                      surfaceColor: s.surface,
                      isSelected: _selectedOption == 'A',
                      onTap: () => setState(() => _selectedOption = 'A'),
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.0),
                    child: Text(
                      "⚡ OU ⚡",
                      style: TextStyle(
                        color: Color(0xFFFFB800),
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.5,
                        shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                      ),
                    ),
                  ),

                  // OPTION B (3D ROSE)
                  Expanded(
                    child: _OptionCard3D(
                      text: _currentDilemma.optionB,
                      accentColor: const Color(0xFFFF2A75),
                      surfaceColor: s.surface,
                      isSelected: _selectedOption == 'B',
                      onTap: () => setState(() => _selectedOption = 'B'),
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (_selectedOption != null)
                    _TuPreferesButton3D(
                      label: 'DISTRIBUER LES GORGÉES (${_currentDilemma.sips} 🍺)',
                      color: s.primary,
                      textColor: Colors.black,
                      onTap: _showDistributionDialog,
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        "Touche une carte pour lancer le vote du groupe",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                        ),
                      ),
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
// CARTE D'OPTION 3D
// ==========================================
class _OptionCard3D extends StatelessWidget {
  final String text;
  final Color accentColor;
  final Color surfaceColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionCard3D({
    required this.text,
    required this.accentColor,
    required this.surfaceColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const double depth = 7.0;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Positioned(
            top: depth,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: isSelected ? 0.6 : 0.3),
                borderRadius: BorderRadius.circular(26),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 140),
            top: isSelected ? 2 : 0,
            left: 0,
            right: 0,
            bottom: isSelected ? depth - 2 : depth,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 1.2,
                  colors: [
                    accentColor.withValues(alpha: isSelected ? 0.38 : 0.14),
                    surfaceColor,
                    const Color(0xFF090717),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: accentColor.withValues(alpha: isSelected ? 1.0 : 0.6),
                  width: isSelected ? 3.0 : 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: isSelected ? 0.45 : 0.15),
                    blurRadius: isSelected ? 24 : 12,
                  ),
                ],
              ),
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      height: 1.32,
                      shadows: [Shadow(color: Colors.black87, blurRadius: 10)],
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

// ==========================================
// BOUTON 3D STYLE FIESTABOX
// ==========================================
class _TuPreferesButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _TuPreferesButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_TuPreferesButton3D> createState() => _TuPreferesButton3DState();
}

class _TuPreferesButton3DState extends State<_TuPreferesButton3D> {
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