import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../season_theme.dart';
import '../game_end_screen.dart';

// ==========================================
// 0. CONFIGURATION & UTILITAIRES PARTAGÉS
// ==========================================
// TODO: Remplace TON_USER/TON_REPO par ton vrai dépôt GitHub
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
    } catch (_) {
      // Hors ligne ou erreur réseau : on bascule sur le cache
    }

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
      // On n'ajoute le secours que si le JSON distant et le cache sont vides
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
// 1. MINI-SECOURS LOCAL (SI 1ER LANCEMENT HORS LIGNE)
// ==========================================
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

// ==========================================
// 2. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class QuitteOuDoubleScreen extends StatefulWidget {
  const QuitteOuDoubleScreen({super.key});

  @override
  State<QuitteOuDoubleScreen> createState() => _QuitteOuDoubleScreenState();
}

class _QuitteOuDoubleScreenState extends State<QuitteOuDoubleScreen> {
  final List<String> _players = [];
  final TextEditingController _controller = TextEditingController();
  SeasonConfig _season = SeasonManager.getCurrentSeason();
  bool _isLoadingPlayers = true;
  int? _maxRounds = 50; // null = Illimité

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final season = await _loadCurrentSeason();
    final saved = await _QuitteSavedPlayers.load();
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
      await _QuitteSavedPlayers.save(_players);
    }
  }

  Future<void> _removePlayer(int index) async {
    setState(() => _players.removeAt(index));
    await _QuitteSavedPlayers.save(_players);
  }

  Future<void> _clearAllPlayers() async {
    setState(() => _players.clear());
    await _QuitteSavedPlayers.save(_players);
  }

  Future<void> _startGame() async {
    if (_players.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Il faut au moins 2 joueurs pour jouer à Quitte ou Double !'),
          backgroundColor: _season.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    await _QuitteSavedPlayers.save(_players);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuitteOuDoubleGameBoard(
          initialPlayers: _players,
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
                      const Expanded(
                        child: Text(
                          '💰 Quitte ou Double',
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
                  const SizedBox(height: 12),
                  Text(
                    'LIMITE DE MANCHES',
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
                  _QuitteButton3D(
                    label: 'LANCER LES DÉFIS 🔥',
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
// 3. ÉCRAN PRINCIPAL DU JEU (DESIGN 3D)
// ==========================================
class QuitteOuDoubleGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxRounds; // null = Illimité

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
  bool _isPlayerIntro = true;

  String? _toastMessage;
  Timer? _toastTimer;
  Timer? _introTimer;

  double _rotateX = 0.0;
  double _rotateY = 0.0;

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
    _loadRemoteDefis();
    _startIntroTimer();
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
    _introTimer?.cancel();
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

  void _finishGame() {
    _toastTimer?.cancel();
    _introTimer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameEndScreen(
          gameTitle: '💰 Quitte ou Double',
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
    if (_defiLaunched) return;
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
    setState(() => _defiSuccess = true);
  }

  void _onDefiFail() {
    final String player = _players[_currentPlayerIndex];
    _sipsTracker[player] = (_sipsTracker[player] ?? 0) + _currentSips;

    _toastTimer?.cancel();
    setState(() {
      _toastMessage = "💥 PERDU !\n$player boit $_currentSips gorgée(s) 🍺";
    });

    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _toastMessage = null);
      _nextPlayer();
    });
  }

  void _quitter() {
    final String winner = _players[_currentPlayerIndex];
    final Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = _currentSips;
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

  void _doubler() {
    setState(() {
      _currentSips *= 2;
      _currentLevel++;
      _defiLaunched = false;
      _defiSuccess = false;
      _currentDefi = "";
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
      _currentSips = 2;
      _currentLevel = 1;
      _currentDefi = "";
      _defiLaunched = false;
      _defiSuccess = false;
    });
    _startIntroTimer();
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
              Text("2. Touche la carte pour révéler ton défi.", style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("3. Si tu réussis : Quitte (distribue la cagnotte) ou Double (2 → 4 → 8 → 16...) !", style: TextStyle(color: Color(0xFF10B981), height: 1.4, fontWeight: FontWeight.bold)),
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
                await _QuitteSavedPlayers.save(_players);
                if (context.mounted) Navigator.pop(context);
              }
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
    final String currentPlayerName = _players[_currentPlayerIndex];
    final String roundText = widget.maxRounds == null
        ? 'MANCHE ${_roundsPlayed + 1} • ∞'
        : 'MANCHE ${_roundsPlayed + 1} / ${widget.maxRounds}';

    Color levelColor;
    String levelBadgeText;
    if (_defiSuccess) {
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
      levelBadgeText = "DÉFI EXTRÊME";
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
                              '💰 Quitte ou Double',
                              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '$roundText  •  NIVEAU $_currentLevel',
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

                  if (_isPlayerIntro) ...[
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "C'EST AU TOUR DE",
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
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 10),
                      child: Column(
                        children: [
                          Text(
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
                          const SizedBox(height: 4),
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
                    else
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
                      ),
                  ],
                ],
              ),
            ),
          ),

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
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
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
                                    ? "Bravo !\n\nChoisis en bas : QUITTER pour distribuer tes $_currentSips gorgées, ou DOUBLER pour tenter ${_currentSips * 2} gorgées !"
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

// ==========================================
// BOUTON 3D STYLE FIESTABOX
// ==========================================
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