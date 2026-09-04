import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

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

  void _addPlayer() {
    if (_controller.text.trim().isNotEmpty) {
      setState(() {
        _players.add(_controller.text.trim());
        _controller.clear();
      });
    }
  }

  void _startGame() {
    if (_players.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Il faut au moins 2 joueurs pour jouer au Bizkit !'),
          backgroundColor: Color(0xFF00F0FF),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => BizkitGameBoard(initialPlayers: _players)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text('🎲 Configuration Le Bizkit',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF13102B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF00F0FF).withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: "Nom du joueur...",
                        hintStyle: TextStyle(color: Colors.white38),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _addPlayer(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: Color(0xFF00F0FF), size: 32),
                    onPressed: _addPlayer,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _players.isEmpty
                  ? Center(
                      child: Text('Ajoutez au moins 2 joueurs',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.3))))
                  : ListView.builder(
                      itemCount: _players.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: ListTile(
                            title: Text(_players[index],
                                style: const TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.w600)),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Color(0xFFFF2A75)),
                              onPressed: () => setState(() => _players.removeAt(index)),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00F0FF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _startGame,
                child: const Text('LANCER LE JEU 🎲',
                    style: TextStyle(
                        fontSize: 16, color: Colors.black, fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 2. LE MOTEUR DU JEU BIZKIT
// ==========================================
class BizkitGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  const BizkitGameBoard({super.key, required this.initialPlayers});

  @override
  State<BizkitGameBoard> createState() => _BizkitGameBoardState();
}

class _BizkitGameBoardState extends State<BizkitGameBoard> {
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};
  final List<String> _activeRules = [];

  int _currentPlayerIndex = 0;
  int _die1 = 1;
  int _die2 = 1;
  String? _bizkitmanPlayer;
  String _actionMessage = "Touche les dés pour lancer !";
  String _subMessage = "Chaque lancer déclenche ton tour.";
  bool _isRolling = false;

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('📜 Règles du Bizkit',
            style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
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
            child: const Text('Compris !', style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showActiveRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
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

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Column(
          children: [
            Text('📜 DOUBLE 6 !',
                style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 24)),
            SizedBox(height: 4),
            Text('Invente une règle pour la table !',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Idées de règles :", style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    label: const Text("💪 Main gauche obligatoirement", style: TextStyle(color: Colors.white, fontSize: 11)),
                    onPressed: () => ruleCtrl.text = "Boire obligatoirement de la main gauche",
                  ),
                  ActionChip(
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    label: const Text("🤫 Interdit de dire des prénoms", style: TextStyle(color: Colors.white, fontSize: 11)),
                    onPressed: () => ruleCtrl.text = "Interdit d'utiliser le prénom des joueurs",
                  ),
                  ActionChip(
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    label: const Text("🎲 Si un 4 sort : toucher la table", style: TextStyle(color: Colors.white, fontSize: 11)),
                    onPressed: () => ruleCtrl.text = "Si un dé affiche 4 : le dernier à toucher la table boit",
                  ),
                  ActionChip(
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    label: const Text("🚫 Interdit de dire 'Gorgée'", style: TextStyle(color: Colors.white, fontSize: 11)),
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
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB800),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              String text = ruleCtrl.text.trim();
              if (text.isNotEmpty) {
                setState(() {
                  _activeRules.add(text);
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Valider la règle', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLeaderboardDialog() {
    var sortedEntries = _sipsTracker.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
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
                  border: Border.all(
                      color: index == 0 ? const Color(0xFFFFB800) : Colors.white10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${index + 1}. ${entry.key}",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal)),
                    Text("${entry.value} 🍺",
                        style: const TextStyle(
                            color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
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
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('👤 Ajouter un joueur',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: newPlayerCtrl,
          autofocus: true,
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
              backgroundColor: const Color(0xFF00F0FF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              String name = newPlayerCtrl.text.trim();
              if (name.isNotEmpty && !_players.contains(name)) {
                setState(() {
                  _players.add(name);
                  _sipsTracker[name] = 0;
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Ajouter', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showDoubleDistributionDialog(int totalSips) {
    int remainingSips = totalSips;
    Map<String, int> distribution = {for (var p in _players) p: 0};

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF13102B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Column(
              children: [
                Text('🔥 DOUBLE $_die1 !',
                    style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 22)),
                const SizedBox(height: 4),
                Text('Distribue tes $totalSips gorgée(s)',
                    style: const TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00F0FF).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Restantes : $remainingSips 🍺',
                      style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _players.length,
                itemBuilder: (context, index) {
                  String player = _players[index];
                  int assigned = distribution[player]!;
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(player, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.white38),
                              onPressed: assigned > 0
                                  ? () {
                                      setDialogState(() {
                                        distribution[player] = assigned - 1;
                                        remainingSips++;
                                      });
                                    }
                                  : null,
                            ),
                            Text('$assigned', style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: Color(0xFF00F0FF)),
                              onPressed: remainingSips > 0
                                  ? () {
                                      setDialogState(() {
                                        distribution[player] = assigned + 1;
                                        remainingSips--;
                                      });
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: remainingSips == 0 ? const Color(0xFF10B981) : Colors.grey.shade800,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: remainingSips == 0
                    ? () {
                        setState(() {
                          distribution.forEach((player, sips) {
                            _sipsTracker[player] = (_sipsTracker[player] ?? 0) + sips;
                          });
                        });
                        Navigator.pop(context);
                      }
                    : null,
                child: const Text('Valider la distribution', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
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

    await Future.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;
    setState(() {
      _isRolling = false;
    });
    _analyzeDice();
  }

  // MÉTHODE STRICTE POUR VÉRIFIER SI UN DÉ DÉCLENCHE UNE RÈGLE
  bool _ruleMentionsDie(String rule, int dieValue) {
    // Vérifie le chiffre explicite (ex: "4" ou "5")
    if (rule.contains(dieValue.toString())) return true;

    // Noms des chiffres écrits en lettres (SANS le mot "un" pour éviter la confusion avec l'article)
    final Map<int, String> numberWords = {
      2: "deux",
      3: "trois",
      4: "quatre",
      5: "cinq",
      6: "six",
    };

    if (numberWords.containsKey(dieValue)) {
      String word = numberWords[dieValue]!;
      if (RegExp(r'\b' + word + r'\b', caseSensitive: false).hasMatch(rule)) {
        return true;
      }
    }
    return false;
  }

  void _analyzeDice() {
    String currentPlayer = _players[_currentPlayerIndex];
    int sum = _die1 + _die2;
    bool shouldReplay = false;

    // VÉRIFICATION STRICTE ET PRÉCISE DES RÈGLES INVENTÉES
    List<String> triggeredCustomRules = [];
    for (String rule in _activeRules) {
      if (_ruleMentionsDie(rule, _die1) || _ruleMentionsDie(rule, _die2)) {
        triggeredCustomRules.add(rule);
      }
    }

    // 1. RÈGLE : BIZKITMAN (1 ET 2)
    if ((_die1 == 1 && _die2 == 2) || (_die1 == 2 && _die2 == 1)) {
      _bizkitmanPlayer = currentPlayer;
      _actionMessage = "👑 BIZKITMAN !";
      _subMessage = "$currentPlayer devient le Bizkitman !";
      shouldReplay = false;
    }
    // 2. RÈGLE : DOUBLE 6 (INVENTER UNE RÈGLE)
    else if (_die1 == 6 && _die2 == 6) {
      _actionMessage = "📜 DOUBLE 6 : INVENTE UNE RÈGLE !";
      _subMessage = "$currentPlayer crée une règle pour la partie et rejoue !";
      shouldReplay = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showInventRuleDialog();
      });
    }
    // 3. RÈGLE : AUTRES DOUBLES
    else if (_die1 == _die2) {
      _actionMessage = "🔥 DOUBLE $_die1 !";
      _subMessage = "$currentPlayer distribue $_die1 gorgée(s) et rejoue !";
      shouldReplay = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showDoubleDistributionDialog(_die1);
      });
    }
    // 4. RÈGLE : SOMME DE 7 (BIZKIT)
    else if (sum == 7) {
      _actionMessage = "🍻 BIZKIT !";
      _subMessage = "Le dernier à dire 'Bizkit' boit 1 gorgée !";
      shouldReplay = false;
    }
    // 5. RÈGLE : SOMME DE 9 (À GAUCHE)
    else if (sum == 9) {
      int leftIndex = (_currentPlayerIndex - 1 + _players.length) % _players.length;
      String leftPlayer = _players[leftIndex];
      _actionMessage = "⬅️ À TA GAUCHE !";
      _subMessage = "$leftPlayer boit 1 gorgée !";
      _sipsTracker[leftPlayer] = (_sipsTracker[leftPlayer] ?? 0) + 1;
      shouldReplay = false;
    }
    // 6. RÈGLE : SOMME DE 11 (À DROITE)
    else if (sum == 11) {
      int rightIndex = (_currentPlayerIndex + 1) % _players.length;
      String rightPlayer = _players[rightIndex];
      _actionMessage = "➡️ À TA DROITE !";
      _subMessage = "$rightPlayer boit 1 gorgée !";
      _sipsTracker[rightPlayer] = (_sipsTracker[rightPlayer] ?? 0) + 1;
      shouldReplay = false;
    }
    // 7. SI UNE RÈGLE INVENTÉE EST DÉCLENCHÉE SANS AUTRE ÉVÉNEMENT
    else if (triggeredCustomRules.isNotEmpty) {
      _actionMessage = "⚡ RÈGLE INVENTÉE !";
      _subMessage = triggeredCustomRules.join("\n");
      shouldReplay = false;
    }
    // 8. RIEN DE SPÉCIAL
    else {
      _actionMessage = "Total : $sum";
      _subMessage = "Rien ne se passe. Joueur suivant.";
      shouldReplay = false;
    }

    // SI UNE RÈGLE INVENTÉE SE DÉCLENCHE EN MÊME TEMPS QU'UNE AUTRE ACTION
    if (triggeredCustomRules.isNotEmpty && _actionMessage != "⚡ RÈGLE INVENTÉE !") {
      _subMessage += "\n⚡ Règle active : ${triggeredCustomRules.join(' / ')}";
    }

    // EFFET BIZKITMAN : SI UN DES DÉS EST UN 3
    if (_bizkitmanPlayer != null && (_die1 == 3 || _die2 == 3)) {
      int threesCount = (_die1 == 3 ? 1 : 0) + (_die2 == 3 ? 1 : 0);
      _subMessage += "\n💥 Un 3 ! Le Bizkitman ($_bizkitmanPlayer) boit $threesCount gorgée(s) !";
      _sipsTracker[_bizkitmanPlayer!] = (_sipsTracker[_bizkitmanPlayer!] ?? 0) + threesCount;
    }

    setState(() {
      if (!shouldReplay) {
        _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool hasBizkitman = _bizkitmanPlayer != null;
    String currentPlayerName = _players[_currentPlayerIndex];
    String initial = currentPlayerName.isNotEmpty ? currentPlayerName[0].toUpperCase() : "?";

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text('🎲 Le Bizkit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Color(0xFF00F0FF)),
            tooltip: 'Règles du jeu',
            onPressed: _showRulesDialog,
          ),
          IconButton(
            icon: Badge(
              label: Text('${_activeRules.length}'),
              isLabelVisible: _activeRules.isNotEmpty,
              child: const Icon(Icons.assignment_outlined, color: Color(0xFFFFB800)),
            ),
            tooltip: 'Règles créées',
            onPressed: _showActiveRulesDialog,
          ),
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF10B981)),
            tooltip: 'Ajouter un joueur',
            onPressed: _showAddPlayerDialog,
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB800)),
            tooltip: 'Classement Gorgées',
            onPressed: _showLeaderboardDialog,
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white54),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
        child: Column(
          children: [
            // BARRE INDICATRICE BIZKITMAN
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: hasBizkitman ? const Color(0xFF00F0FF).withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hasBizkitman ? const Color(0xFF00F0FF) : Colors.white24,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (hasBizkitman ? const Color(0xFF00F0FF) : Colors.transparent).withValues(alpha: 0.25),
                    blurRadius: 15,
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    hasBizkitman ? Icons.military_tech_rounded : Icons.shield_outlined,
                    color: hasBizkitman ? const Color(0xFF00F0FF) : Colors.white38,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    hasBizkitman ? "BIZKITMAN : $_bizkitmanPlayer" : "PAS DE BIZKITMAN",
                    style: TextStyle(
                      color: hasBizkitman ? const Color(0xFF00F0FF) : Colors.white54,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // CARTE PROFIL JOUEUR LARGE
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF13102B),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFF00F0FF).withValues(alpha: 0.4),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F0FF).withValues(alpha: 0.12),
                    blurRadius: 12,
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00F0FF), Color(0xFFA855F7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00F0FF).withValues(alpha: 0.4),
                          blurRadius: 8,
                        )
                      ],
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "C'EST À TON TOUR",
                          style: TextStyle(
                            color: const Color(0xFF00F0FF).withValues(alpha: 0.9),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentPlayerName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ZONE CENTRALE DÉS
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double diceSize = constraints.maxHeight * 0.28;
                  diceSize = diceSize.clamp(100.0, 160.0);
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
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.touch_app_rounded,
                                  size: 16, color: const Color(0xFF00F0FF).withValues(alpha: 0.8)),
                              const SizedBox(width: 6),
                              Text(
                                "TAPPE SUR LES DÉS POUR LANCER",
                                style: TextStyle(
                                  color: const Color(0xFF00F0FF).withValues(alpha: 0.8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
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

            const SizedBox(height: 10),

            // BOÎTE D'ACTION À HAUTEUR MINIMALE FIXE
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 110),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF13102B),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white12, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 12,
                  )
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _actionMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFFFB800),
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (_subMessage.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _subMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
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
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: const Color(0xFF00F0FF).withValues(alpha: 0.2),
            blurRadius: 20,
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