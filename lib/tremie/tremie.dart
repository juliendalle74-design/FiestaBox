import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../season_theme.dart';
import '../game_end_screen.dart';

// ==========================================
// 0. UTILITAIRES PARTAGÉS (JOUEURS & THÈME)
// ==========================================
class _TremieSavedPlayers {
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
// 1. CONFIGURATION INITIALE DES JOUEURS
// ==========================================
class TremieSetupScreen extends StatefulWidget {
  const TremieSetupScreen({super.key});

  @override
  State<TremieSetupScreen> createState() => _TremieSetupScreenState();
}

class _TremieSetupScreenState extends State<TremieSetupScreen> {
  final List<String> _players = [];
  final TextEditingController _controller = TextEditingController();
  SeasonConfig _season = SeasonManager.getCurrentSeason();
  bool _isLoadingPlayers = true;
  int? _maxRolls = 50; // null = Illimité

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final season = await _loadCurrentSeason();
    final saved = await _TremieSavedPlayers.load();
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
      await _TremieSavedPlayers.save(_players);
    }
  }

  Future<void> _removePlayer(int index) async {
    setState(() => _players.removeAt(index));
    await _TremieSavedPlayers.save(_players);
  }

  Future<void> _clearAllPlayers() async {
    setState(() => _players.clear());
    await _TremieSavedPlayers.save(_players);
  }

  Future<void> _startGame() async {
    if (_players.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Il faut au moins 2 joueurs pour jouer au Trémie !'),
          backgroundColor: _season.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    await _TremieSavedPlayers.save(_players);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TremieGameBoard(
          initialPlayers: _players,
          season: _season,
          maxRolls: _maxRolls,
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
                          '🎲 Le Trémie',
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
                  // SÉLECTEUR DE LIMITE DE LANCERS
                  Text(
                    'LIMITE DE LANCERS',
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
                            onTap: () => setState(() => _maxRolls = option),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: _maxRolls == option
                                    ? s.primary
                                    : s.surface.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _maxRolls == option
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.14),
                                  width: _maxRolls == option ? 1.8 : 1,
                                ),
                              ),
                              child: Text(
                                option == null ? '∞' : '$option',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _maxRolls == option ? Colors.black : Colors.white,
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
                  _TremieButton3D(
                    label: 'LANCER LE JEU 🎲',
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
// 2. LE MOTEUR DU JEU PRINCIPAL (3D)
// ==========================================
class TremieGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxRolls; // null = Illimité

  const TremieGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
    this.maxRolls,
  });

  @override
  State<TremieGameBoard> createState() => _TremieGameBoardState();
}

class _TremieGameBoardState extends State<TremieGameBoard> {
  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  int _currentPlayerIndex = 0;
  int _rollsPlayed = 0;
  int _die1 = 1;
  int _die2 = 1;
  String? _tremiePlayer;
  int _tremieTurnsCount = 0;
  String _actionMessage = "Touche les dés pour lancer !";
  String _subMessage = "Chaque lancer déclenche ton tour.";
  bool _isRolling = false;

  @override
  void initState() {
    super.initState();
    _season = widget.season ?? SeasonManager.getCurrentSeason();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
  }

