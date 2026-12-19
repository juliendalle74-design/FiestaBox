import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_feedback.dart';
import '../game_end_screen.dart';
import '../season_theme.dart';

// ==========================================
// 0. UTILITAIRES PARTAGÉS (MÊME SYSTÈME QUE DÉFI OU L'AUTRE)
// ==========================================
class _NoblpSavedPlayers {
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
// 1. MODÈLE DE CARTE PAROLES
// ==========================================
class _LyricCard {
  final String artist;
  final String title;
  final String start;
  final String missing;
  final int sips;

  const _LyricCard({
    required this.artist,
    required this.title,
    required this.start,
    required this.missing,
    this.sips = 2,
  });

  factory _LyricCard.fromJson(Map<String, dynamic> json) {
    return _LyricCard(
      artist: (json['artist'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      start: (json['start'] as String?) ?? '',
      missing: (json['missing'] as String?) ?? '',
      sips: (json['sips'] as int?) ?? 2,
    );
  }
}

// ==========================================
// 2. ÉCRAN PRINCIPAL (SETUP + JEU)
// ==========================================
class ParolesScreen extends StatefulWidget {
  const ParolesScreen({super.key});

  @override
  State<ParolesScreen> createState() => _ParolesScreenState();
}

class _ParolesScreenState extends State<ParolesScreen> {
  final Random _random = Random();
  final TextEditingController _playerController = TextEditingController();
  SeasonConfig _season = SeasonManager.getCurrentSeason();

  final List<String> _players = [];
  final Map<String, int> _sipsTracker = {};
  bool _isLoadingPlayers = true;
  int? _maxRounds = 30; // null = Illimité

  List<_LyricCard> _queue = [];
  bool _loadingCatalog = true;
  String? _catalogError;

  bool _gameStarted = false;
  int _currentPlayerIndex = 0;
  int _roundsPlayed = 0;
  int _index = 0;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _playerController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final season = await _loadCurrentSeason();
    final saved = await _NoblpSavedPlayers.load();
    await _loadJsonCatalog();
    if (!mounted) return;
    setState(() {
      _season = season;
      _players
        ..clear()
        ..addAll(saved);
      _isLoadingPlayers = false;
    });
  }

  Future<void> _loadJsonCatalog() async {
    try {
      final raw = await rootBundle.loadString('assets/data/noblp.json');
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .map((e) => _LyricCard.fromJson(e as Map<String, dynamic>))
          .toList()
        ..shuffle(_random);

      if (!mounted) return;
      setState(() {
        _queue = parsed;
        _loadingCatalog = false;
        if (parsed.isEmpty) {
          _catalogError = 'Aucune chanson trouvée dans assets/data/noblp.json';
        }
      });
    } catch (e) {
      debugPrint('NOBLP JSON ERROR: $e');
      if (!mounted) return;
      setState(() {
        _loadingCatalog = false;
        _catalogError = 'Fichier assets/data/noblp.json introuvable ou invalide.';
      });
    }
  }

  Future<void> _addPlayer() async {
    final name = _playerController.text.trim();
    if (name.isNotEmpty && !_players.contains(name)) {
      FiestaFeedback.vibrateLight();
      setState(() {
        _players.add(name);
        _playerController.clear();
      });
      await _NoblpSavedPlayers.save(_players);
    }
  }

  Future<void> _removePlayer(int index) async {
    FiestaFeedback.vibrateLight();
    setState(() => _players.removeAt(index));
    await _NoblpSavedPlayers.save(_players);
  }

  Future<void> _clearAllPlayers() async {
    FiestaFeedback.vibrateLight();
    setState(() => _players.clear());
    await _NoblpSavedPlayers.save(_players);
  }

  Future<void> _startGame() async {
    if (_players.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Il faut au moins 2 joueurs pour jouer !'),
          backgroundColor: _season.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    if (_queue.isEmpty) return;

    await _NoblpSavedPlayers.save(_players);
    FiestaFeedback.vibrateMedium();

    setState(() {
      _sipsTracker.clear();
      for (final p in _players) {
        _sipsTracker[p] = 0;
      }
      _queue.shuffle(_random);
      _index = 0;
      _roundsPlayed = 0;
      _currentPlayerIndex = 0;
      _revealed = false;
      _gameStarted = true;
    });
  }

  void _finishGame() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameEndScreen(
          gameTitle: '🎤 N’oubliez pas les paroles',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const ParolesScreen()),
            );
          },
        ),
      ),
    );
  }

  void _nextTurn({required bool failed}) {
    final currentPlayer = _players[_currentPlayerIndex];
    final card = _queue[_index];

    if (failed) {
      FiestaFeedback.vibrateError();
      _sipsTracker[currentPlayer] = (_sipsTracker[currentPlayer] ?? 0) + card.sips;
    } else {
      FiestaFeedback.vibrateMedium();
    }

    _roundsPlayed++;
    if (_maxRounds != null && _roundsPlayed >= _maxRounds!) {
      _finishGame();
      return;
    }

    setState(() {
      _revealed = false;
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _index++;
      if (_index >= _queue.length) {
        _queue.shuffle(_random);
        _index = 0;
      }
    });
  }

  void _onSuccess() {
    final winner = _players[_currentPlayerIndex];
    final card = _queue[_index];
    final int sipsToGive = card.sips;
    final Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = sipsToGive;
    const Color accent = Color(0xFF10B981);

    FiestaFeedback.vibrateMedium();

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
                return Center(
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
                      constraints: const BoxConstraints(maxWidth: 460),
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
                            'PAROLES TROUVÉES !',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: accent,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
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
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: remainingSips == 0 ? accent : Colors.grey.shade700,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              ),
                              onPressed: () {
                                if (remainingSips != 0) return;
                                setState(() {
                                  distribution.forEach((p, sips) {
                                    _sipsTracker[p] = (_sipsTracker[p] ?? 0) + sips;
                                  });
                                });
                                Navigator.pop(context);
                                _nextTurn(failed: false);
                              },
                              child: const Text(
                                'VALIDER & SUIVANT 🚀',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.6),
                              ),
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

  void _reveal() {
    FiestaFeedback.vibrateMedium();
    setState(() => _revealed = true);
  }

  void _showLeaderboardDialog() {
    final sorted = _sipsTracker.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '🏆 Compteur de Gorgées',
          style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sorted.length,
            itemBuilder: (context, i) {
              final entry = sorted[i];
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: i == 0 ? const Color(0xFFFFB800) : Colors.white10,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${i + 1}. ${entry.key}',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: i == 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    Text(
                      '${entry.value} 🍺',
                      style: TextStyle(
                        color: _season.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
        title: const Text(
          '👤 Ajouter un joueur',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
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
            child: const Text('Annuler', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _season.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final name = ctrl.text.trim();
              if (name.isNotEmpty && !_players.contains(name)) {
                setState(() {
                  _players.add(name);
                  _sipsTracker[name] = 0;
                });
                await _NoblpSavedPlayers.save(_players);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text(
              'Ajouter',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        ],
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
            child: _gameStarted ? _buildGameView(s) : _buildPlayersView(s),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ÉCRAN DE CONFIGURATION (MÊME DESIGN QUE DÉFI OU L'AUTRE)
  // ==========================================
  Widget _buildPlayersView(SeasonConfig s) {
    if (_loadingCatalog || _isLoadingPlayers) {
      return Center(child: CircularProgressIndicator(color: s.primary));
    }

    if (_catalogError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _catalogError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      );
    }

    return Padding(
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
                  '🎤 N’oubliez pas les paroles',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                  overflow: TextOverflow.ellipsis,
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
                    controller: _playerController,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Ajouter un prénom...',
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
            child: _players.isEmpty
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
            'LIMITE DE CHANSONS (${_queue.length} DISPONIBLES)',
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
              for (final option in [20, 40, 60, null])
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
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: s.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: _startGame,
              child: const Text(
                'COMMENCER LA SOIRÉE 🎤',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, letterSpacing: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ÉCRAN DE JEU
  // ==========================================
  Widget _buildGameView(SeasonConfig s) {
    final primary = s.primary;
    final card = _queue[_index];
    final currentPlayer = _players[_currentPlayerIndex];
    final roundText = _maxRounds == null
        ? 'TOUR ${_roundsPlayed + 1} • ∞'
        : 'TOUR ${_roundsPlayed + 1} / $_maxRounds';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _gameStarted = false),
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
                      '🎤 Paroles',
                      style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      roundText,
                      style: TextStyle(
                        color: primary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF10B981)),
                onPressed: _showAddPlayerDialog,
              ),
              IconButton(
                icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)),
                onPressed: _showLeaderboardDialog,
              ),
              IconButton(
                icon: const Icon(Icons.stop_circle_outlined, color: Color(0xFFFF2A75)),
                tooltip: 'Arrêter la partie',
                onPressed: _finishGame,
              ),
            ],
          ),

          // PRÉNOM EN HAUT
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Text(
              currentPlayer.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                shadows: [
                  Shadow(color: primary.withValues(alpha: 0.9), blurRadius: 18),
                  const Shadow(color: Colors.black, blurRadius: 8),
                ],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: s.surface.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primary.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    '${card.artist} — ${card.title}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  '« ${card.start} »',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    height: 1.4,
                    shadows: [Shadow(color: Colors.black87, blurRadius: 12)],
                  ),
                ),
                const SizedBox(height: 28),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _revealed
                      ? Container(
                          key: const ValueKey('revealed'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF10B981), width: 1.5),
                          ),
                          child: Text(
                            card.missing,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF6EE7B7),
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                        )
                      : Container(
                          key: const ValueKey('hidden'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: const Text(
                            '🎤  _ _ _ _ _ _ _ _  🎤',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Enjeu : ${card.sips} gorgées pour $currentPlayer 🍻',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    shadows: [Shadow(color: Colors.black87, blurRadius: 8)],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (!_revealed)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: _reveal,
                child: const Text(
                  'RÉVÉLER LES PAROLES',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF2A75),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: () => _nextTurn(failed: true),
                      child: Text(
                        'RATÉ (+${card.sips} 🍺)',
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: _onSuccess,
                      child: const Text(
                        'RÉUSSI ! 🎉',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}