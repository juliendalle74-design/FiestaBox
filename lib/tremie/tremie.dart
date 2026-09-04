import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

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
          content: Text('Il faut au moins 2 joueurs pour jouer au Trémie !'),
          backgroundColor: Color(0xFFFF7A00),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => TremieGameBoard(initialPlayers: _players)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text('🎲 Configuration Le Trémie',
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
                border: Border.all(color: const Color(0xFFFF7A00).withValues(alpha: 0.5)),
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
                    icon: const Icon(Icons.add_circle, color: Color(0xFFFF7A00), size: 32),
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
                  backgroundColor: const Color(0xFFFF7A00),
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
// 2. LE MOTEUR DU JEU PRINCIPAL
// ==========================================
class TremieGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  const TremieGameBoard({super.key, required this.initialPlayers});

  @override
  State<TremieGameBoard> createState() => _TremieGameBoardState();
}

class _TremieGameBoardState extends State<TremieGameBoard> {
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  int _currentPlayerIndex = 0;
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
        title: const Row(
          children: [
            Text('📜 Règles du Trémie',
                style: TextStyle(color: Color(0xFFFF7A00), fontWeight: FontWeight.bold)),
          ],
        ),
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
            child: const Text('Compris !', style: TextStyle(color: Color(0xFFFF7A00), fontWeight: FontWeight.bold)),
          )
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
        title: const Row(
          children: [
            Text('🏆 Compteur de Gorgées',
                style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
          ],
        ),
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
                            color: Color(0xFFFF7A00), fontWeight: FontWeight.bold)),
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
              backgroundColor: const Color(0xFFFF7A00),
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
                    style: const TextStyle(color: Color(0xFFFF7A00), fontWeight: FontWeight.bold, fontSize: 22)),
                const SizedBox(height: 4),
                Text('Distribue tes $totalSips gorgée(s)',
                    style: const TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7A00).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Restantes : $remainingSips 🍺',
                      style: const TextStyle(color: Color(0xFFFF7A00), fontWeight: FontWeight.bold, fontSize: 13)),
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
                            Text('$assigned', style: const TextStyle(color: Color(0xFFFF7A00), fontWeight: FontWeight.bold, fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: Color(0xFFFF7A00)),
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

  void _analyzeDice() {
    String currentPlayer = _players[_currentPlayerIndex];
    bool shouldReplay = false;
    bool newTremieHit = false;

    // 1. RÈGLE : LE DOUBLE
    if (_die1 == _die2) {
      _actionMessage = "🔥 DOUBLE $_die1 !";
      _subMessage = "$currentPlayer distribue $_die1 gorgée(s) et rejoue !";
      shouldReplay = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showDoubleDistributionDialog(_die1);
      });
    }
    // 2. RÈGLE : LE 1 ET 2 (TRÉMIE)
    else if ((_die1 == 1 && _die2 == 2) || (_die1 == 2 && _die2 == 1)) {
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
    }
    // 3. RÈGLE : LE 3
    else if (_die1 == 3 || _die2 == 3) {
      int countOfThrees = (_die1 == 3 ? 1 : 0) + (_die2 == 3 ? 1 : 0);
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
    }
    // 4. RIEN
    else {
      _actionMessage = "Rien du tout !";
      _subMessage = "Passez les dés au joueur suivant.";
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
    bool hasTremie = _tremiePlayer != null;
    String currentPlayerName = _players[_currentPlayerIndex];
    String initial = currentPlayerName.isNotEmpty ? currentPlayerName[0].toUpperCase() : "?";

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text('🎲 Le Trémie', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Color(0xFFFF7A00)),
            tooltip: 'Règles',
            onPressed: _showRulesDialog,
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
            // BARRE INDICATRICE TRÉMIE
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: hasTremie ? const Color(0xFFFF2A75).withValues(alpha: 0.18) : const Color(0xFF10B981).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hasTremie ? const Color(0xFFFF2A75) : const Color(0xFF10B981),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (hasTremie ? const Color(0xFFFF2A75) : const Color(0xFF10B981)).withValues(alpha: 0.25),
                    blurRadius: 15,
                  )
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        hasTremie ? Icons.warning_amber_rounded : Icons.shield_outlined,
                        color: hasTremie ? const Color(0xFFFF2A75) : const Color(0xFF10B981),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        hasTremie ? "TRÉMIE : $_tremiePlayer" : "AUCUNE TRÉMIE DÉSIGNÉE",
                        style: TextStyle(
                          color: hasTremie ? const Color(0xFFFF2A75) : const Color(0xFF10B981),
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  if (hasTremie) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        bool isActive = index < _tremieTurnsCount;
                        return Container(
                          width: 35,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: isActive ? const Color(0xFFFFB800) : Colors.white12,
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: isActive ? [const BoxShadow(color: Color(0xFFFFB800), blurRadius: 6)] : [],
                          ),
                        );
                      }),
                    ),
                  ]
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
                  color: const Color(0xFFFF7A00).withValues(alpha: 0.4),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF7A00).withValues(alpha: 0.12),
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
                        colors: [Color(0xFFFF7A00), Color(0xFFFF2A75)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7A00).withValues(alpha: 0.4),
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
                            color: const Color(0xFFFF7A00).withValues(alpha: 0.9),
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
                                  size: 16, color: const Color(0xFFFF7A00).withValues(alpha: 0.8)),
                              const SizedBox(width: 6),
                              Text(
                                "TAPPE SUR LES DÉS POUR LANCER",
                                style: TextStyle(
                                  color: const Color(0xFFFF7A00).withValues(alpha: 0.8),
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
            color: const Color(0xFFFF7A00).withValues(alpha: 0.2),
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