  void _finishGame() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameEndScreen(
          gameTitle: '🎲 Le Trémie',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => TremieGameBoard(
                  initialPlayers: _players,
                  season: _season,
                  maxRolls: widget.maxRolls,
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
        title: Text('📜 Règles du Trémie',
            style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("• 🎲 Double : Distribue la valeur du dé (ex: Double 4 = 4 gorgées) à qui tu veux et rejoue !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 🚨 1 et 2 : Tu deviens la TRÉMIE. Si tu l'es déjà, tu restes coincé !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 💥 Le 3 : Chaque 3 fait boire 1 gorgée à la Trémie en cours et te fait rejouer !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 🔒 Libération : Chaque tour passé sans faire 1 et 2 réduit tes tours de Trémie accumulés de 1.",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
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
        title: const Text('🏆 Compteur de Gorgées',
            style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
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
                    Text("${index + 1}. ${entry.key}",
                        style: TextStyle(color: Colors.white, fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal)),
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
              String name = newPlayerCtrl.text.trim();
              if (name.isNotEmpty && !_players.contains(name)) {
                setState(() {
                  _players.add(name);
                  _sipsTracker[name] = 0;
                });
                await _TremieSavedPlayers.save(_players);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Ajouter', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showDoubleDistributionDialog(int totalSips) {
    final Map<String, int> distribution = {for (var p in _players) p: 0};
    int remainingSips = totalSips;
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
                                Text('🔥 DOUBLE $_die1 !',
                                    style: const TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 24)),
                                const SizedBox(height: 4),
                                Text('Distribue tes $totalSips gorgée(s)',
                                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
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
                                  child: _TremieButton3D(
                                    label: 'VALIDER & REJOUER 🎲',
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

  Future<void> _rollDiceWithSuspense() async {
    if (_isRolling) return;

    setState(() {
      _isRolling = true;
      _actionMessage = "Suspense...";
      _subMessage = "";
    });

    final List<int> delays = [40, 40, 50, 50, 60, 70, 90, 120, 160, 220, 300, 450];

    for (int delay in delays) {
      if (!mounted) return;
      await Future.delayed(Duration(milliseconds: delay));
      setState(() {
        _die1 = Random().nextInt(6) + 1;
        _die2 = Random().nextInt(6) + 1;
      });
    }

    await Future.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;

    setState(() => _isRolling = false);
    _analyzeDice();
  }

  void _analyzeDice() {
    _rollsPlayed++;
    final String currentPlayer = _players[_currentPlayerIndex];
    bool shouldReplay = false;
    bool newTremieHit = false;

    if (_die1 == _die2) {
      _actionMessage = "🔥 DOUBLE $_die1 !";
      _subMessage = "$currentPlayer distribue $_die1 gorgée(s) et rejoue !";
      shouldReplay = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showDoubleDistributionDialog(_die1));
    } else if ((_die1 == 1 && _die2 == 2) || (_die1 == 2 && _die2 == 1)) {
      newTremieHit = true;
      if (_tremiePlayer == null) {
        _tremiePlayer = currentPlayer;
        _tremieTurnsCount = 1;
        _actionMessage = "🚨 TU ES TRÉMIE !";
        _subMessage = "$currentPlayer devient la Trémie officielle !";
      } else if (_tremiePlayer == currentPlayer) {
        _actionMessage = "😭 MÊME PAS PEUR...";
        _subMessage = "$currentPlayer fait 1 et 2 et reste Trémie !";
      } else {
        if (_tremieTurnsCount < 3) {
          _tremieTurnsCount++;
          _actionMessage = "🔒 TRÉMIE ENFONCÉE !";
          _subMessage = "$_tremiePlayer accumule $_tremieTurnsCount tour(s) de Trémie !";
        } else {
          _actionMessage = "🔄 CHANGEMENT DE TRÉMIE !";
          _subMessage = "$_tremiePlayer est libéré(e) ! $currentPlayer prend sa place !";
          _tremiePlayer = currentPlayer;
          _tremieTurnsCount = 1;
        }
      }
    } else if (_die1 == 3 || _die2 == 3) {
      final int countOfThrees = (_die1 == 3 ? 1 : 0) + (_die2 == 3 ? 1 : 0);
      if (_tremiePlayer != null) {
        shouldReplay = true;
        _actionMessage = "💥 EFFET 3 !";
        _subMessage = "$_tremiePlayer (Trémie) boit $countOfThrees gorgée(s) !\n$currentPlayer rejoue !";
        _sipsTracker[_tremiePlayer!] = (_sipsTracker[_tremiePlayer!] ?? 0) + countOfThrees;
      } else {
        shouldReplay = false;
        _actionMessage = "Un 3... mais pas de Trémie !";
        _subMessage = "Rien ne se passe. Au joueur suivant.";
      }
    } else {
      _actionMessage = "Rien du tout !";
      _subMessage = "Passez les dés au joueur suivant.";
    }

    if (widget.maxRolls != null && _rollsPlayed >= widget.maxRolls!) {
      _finishGame();
      return;
    }

    setState(() {
      if (!shouldReplay) {
        if (_tremiePlayer == currentPlayer && !newTremieHit) {
          _tremieTurnsCount--;
          if (_tremieTurnsCount <= 0) {
            _subMessage += "\n✨ $_tremiePlayer a fini ses tours, la Trémie est libérée !";
            _tremiePlayer = null;
            _tremieTurnsCount = 0;
          } else {
            _subMessage += "\n🔒 $_tremiePlayer valide 1 tour, mais il lui en reste $_tremieTurnsCount !";
          }
        }
        _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final bool hasTremie = _tremiePlayer != null;
    final String currentPlayerName = _players[_currentPlayerIndex];
    final String rollText = widget.maxRolls == null
        ? 'LANCER ${_rollsPlayed + 1} • ∞'
        : 'LANCER ${_rollsPlayed + 1} / ${widget.maxRolls}';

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
                    s.backgroundBottom.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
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
                              '🎲 Le Trémie',
                              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              hasTremie ? '$rollText  •  🚨 $_tremiePlayer' : rollText,
                              style: TextStyle(
                                color: hasTremie ? const Color(0xFFFF2A75) : s.primary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                              overflow: TextOverflow.ellipsis,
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

                  // INDICATEUR DE TOURS DE TRÉMIE (3 BARRES)
                  if (hasTremie) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final bool isActive = index < _tremieTurnsCount;
                        return Container(
                          width: 40,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: isActive ? const Color(0xFFFFB800) : Colors.white24,
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: isActive
                                ? [const BoxShadow(color: Color(0xFFFFB800), blurRadius: 8)]
                                : [],
                          ),
                        );
                      }),
                    ),
                  ],

                  // PRÉNOM EN GROS EN HAUT
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 4),
                    child: Text(
                      currentPlayerName.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                        shadows: [
                          Shadow(color: s.primary.withValues(alpha: 0.9), blurRadius: 18),
                          const Shadow(color: Colors.black, blurRadius: 8),
                        ],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // ZONE CENTRALE DES DÉS
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        double diceSize = constraints.maxHeight * 0.28;
                        diceSize = diceSize.clamp(100.0, 156.0);
                        double spacing = constraints.maxHeight * 0.05;

                        return GestureDetector(
                          onTap: _isRolling ? null : _rollDiceWithSuspense,
                          behavior: HitTestBehavior.opaque,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildClassicWhiteDice(diceSize, _die1),
                                SizedBox(height: spacing),
                                _buildClassicWhiteDice(diceSize, _die2),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.touch_app_rounded, size: 16, color: s.primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      "TAPE SUR LES DÉS POUR LANCER",
                                      style: TextStyle(
                                        color: s.primary,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1,
                                        shadows: const [Shadow(color: Colors.black, blurRadius: 8)],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // RÉSULTAT EN GROS DIRECTEMENT SUR LE FOND (SANS CARTE)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _actionMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFB800),
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 14),
                              Shadow(color: Color(0xFFFFB800), blurRadius: 10),
                            ],
                          ),
                        ),
                        if (_subMessage.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            _subMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                              shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                            ),
                          ),
                        ],
                      ],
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

  Widget _buildClassicWhiteDice(double size, int value) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
          BoxShadow(
            color: _season.primary.withValues(alpha: 0.3),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: CustomPaint(
        painter: ClassicDicePainter(value: value),
      ),
    );
  }
}

