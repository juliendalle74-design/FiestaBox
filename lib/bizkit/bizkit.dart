import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../season_theme.dart';
import '../game_end_screen.dart';

// ==========================================
// 0. UTILITAIRES PARTAGÉS (JOUEURS & THÈME)
// ==========================================
class _BizkitSavedPlayers {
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
class BizkitSetupScreen extends StatefulWidget {
  const BizkitSetupScreen({super.key});

  @override
  State<BizkitSetupScreen> createState() => _BizkitSetupScreenState();
}

class _BizkitSetupScreenState extends State<BizkitSetupScreen> {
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
    final saved = await _BizkitSavedPlayers.load();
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
      await _BizkitSavedPlayers.save(_players);
    }
  }

  Future<void> _removePlayer(int index) async {
    setState(() => _players.removeAt(index));
    await _BizkitSavedPlayers.save(_players);
  }

  Future<void> _clearAllPlayers() async {
    setState(() => _players.clear());
    await _BizkitSavedPlayers.save(_players);
  }

  Future<void> _startGame() async {
    if (_players.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Il faut au moins 2 joueurs pour jouer au Bizkit !'),
          backgroundColor: _season.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    await _BizkitSavedPlayers.save(_players);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BizkitGameBoard(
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
                          '🎲 Le Bizkit',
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
                  _BizkitButton3D(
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
// 2. LE MOTEUR DU JEU BIZKIT (DESIGN 3D)
// ==========================================
class BizkitGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  final SeasonConfig? season;
  final int? maxRolls; // null = Illimité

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
          gameTitle: '🎲 Le Bizkit',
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
                await _BizkitSavedPlayers.save(_players);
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
    _rollsPlayed++;
    final String currentPlayer = _players[_currentPlayerIndex];
    final int sum = _die1 + _die2;
    bool shouldReplay = false;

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
      WidgetsBinding.instance.addPostFrameCallback((_) => _showInventRuleDialog());
    } else if (_die1 == _die2) {
      _actionMessage = "🔥 DOUBLE $_die1 !";
      _subMessage = "$currentPlayer distribue $_die1 gorgée(s) et rejoue !";
      shouldReplay = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showDoubleDistributionDialog(_die1));
    } else if (sum == 7) {
      _actionMessage = "🍻 BIZKIT !";
      _subMessage = "Le dernier à dire 'Bizkit' boit 1 gorgée !";
    } else if (sum == 9) {
      final int leftIndex = (_currentPlayerIndex - 1 + _players.length) % _players.length;
      final String leftPlayer = _players[leftIndex];
      _actionMessage = "⬅️ À TA GAUCHE !";
      _subMessage = "$leftPlayer boit 1 gorgée !";
      _sipsTracker[leftPlayer] = (_sipsTracker[leftPlayer] ?? 0) + 1;
    } else if (sum == 11) {
      final int rightIndex = (_currentPlayerIndex + 1) % _players.length;
      final String rightPlayer = _players[rightIndex];
      _actionMessage = "➡️ À TA DROITE !";
      _subMessage = "$rightPlayer boit 1 gorgée !";
      _sipsTracker[rightPlayer] = (_sipsTracker[rightPlayer] ?? 0) + 1;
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
    }

    if (widget.maxRolls != null && _rollsPlayed >= widget.maxRolls!) {
      _finishGame();
      return;
    }

    setState(() {
      if (!shouldReplay) {
        _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final bool hasBizkitman = _bizkitmanPlayer != null;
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
                      IconButton(icon: Icon(Icons.help_outline_rounded, color: s.primary), onPressed: _showRulesDialog),
                      IconButton(
                        icon: Badge(
                          label: Text('${_activeRules.length}'),
                          isLabelVisible: _activeRules.isNotEmpty,
                          child: const Icon(Icons.assignment_outlined, color: Color(0xFFFFB800)),
                        ),
                        onPressed: _showActiveRulesDialog,
                      ),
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