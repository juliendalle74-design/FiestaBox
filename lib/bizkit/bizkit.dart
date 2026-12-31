import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../fiesta_mix/fiesta_mix_manager.dart';
import '../season_theme.dart';
import '../game_end_screen.dart';
import '../player_avatar.dart';
import '../select_players_screen.dart';

class _BizkitSavedPlayers {
  static const String _key = 'fiesta_saved_players';

  static Future<void> save(List<String> players) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, players);
  }
}

class BizkitSetupScreen extends StatelessWidget {
  const BizkitSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SelectPlayersScreen(
      title: '🎲 Le Bizkit',
      startButtonLabel: 'LANCER LE JEU 🎲',
      limitLabel: 'LIMITE DE LANCERS',
      limitOptions: const [50, 100, 150, null],
      initialLimit: 50,
      onStart: (players, limit) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BizkitGameBoard(
              initialPlayers: players,
              maxRolls: limit,
            ),
          ),
        );
      },
    );
  }
}

class BizkitGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxRolls;

  const BizkitGameBoard({
    super.key,
    required this.initialPlayers,
    this.season,
    this.maxRolls,
  });

  @override
  State<BizkitGameBoard> createState() => _BizkitGameBoardState();
}

class _BizkitGameBoardState extends State<BizkitGameBoard> {
  late SeasonConfig _season;
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};
  final List<String> _activeRules = [];

  int _currentPlayerIndex = 0;
  int _rollsPlayed = 0;
  int _die1 = 1;
  int _die2 = 1;
  String? _bizkitmanPlayer;
  String _actionMessage = "Touche les dés pour lancer !";
  String _subMessage = "Chaque lancer déclenche ton tour.";
  bool _isRolling = false;
  bool _navigatedToEnd = false;

  bool _showTurnWatermark = false;
  String _turnWatermarkName = '';
  Timer? _watermarkTimer;

  String? _toastMessage;
  Color _toastColor = const Color(0xFFFF2A75);
  Timer? _toastTimer;

  bool get _isUiLocked =>
      _isRolling || _toastMessage != null || _showTurnWatermark;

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
    _loadAvatars();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _players.isNotEmpty) {
        _triggerTurnWatermark(_currentPlayer);
      }
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _watermarkTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadAvatars() async {
    await PlayerAvatarService.loadAll();
    if (mounted) setState(() {});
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
          gameTitle: '🎲 Le Bizkit',
          gameKey: 'bizkit',
          sipsTracker: Map.from(_sipsTracker),
          season: _season,
          onReplay: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => BizkitGameBoard(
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
        title: Text('📜 Règles du Bizkit',
            style: TextStyle(color: _season.primary, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("• 🎯 Somme de 7 (BIZKIT) : Le dernier à dire 'Bizkit' boit 1 gorgée !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• ⬅️ Somme de 9 : Le joueur à TA GAUCHE boit 1 gorgée !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• ➡️ Somme de 11 : Le joueur à TA DROITE boit 1 gorgée !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 👑 1 et 2 (BIZKITMAN) : Tu deviens le Bizkitman ! Dès qu'un dé fait 3, tu bois 1 gorgée !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 📜 Double 6 : Tu inventes une règle pour toute la partie !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 🎲 Autres Doubles : Distribue le nombre de gorgées du dé et rejoue !",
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

  void _showActiveRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _season.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('📝 Règles inventées en cours',
            style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: double.maxFinite,
          child: _activeRules.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text("Aucune règle n'a encore été inventée.\nFaites un Double 6 !",
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _activeRules.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.3)),
                      ),
                      child: Text("• ${_activeRules[index]}",
                          style: const TextStyle(color: Colors.white, fontSize: 14)),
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

  void _showInventRuleDialog() {
    final TextEditingController ruleCtrl = TextEditingController();
    const Color accent = Color(0xFFFFB800);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Regle',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.75, end: 1.0).animate(curved),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  constraints: const BoxConstraints(maxWidth: 440),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_season.surface, const Color(0xFF0A0818)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: accent, width: 2),
                    boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.3), blurRadius: 28)],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('📜 DOUBLE 6 !',
                            style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 24)),
                        const SizedBox(height: 4),
                        const Text('Invente une règle pour la table !',
                            style: TextStyle(color: Colors.white70, fontSize: 13.5)),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ActionChip(
                              backgroundColor: Colors.white.withValues(alpha: 0.08),
                              label: const Text("💪 Main gauche obligatoire", style: TextStyle(color: Colors.white, fontSize: 11)),
                              onPressed: () => ruleCtrl.text = "Boire obligatoirement de la main gauche",
                            ),
                            ActionChip(
                              backgroundColor: Colors.white.withValues(alpha: 0.08),
                              label: const Text("🤫 Sans prénoms", style: TextStyle(color: Colors.white, fontSize: 11)),
                              onPressed: () => ruleCtrl.text = "Interdit d'utiliser le prénom des joueurs",
                            ),
                            ActionChip(
                              backgroundColor: Colors.white.withValues(alpha: 0.08),
                              label: const Text("🎲 4 : toucher la table", style: TextStyle(color: Colors.white, fontSize: 11)),
                              onPressed: () => ruleCtrl.text = "Si un dé affiche 4 : le dernier à toucher la table boit",
                            ),
                            ActionChip(
                              backgroundColor: Colors.white.withValues(alpha: 0.08),
                              label: const Text("🚫 Sans 'Gorgée'", style: TextStyle(color: Colors.white, fontSize: 11)),
                              onPressed: () => ruleCtrl.text = "Interdit de prononcer le mot 'Gorgée'",
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: ruleCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Saisis ou choisis ta règle...",
                            hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.06),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _BizkitButton3D(
                          label: 'VALIDER LA RÈGLE ✅',
                          color: accent,
                          textColor: Colors.black,
                          onTap: () {
                            String text = ruleCtrl.text.trim();
                            if (text.isNotEmpty) {
                              setState(() => _activeRules.add(text));
                            }
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal,
                        ),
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
              String name = newPlayerCtrl.text.trim();
              if (name.isEmpty) return;
              if (_players.any((p) => p.toLowerCase() == name.toLowerCase())) return;

              setState(() {
                _players.add(name);
                _sipsTracker[name] = 0;
              });
              await _BizkitSavedPlayers.save(_players);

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
                                  child: _BizkitButton3D(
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
                                      _syncMixSips();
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
    if (_isUiLocked) return;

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

  bool _ruleMentionsDie(String rule, int dieValue) {
    if (rule.contains(dieValue.toString())) return true;
    const Map<int, String> numberWords = {
      2: "deux",
      3: "trois",
      4: "quatre",
      5: "cinq",
      6: "six",
    };
    if (numberWords.containsKey(dieValue)) {
      final word = numberWords[dieValue]!;
      if (RegExp(r'\b' + word + r'\b', caseSensitive: false).hasMatch(rule)) {
        return true;
      }
    }
    return false;
  }

  void _analyzeDice() {
    final mix = FiestaMixManager.instance;
    if (mix.isActive &&
        mix.mode == FiestaMixMode.fiveMinutes &&
        mix.gameEndTime != null &&
        DateTime.now().isAfter(mix.gameEndTime!)) {
      _syncMixSips();
      mix.finishCurrentGame(context);
      return;
    }

    _rollsPlayed++;
    final bool isGameOver =
        (widget.maxRolls != null && _rollsPlayed >= widget.maxRolls!);
    final String currentPlayer = _currentPlayer;
    final int sum = _die1 + _die2;
    bool shouldReplay = false;
    String? toastMsg;
    Color toastCol = const Color(0xFFFF2A75);

    final List<String> triggeredCustomRules = [];
    for (String rule in _activeRules) {
      if (_ruleMentionsDie(rule, _die1) || _ruleMentionsDie(rule, _die2)) {
        triggeredCustomRules.add(rule);
      }
    }

    if ((_die1 == 1 && _die2 == 2) || (_die1 == 2 && _die2 == 1)) {
      _bizkitmanPlayer = currentPlayer;
      _actionMessage = "👑 BIZKITMAN !";
      _subMessage = "$currentPlayer devient le Bizkitman !";
    } else if (_die1 == 6 && _die2 == 6) {
      _actionMessage = "📜 DOUBLE 6 !";
      _subMessage = "$currentPlayer invente une règle et rejoue !";
      shouldReplay = true;
      if (!isGameOver) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _showInventRuleDialog(),
        );
      }
    } else if (_die1 == _die2) {
      _actionMessage = "🔥 DOUBLE $_die1 !";
      _subMessage = "$currentPlayer distribue $_die1 gorgée(s) et rejoue !";
      shouldReplay = true;
      if (!isGameOver) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _showDoubleDistributionDialog(_die1),
        );
      }
    } else if (sum == 7) {
      _actionMessage = "🍻 BIZKIT !";
      _subMessage = "Le dernier à dire 'Bizkit' boit 1 gorgée !";
    } else if (sum == 9) {
      final int leftIndex = (_currentPlayerIndex - 1 + _players.length) % _players.length;
      final String leftPlayer = _players[leftIndex];
      _actionMessage = "⬅️ À TA GAUCHE !";
      _subMessage = "$leftPlayer boit 1 gorgée !";
      _sipsTracker[leftPlayer] = (_sipsTracker[leftPlayer] ?? 0) + 1;
      toastMsg = "⬅️ $leftPlayer boit 1 gorgée ! 🍺";
    } else if (sum == 11) {
      final int rightIndex = (_currentPlayerIndex + 1) % _players.length;
      final String rightPlayer = _players[rightIndex];
      _actionMessage = "➡️ À TA DROITE !";
      _subMessage = "$rightPlayer boit 1 gorgée !";
      _sipsTracker[rightPlayer] = (_sipsTracker[rightPlayer] ?? 0) + 1;
      toastMsg = "➡️ $rightPlayer boit 1 gorgée ! 🍺";
    } else if (triggeredCustomRules.isNotEmpty) {
      _actionMessage = "⚡ RÈGLE INVENTÉE !";
      _subMessage = triggeredCustomRules.join("\n");
    } else {
      _actionMessage = "Total : $sum";
      _subMessage = "Rien ne se passe. Joueur suivant.";
    }

    if (triggeredCustomRules.isNotEmpty && _actionMessage != "⚡ RÈGLE INVENTÉE !") {
      _subMessage += "\n⚡ Règle active : ${triggeredCustomRules.join(' / ')}";
    }

    if (_bizkitmanPlayer != null && (_die1 == 3 || _die2 == 3)) {
      final int threesCount = (_die1 == 3 ? 1 : 0) + (_die2 == 3 ? 1 : 0);
      _subMessage += "\n💥 Un 3 ! Le Bizkitman ($_bizkitmanPlayer) boit $threesCount gorgée(s) !";
      _sipsTracker[_bizkitmanPlayer!] = (_sipsTracker[_bizkitmanPlayer!] ?? 0) + threesCount;
      toastMsg = "👑 $_bizkitmanPlayer boit $threesCount gorgée(s) ! 🍺";
    }

    _syncMixSips();

    if (mix.isActive && mix.mode == FiestaMixMode.oneRoundPerPlayer && !shouldReplay) {
      mix.registerTurn(context);
      if (!mounted || mix.currentTurn >= mix.players.length) {
        _syncMixSips();
        return;
      }
    }

    if (isGameOver) {
      _finishGame();
      return;
    }

    setState(() {
      if (!shouldReplay) {
        _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      }
    });

    if (toastMsg != null) {
      _showToast(toastMsg, color: toastCol);
    } else if (!shouldReplay && _players.isNotEmpty) {
      _triggerTurnWatermark(_currentPlayer);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final bool hasBizkitman = _bizkitmanPlayer != null;
    final String currentPlayerName = _currentPlayer;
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
            child: AbsorbPointer(
              absorbing: _isUiLocked,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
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
                                '🎲 Le Bizkit',
                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                hasBizkitman ? '$rollText  •  👑 $_bizkitmanPlayer' : rollText,
                                style: TextStyle(
                                  color: s.primary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(icon: Icon(Icons.help_outline_rounded, color: s.primary), onPressed: _isUiLocked ? null : _showRulesDialog),
                        IconButton(
                          icon: Badge(
                            label: Text('${_activeRules.length}'),
                            isLabelVisible: _activeRules.isNotEmpty,
                            child: const Icon(Icons.assignment_outlined, color: Color(0xFFFFB800)),
                          ),
                          onPressed: _isUiLocked ? null : _showActiveRulesDialog,
                        ),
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
                      padding: const EdgeInsets.only(top: 10, bottom: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PlayerAvatar(
                            name: currentPlayerName,
                            size: 46,
                            borderColor: s.primary,
                          ),
                          const SizedBox(width: 12),
                          Flexible(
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
                        ],
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          double diceSize = constraints.maxHeight * 0.28;
                          diceSize = diceSize.clamp(100.0, 156.0);
                          double spacing = constraints.maxHeight * 0.05;

                          return GestureDetector(
                            onTap: _isUiLocked ? null : _rollDiceWithSuspense,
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

class _BizkitButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _BizkitButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_BizkitButton3D> createState() => _BizkitButton3DState();
}

class _BizkitButton3DState extends State<_BizkitButton3D> {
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