class ClassicDicePainter extends CustomPainter {
  final int value;
  ClassicDicePainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dotPaint = Paint()
      ..color = const Color(0xFF1E1B18)
      ..style = PaintingStyle.fill;

    final double r = size.width * 0.1;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final Offset topLeft = Offset(size.width * 0.25, size.height * 0.25);
    final Offset topRight = Offset(size.width * 0.75, size.height * 0.25);
    final Offset bottomLeft = Offset(size.width * 0.25, size.height * 0.75);
    final Offset bottomRight = Offset(size.width * 0.75, size.height * 0.75);
    final Offset centerLeft = Offset(size.width * 0.25, size.height * 0.5);
    final Offset centerRight = Offset(size.width * 0.75, size.height * 0.5);

    switch (value) {
      case 1:
        canvas.drawCircle(center, r, dotPaint);
        break;
      case 2:
        canvas.drawCircle(topLeft, r, dotPaint);
        canvas.drawCircle(bottomRight, r, dotPaint);
        break;
      case 3:
        canvas.drawCircle(topLeft, r, dotPaint);
        canvas.drawCircle(center, r, dotPaint);
        canvas.drawCircle(bottomRight, r, dotPaint);
        break;
      case 4:
        canvas.drawCircle(topLeft, r, dotPaint);
        canvas.drawCircle(topRight, r, dotPaint);
        canvas.drawCircle(bottomLeft, r, dotPaint);
        canvas.drawCircle(bottomRight, r, dotPaint);
        break;
      case 5:
        canvas.drawCircle(topLeft, r, dotPaint);
        canvas.drawCircle(topRight, r, dotPaint);
        canvas.drawCircle(center, r, dotPaint);
        canvas.drawCircle(bottomLeft, r, dotPaint);
        canvas.drawCircle(bottomRight, r, dotPaint);
        break;
      case 6:
        canvas.drawCircle(topLeft, r, dotPaint);
        canvas.drawCircle(topRight, r, dotPaint);
        canvas.drawCircle(centerLeft, r, dotPaint);
        canvas.drawCircle(centerRight, r, dotPaint);
        canvas.drawCircle(bottomLeft, r, dotPaint);
        canvas.drawCircle(bottomRight, r, dotPaint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant ClassicDicePainter oldDelegate) =>
      oldDelegate.value != value;
}

// ==========================================
// BOUTON 3D STYLE FIESTABOX
// ==========================================
class _TremieButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _TremieButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_TremieButton3D> createState() => _TremieButton3DState();
}

class _TremieButton3DState extends State<_TremieButton3D> {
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