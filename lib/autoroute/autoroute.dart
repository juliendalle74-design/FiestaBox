import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. CONFIGURATION INITIALE DES JOUEURS
// ==========================================
class AutorouteScreen extends StatefulWidget {
  const AutorouteScreen({super.key});

  @override
  State<AutorouteScreen> createState() => _AutorouteScreenState();
}

class _AutorouteScreenState extends State<AutorouteScreen> {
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
        SnackBar(
          content: const Text('Il faut au moins 2 joueurs pour jouer à l\'Autoroute !'),
          backgroundColor: const Color(0xFFFF2A75),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AutorouteGameBoard(initialPlayers: _players),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text(
          '🛣️ Configuration Autoroute',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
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
                border: Border.all(color: const Color(0xFFFF2A75).withValues(alpha: 0.5)),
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
                    icon: const Icon(Icons.add_circle, color: Color(0xFFFF2A75), size: 32),
                    onPressed: _addPlayer,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _players.isEmpty
                  ? Center(
                      child: Text(
                        'Ajoutez au moins 2 joueurs pour démarrer',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                      ),
                    )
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
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFFFF2A75),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(
                              _players[index],
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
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
                  backgroundColor: const Color(0xFFFF2A75),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _startGame,
                child: const Text(
                  'PRENDRE L\'AUTOROUTE 🛣️',
                  style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 2. MODÈLE DE CARTE
// ==========================================
class PlayingCard {
  final int value; // 2 à 14
  final String suit; // ♠️, ♥️, ♦️, ♣️
  bool isFlipped;

  PlayingCard({required this.value, required this.suit, this.isFlipped = false});

  String get rankText {
    switch (value) {
      case 11:
        return 'J';
      case 12:
        return 'Q';
      case 13:
        return 'K';
      case 14:
        return 'A';
      default:
        return value.toString();
    }
  }

  bool get isRed => suit == '♥️' || suit == '♦️';
  Color get suitColor => isRed ? const Color(0xFFD32F2F) : const Color(0xFF1E1E24);
}

// ==========================================
// 3. WIDGET CARTE TRADITIONNELLE HORIZONTALE
// ==========================================
class AuthenticHorizontalCardWidget extends StatelessWidget {
  final PlayingCard card;
  final bool isCurrent;

  const AuthenticHorizontalCardWidget({
    super.key,
    required this.card,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    const double cardWidth = 100.0;
    const double cardHeight = 60.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: cardWidth,
      height: cardHeight,
      decoration: BoxDecoration(
        color: card.isFlipped ? const Color(0xFFFAFAFA) : const Color(0xFF1A5BB8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCurrent ? const Color(0xFFFF2A75) : Colors.white,
          width: isCurrent ? 3.0 : 1.8,
        ),
        boxShadow: [
          if (isCurrent)
            const BoxShadow(
              color: Color(0xFFFF2A75),
              blurRadius: 12,
              spreadRadius: 1,
            )
          else
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: card.isFlipped
          ? Stack(
              children: [
                Positioned(
                  top: 3,
                  left: 5,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        card.rankText,
                        style: TextStyle(
                          color: card.suitColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        card.suit,
                        style: const TextStyle(fontSize: 9, height: 1.0),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: Text(
                    card.suit,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                Positioned(
                  bottom: 3,
                  right: 5,
                  child: RotatedBox(
                    quarterTurns: 2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          card.rankText,
                          style: TextStyle(
                            color: card.suitColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          card.suit,
                          style: const TextStyle(fontSize: 9, height: 1.0),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.white38, width: 1),
              ),
              child: CustomPaint(
                painter: CardBackPatternPainter(),
              ),
            ),
    );
  }
}

class CardBackPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    double step = 7.0;

    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// 4. LE MOTEUR DE JEU DE L'AUTOROUTE
// ==========================================
class AutorouteGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  const AutorouteGameBoard({super.key, required this.initialPlayers});

  @override
  State<AutorouteGameBoard> createState() => _AutorouteGameBoardState();
}

class _AutorouteGameBoardState extends State<AutorouteGameBoard> {
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};

  int _currentPlayerIndex = 0;
  int _currentStep = 0; // De 0 à 6
  late List<PlayingCard> _highwayCards;

  String _actionMessage = "Plus haut (+) ou Plus bas (-) ?";
  String _subMessage = "Devine la carte suivante !";
  bool _isProcessing = false;

  final List<String> _suits = ['♠️', '♥️', '♦️', '♣️'];

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
    }
    _generateHighway();
  }

  void _generateHighway() {
    final random = Random();
    _highwayCards = List.generate(7, (_) {
      return PlayingCard(
        value: random.nextInt(13) + 2,
        suit: _suits[random.nextInt(4)],
        isFlipped: false,
      );
    });
    _highwayCards[0].isFlipped = true;
    _currentStep = 0;
  }

  void _nextPlayer() {
    setState(() {
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
      _generateHighway();
      _actionMessage = "Plus haut (+) ou Plus bas (-) ?";
      _subMessage = "Devine la carte suivante !";
      _isProcessing = false;
    });
  }

  void _abandonTurn() {
    String currentPlayer = _players[_currentPlayerIndex];
    int penaltySips = _currentStep + 1; // Gorgées dues au niveau actuel

    _sipsTracker[currentPlayer] = (_sipsTracker[currentPlayer] ?? 0) + penaltySips;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '🏳️ ABANDON !',
          style: TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.bold, fontSize: 24),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              currentPlayer,
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFF2A75).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFF2A75)),
              ),
              child: Text(
                'BOIS $penaltySips GORGÉE(S) ! 🍺',
                style: const TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Tu t\'arrêtes à l\'étape ${_currentStep + 1}/7. Tour suivant !',
              style: const TextStyle(color: Colors.white54, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A75),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(context);
              _nextPlayer();
            },
            child: const Text('Santé & Joueur Suivant 🍺', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showDrinkDialog(String player, int sips, String cardRevealed) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: [
            const Text(
              '🚨 PERDU !',
              style: TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.bold, fontSize: 24),
            ),
            const SizedBox(height: 6),
            Text(
              'La carte était $cardRevealed',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              player,
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFF2A75).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFF2A75)),
              ),
              child: Text(
                'BOIS $sips GORGÉE(S) ! 🍺',
                style: const TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Crash sur l\'autoroute ! Passage au joueur suivant.',
              style: TextStyle(color: Colors.white38, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A75),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(context);
              _nextPlayer();
            },
            child: const Text('Santé & Joueur Suivant 🍺', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showVictoryDistributionDialog(String winner, int totalSips) {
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
                const Text(
                  '🎉 VICTOIRE !',
                  style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  '$winner a franchi les 7 cartes !',
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB800).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Gorgées à donner : $remainingSips 🍺',
                    style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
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
                        Text(
                          player,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: player == winner ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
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
                            Text(
                              '$assigned',
                              style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: Color(0xFFFFB800)),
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
                        _nextPlayer();
                      }
                    : null,
                child: const Text('Valider et passer la main', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '📜 Règles de l\'Autoroute',
          style: TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.bold),
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("• 🔮 Devine si la carte suivante est PLUS HAUTE (+) ou PLUS BASSE (-).",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 🟢 Bon prono : La carte se révèle et tu montes à la carte suivante.",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 🚨 Erreur ou Égalité : Tu bois autant de gorgées que la position manquée et la main passe !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 🏳️ Abandon : Tu peux abandonner à tout moment pour boire l'étape actuelle et passer la main !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
              SizedBox(height: 8),
              Text("• 🏆 Victoire : Si tu franchis les 7 cartes, tu distribues 7 gorgées aux autres !",
                  style: TextStyle(color: Colors.white70, height: 1.4)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris !', style: TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.bold)),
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
        backgroundColor: const Color(0xFF13102B),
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
                    Text(
                      "${index + 1}. ${entry.key}",
                      style: TextStyle(color: Colors.white, fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal),
                    ),
                    Text("${entry.value} 🍺", style: const TextStyle(color: Color(0xFFFF2A75), fontWeight: FontWeight.bold)),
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
        title: const Text('👤 Ajouter un joueur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
              backgroundColor: const Color(0xFFFF2A75),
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
            child: const Text('Ajouter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _guess(bool isHigher) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    int nextIndex = _currentStep + 1;
    PlayingCard currentCard = _highwayCards[_currentStep];
    PlayingCard nextCard = _highwayCards[nextIndex];

    setState(() {
      nextCard.isFlipped = true;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    String currentPlayer = _players[_currentPlayerIndex];
    bool isCorrect = isHigher
        ? (nextCard.value > currentCard.value)
        : (nextCard.value < currentCard.value);

    if (isCorrect) {
      if (nextIndex == 6) {
        _showVictoryDistributionDialog(currentPlayer, 7);
      } else {
        setState(() {
          _currentStep = nextIndex;
          _actionMessage = "🟢 BIEN JOUÉ ! (${nextCard.rankText}${nextCard.suit})";
          _subMessage = "Plus haut (+) ou Plus bas (-) ?";
          _isProcessing = false;
        });
      }
    } else {
      int sips = nextIndex;
      if (sips < 1) sips = 1;

      _sipsTracker[currentPlayer] = (_sipsTracker[currentPlayer] ?? 0) + sips;
      _showDrinkDialog(currentPlayer, sips, "${nextCard.rankText}${nextCard.suit}");
    }
  }

  @override
  Widget build(BuildContext context) {
    String currentPlayerName = _players[_currentPlayerIndex];
    String initial = currentPlayerName.isNotEmpty ? currentPlayerName[0].toUpperCase() : "?";

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text('L\'Autoroute', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Color(0xFFFF2A75)),
            tooltip: 'Règles du jeu',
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
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          children: [
            // BARRE DE PROGRESSION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFF2A75).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFF2A75), width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_road_rounded, color: Color(0xFFFF2A75), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    "ÉTAPES EN COURS : ${_currentStep + 1} / 7",
                    style: const TextStyle(
                      color: Color(0xFFFF2A75),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // CARTE PROFIL JOUEUR
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF13102B),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFFF2A75).withValues(alpha: 0.4),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFFFF2A75), Color(0xFFFF7A00)],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "C'EST À TON TOUR",
                          style: TextStyle(
                            color: const Color(0xFFFF2A75).withValues(alpha: 0.9),
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          currentPlayerName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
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

            // ZONE CENTRALE : CARTES + PLUS/MOINS SUR LES CÔTÉS
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    // BOUTON MOINS (-) À GAUCHE
                    SizedBox(
                      width: 65,
                      height: 120,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF2A75),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _isProcessing ? null : () => _guess(false),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_downward_rounded, color: Colors.white, size: 28),
                            SizedBox(height: 4),
                            Text("MOINS\n(-)",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ),
                    ),

                    // LISTE DES CARTES AU MILIEU
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        itemCount: 7,
                        itemBuilder: (context, index) {
                          bool isCurrent = index == _currentStep;
                          PlayingCard card = _highwayCards[index];

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3.0),
                            child: Center(
                              child: AuthenticHorizontalCardWidget(
                                card: card,
                                isCurrent: isCurrent,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // BOUTON PLUS (+) À DROITE
                    SizedBox(
                      width: 65,
                      height: 120,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _isProcessing ? null : () => _guess(true),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_upward_rounded, color: Colors.black, size: 28),
                            SizedBox(height: 4),
                            Text("PLUS\n(+)",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 11, color: Colors.black, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // BOÎTE D'ACTION ET BOUTON ABANDONNER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF13102B),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white12, width: 1.2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _actionMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFFFB800),
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (_subMessage.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      _subMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  
                  // BOUTON ABANDONNER
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFF2A75), width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isProcessing ? null : _abandonTurn,
                      icon: const Icon(Icons.flag_rounded, color: Color(0xFFFF2A75), size: 18),
                      label: Text(
                        "ABANDONNER & PASSER (${_currentStep + 1} 🍺)",
                        style: const TextStyle(
                          color: Color(0xFFFF2A75),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}