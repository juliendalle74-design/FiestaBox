import 'dart:math';
import 'package:flutter/material.dart';

// ==========================================
// 1. ÉCRAN DE CONFIGURATION DES JOUEURS
// ==========================================
class PyramideScreen extends StatefulWidget {
  const PyramideScreen({super.key});

  @override
  State<PyramideScreen> createState() => _PyramideScreenState();
}

class _PyramideScreenState extends State<PyramideScreen> {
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
          content: const Text('Il faut au moins 2 joueurs pour jouer à la Pyramide !'),
          backgroundColor: const Color(0xFFA855F7),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PyramideGameBoard(initialPlayers: _players),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B081C),
      appBar: AppBar(
        title: const Text(
          '📐 Configuration Pyramide',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 0.5),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.5),
            radius: 1.2,
            colors: [Color(0xFF2E1065), Color(0xFF0B081C)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1B4B).withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.6), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFA855F7).withValues(alpha: 0.2),
                      blurRadius: 15,
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: "Nom du joueur...",
                          hintStyle: TextStyle(color: Colors.white38),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _addPlayer(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Color(0xFFA855F7), size: 34),
                      onPressed: _addPlayer,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: _players.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.style_outlined, color: Colors.white24, size: 64),
                            SizedBox(height: 12),
                            Text(
                              'Ajoutez au moins 2 joueurs pour débuter',
                              style: TextStyle(color: Colors.white38, fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: _players.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.white.withValues(alpha: 0.08), Colors.white.withValues(alpha: 0.03)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFA855F7),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(
                                _players[index],
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF2A75)),
                                onPressed: () => setState(() => _players.removeAt(index)),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFA855F7), Color(0xFFEC4899)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFA855F7).withValues(alpha: 0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: _startGame,
                    child: const Text(
                      'LANCER LA DISTRIBUTION 🎴',
                      style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1),
                    ),
                  ),
                ),
              ),
            ],
          ),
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
  Color get suitColor => isRed ? const Color(0xFFEF4444) : const Color(0xFF1E293B);
}

// ==========================================
// 3. WIDGETS CARTES 3D HIGH-END
// ==========================================
class PremiumCardWidget extends StatelessWidget {
  final PlayingCard card;
  final bool isCurrent;
  final double width;
  final double height;

  const PremiumCardWidget({
    super.key,
    required this.card,
    this.isCurrent = false,
    this.width = 56.0,
    this.height = 80.0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: card.isFlipped ? const Color(0xFFFAFAFC) : const Color(0xFF1E1B4B),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCurrent
              ? const Color(0xFF00F0FF)
              : (card.isFlipped ? Colors.black12 : const Color(0xFF4C1D95)),
          width: isCurrent ? 3.0 : 1.2,
        ),
        boxShadow: [
          if (isCurrent)
            const BoxShadow(
              color: Color(0xFF00F0FF),
              blurRadius: 16,
              spreadRadius: 2,
            )
          else
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: card.isFlipped
          ? Stack(
              children: [
                Positioned(
                  top: 4,
                  left: 5,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        card.rankText,
                        style: TextStyle(
                          color: card.suitColor,
                          fontSize: width * 0.25,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        card.suit,
                        style: TextStyle(fontSize: width * 0.20, height: 1.0),
                      ),
                    ],
                  ),
                ),
                Center(
                  child: Text(
                    card.suit,
                    style: TextStyle(fontSize: width * 0.44),
                  ),
                ),
                Positioned(
                  bottom: 4,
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
                            fontSize: width * 0.25,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                          ),
                        ),
                        Text(
                          card.suit,
                          style: TextStyle(fontSize: width * 0.20, height: 1.0),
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
                borderRadius: BorderRadius.circular(7),
                gradient: const LinearGradient(
                  colors: [Color(0xFF312E81), Color(0xFF1E1B4B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.4), width: 1),
              ),
              child: CustomPaint(
                painter: CardPatternPainter(),
              ),
            ),
    );
  }
}

class HeroDistributionCardWidget extends StatelessWidget {
  final PlayingCard? card;

  const HeroDistributionCardWidget({super.key, this.card});

  @override
  Widget build(BuildContext context) {
    final isFlipped = card != null && card!.isFlipped;

    return LayoutBuilder(
      builder: (context, constraints) {
        double cardHeight = constraints.maxHeight > 0 ? min(constraints.maxHeight * 0.88, 420.0) : 340.0;
        double cardWidth = cardHeight * 0.68;

        if (cardWidth > constraints.maxWidth * 0.88) {
          cardWidth = constraints.maxWidth * 0.88;
          cardHeight = cardWidth / 0.68;
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (Widget child, Animation<double> animation) {
            final rotate = Tween(begin: pi, end: 0.0).animate(animation);
            return AnimatedBuilder(
              animation: rotate,
              child: child,
              builder: (context, child) {
                final isBack = ValueKey(isFlipped) != child!.key;
                var value = isBack ? min(rotate.value, pi / 2) : rotate.value;
                return Transform(
                  transform: Matrix4.rotationY(value),
                  alignment: Alignment.center,
                  child: child,
                );
              },
            );
          },
          child: Container(
            key: ValueKey(isFlipped),
            width: cardWidth,
            height: cardHeight,
            decoration: BoxDecoration(
              color: isFlipped ? const Color(0xFFFAFAFC) : const Color(0xFF1E1B4B),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isFlipped ? const Color(0xFFA855F7) : const Color(0xFF6D28D9),
                width: 3.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isFlipped
                      ? const Color(0xFFA855F7).withValues(alpha: 0.6)
                      : const Color(0xFF6D28D9).withValues(alpha: 0.3),
                  blurRadius: 32,
                  spreadRadius: 4,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: isFlipped
                ? Stack(
                    children: [
                      Positioned(
                        top: cardHeight * 0.06,
                        left: cardWidth * 0.08,
                        child: Column(
                          children: [
                            Text(
                              card!.rankText,
                              style: TextStyle(
                                color: card!.suitColor,
                                fontSize: cardWidth * 0.22,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              card!.suit,
                              style: TextStyle(fontSize: cardWidth * 0.17, height: 1.0),
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Text(
                          card!.suit,
                          style: TextStyle(fontSize: cardWidth * 0.48),
                        ),
                      ),
                      Positioned(
                        bottom: cardHeight * 0.06,
                        right: cardWidth * 0.08,
                        child: RotatedBox(
                          quarterTurns: 2,
                          child: Column(
                            children: [
                              Text(
                                card!.rankText,
                                style: TextStyle(
                                  color: card!.suitColor,
                                  fontSize: cardWidth * 0.22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                card!.suit,
                                style: TextStyle(fontSize: cardWidth * 0.17, height: 1.0),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF312E81), Color(0xFF0F172A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.4)),
                    ),
                    child: Stack(
                      children: [
                        CustomPaint(painter: CardPatternPainter()),
                        Center(
                          child: Icon(Icons.style_rounded, color: const Color(0xFFA855F7), size: cardWidth * 0.38),
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class CardPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFA855F7).withValues(alpha: 0.2)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    double step = 8.0;

    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), paint);
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// 4. MOTEUR DU JEU LA PYRAMIDE
// ==========================================
class PyramideGameBoard extends StatefulWidget {
  final List<String> initialPlayers;
  const PyramideGameBoard({super.key, required this.initialPlayers});

  @override
  State<PyramideGameBoard> createState() => _PyramideGameBoardState();
}

class _PyramideGameBoardState extends State<PyramideGameBoard> {
  late List<String> _players;
  final Map<String, int> _sipsTracker = {};
  final Map<String, List<PlayingCard>> _playerHands = {};

  bool _isDistributionPhase = true;
  int _distribPlayerIndex = 0;
  int _distribQuestionStep = 0; // 0: Rouge/Noir, 1: +/-, 2: Int/Ext, 3: Atout

  PlayingCard? _currentDistribCard;
  bool _showingDistribResult = false;

  late List<List<PlayingCard>> _pyramidLevels;
  int _currentLevel = 0;
  int _currentCardIndexInLevel = 0;

  String _actionMessage = "";
  String _subMessage = "";

  final List<String> _suits = ['♠️', '♥️', '♦️', '♣️'];

  @override
  void initState() {
    super.initState();
    _players = List.from(widget.initialPlayers);
    for (var p in _players) {
      _sipsTracker[p] = 0;
      _playerHands[p] = [];
    }
    _initGame();
  }

  void _initGame() {
    final random = Random();

    _pyramidLevels = [];
    for (int level = 0; level < 5; level++) {
      int cardsCount = 5 - level;
      _pyramidLevels.add(
        List.generate(cardsCount, (_) {
          return PlayingCard(
            value: random.nextInt(13) + 2,
            suit: _suits[random.nextInt(4)],
            isFlipped: false,
          );
        }),
      );
    }

    _isDistributionPhase = true;
    _distribPlayerIndex = 0;
    _distribQuestionStep = 0;
    _currentDistribCard = null;
    _showingDistribResult = false;
    _updateDistributionMessage();
  }

  void _updateDistributionMessage() {
    String currentPlayer = _players[_distribPlayerIndex];
    switch (_distribQuestionStep) {
      case 0:
        _actionMessage = "$currentPlayer : Rouge ou Noir ?";
        _subMessage = "Tour 1/4 — Devine la couleur de ta 1ère carte !";
        break;
      case 1:
        _actionMessage = "$currentPlayer : Plus (+) ou Moins (-) ?";
        _subMessage = "Tour 2/4 — Devine la valeur par rapport à ta 1ère carte !";
        break;
      case 2:
        _actionMessage = "$currentPlayer : Intérieur ou Extérieur ?";
        _subMessage = "Tour 3/4 — Se situe-t-elle entre ou en dehors de tes 2 cartes ?";
        break;
      case 3:
        _actionMessage = "$currentPlayer : Quelle Enseigne / Atout ?";
        _subMessage = "Tour 4/4 — Devine le symbole exact (♠️, ♥️, ♦️, ♣️) !";
        break;
    }
  }

  void _answerDistribution(dynamic answer) {
    final random = Random();
    String currentPlayer = _players[_distribPlayerIndex];
    List<PlayingCard> hand = _playerHands[currentPlayer]!;

    PlayingCard newCard = PlayingCard(
      value: random.nextInt(13) + 2,
      suit: _suits[random.nextInt(4)],
      isFlipped: true,
    );

    bool isCorrect = false;
    int sipsPenalty = _distribQuestionStep + 1;

    if (_distribQuestionStep == 0) {
      bool isRed = newCard.isRed;
      isCorrect = (answer == 'ROUGE' && isRed) || (answer == 'NOIR' && !isRed);
    } else if (_distribQuestionStep == 1) {
      int firstVal = hand[0].value;
      isCorrect = (answer == 'PLUS' && newCard.value > firstVal) ||
          (answer == 'MOINS' && newCard.value < firstVal);
    } else if (_distribQuestionStep == 2) {
      int minVal = min(hand[0].value, hand[1].value);
      int maxVal = max(hand[0].value, hand[1].value);
      bool isInside = newCard.value > minVal && newCard.value < maxVal;
      isCorrect = (answer == 'INT' && isInside) || (answer == 'EXT' && !isInside);
    } else if (_distribQuestionStep == 3) {
      isCorrect = (answer == newCard.suit);
    }

    hand.add(newCard);

    setState(() {
      _currentDistribCard = newCard;
      _showingDistribResult = true;

      if (!isCorrect) {
        _sipsTracker[currentPlayer] = (_sipsTracker[currentPlayer] ?? 0) + sipsPenalty;
        _actionMessage = "🚨 PERDU ! Carte : ${newCard.rankText}${newCard.suit}";
        _subMessage = "$currentPlayer boit $sipsPenalty gorgée(s) ! 🍺";
      } else {
        _actionMessage = "🟢 BRAVO ! Carte : ${newCard.rankText}${newCard.suit}";
        _subMessage = "Bonne réponse ! Aucune gorgée.";
      }
    });
  }

  void _nextDistributionPlayer() {
    setState(() {
      _showingDistribResult = false;
      _currentDistribCard = null;

      _distribPlayerIndex++;

      if (_distribPlayerIndex >= _players.length) {
        _distribPlayerIndex = 0;
        _distribQuestionStep++;
      }

      if (_distribQuestionStep >= 4) {
        _isDistributionPhase = false;
        _playerHands.forEach((player, hand) {
          for (var c in hand) {
            c.isFlipped = false;
          }
        });
        _actionMessage = "Touche la première carte pour commencer ! 📐";
        _subMessage = "Étage 1 — Valeur : 1 Gorgée 🍺";
      } else {
        _updateDistributionMessage();
      }
    });
  }

  void _flipPyramidCard(int levelIndex, int cardIndex) {
    if (_currentLevel >= 5) return;

    if (levelIndex != _currentLevel || cardIndex != _currentCardIndexInLevel) {
      return;
    }

    PlayingCard currentCard = _pyramidLevels[levelIndex][cardIndex];
    if (currentCard.isFlipped) return;

    int sipsForThisLevel = levelIndex + 1;

    List<String> matchingPlayers = [];
    _playerHands.forEach((player, hand) {
      if (hand.any((c) => c.value == currentCard.value)) {
        matchingPlayers.add(player);
      }
    });

    String matchInfo = matchingPlayers.isEmpty
        ? "Personne n'a cette carte ! (Bluff autorisé 🤫)"
        : "Possédé par : ${matchingPlayers.join(', ')}";

    setState(() {
      currentCard.isFlipped = true;

      _currentCardIndexInLevel++;
      if (_currentCardIndexInLevel >= _pyramidLevels[_currentLevel].length) {
        _currentCardIndexInLevel = 0;
        _currentLevel++;
      }

      if (_currentLevel >= 5) {
        _actionMessage = "🎉 PYRAMIDE COMPLÉTÉE !";
        _subMessage = "Carte finale : ${currentCard.rankText}${currentCard.suit} ($sipsForThisLevel 🍺) — $matchInfo";
      } else {
        _actionMessage = "🃏 Carte : ${currentCard.rankText}${currentCard.suit} — Étage ${levelIndex + 1} ($sipsForThisLevel 🍺)";
        _subMessage = "$matchInfo — Donne tes gorgées puis touche la carte suivante !";
      }
    });
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF13102B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('📜 Règles de la Pyramide', style: TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "1. Phase Distribution : Répondez aux 4 questions (Rouge/Noir, +/- , Int/Ext, Atout) pour recevoir vos 4 cartes.",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "2. Phase Pyramide : La pyramide est révélée de bas en haut (Étage 1 = 1g, Étage 2 = 2g, ..., Étage 5 = 5g).",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              SizedBox(height: 8),
              Text(
                "3. Si vous possédez la carte révélée (ou souhaitez bluffer), donnez vos gorgées aux autres joueurs !",
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Compris !', style: TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold)),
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
                    Text("${entry.value} 🍺", style: const TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold)),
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

  void _showPlayerHandDialog(String player) {
    List<PlayingCard> hand = _playerHands[player] ?? [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF13102B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text('🎴 Cartes de $player', style: const TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Touche une carte pour la retourner discrètement.",
                    style: TextStyle(color: Colors.white38, fontSize: 11)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: hand.map((card) {
                    return GestureDetector(
                      onTap: () {
                        setDialogState(() {
                          card.isFlipped = !card.isFlipped;
                        });
                      },
                      child: PremiumCardWidget(card: card, width: 52, height: 74),
                    );
                  }).toList(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer', style: TextStyle(color: Colors.white70)),
              )
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B081C),
      appBar: AppBar(
        title: const Text('📐 La Pyramide', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: Color(0xFFA855F7)),
            tooltip: 'Règles du jeu',
            onPressed: _showRulesDialog,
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.3,
            colors: [Color(0xFF2E1065), Color(0xFF0B081C)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            children: [
              Expanded(
                child: _isDistributionPhase
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Center(
                              child: HeroDistributionCardWidget(card: _currentDistribCard),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFA855F7).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFA855F7)),
                            ),
                            child: Text(
                              "Tour ${_distribQuestionStep + 1} / 4 — Carte de ${_players[_distribPlayerIndex]}",
                              style: const TextStyle(
                                color: Color(0xFFA855F7),
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _showingDistribResult
                              ? SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFFA855F7), Color(0xFFEC4899)],
                                      ),
                                    ),
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      ),
                                      onPressed: _nextDistributionPlayer,
                                      child: const Text(
                                        'JOUEUR SUIVANT ⏩',
                                        style: TextStyle(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w900),
                                      ),
                                    ),
                                  ),
                                )
                              : _buildDistributionButtons(),
                        ],
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          double cardWidth = min((constraints.maxWidth - 48) / 5.2, 58.0);
                          double cardHeight = cardWidth * 1.42;

                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (levelIndex) {
                              int actualLevel = 4 - levelIndex;
                              List<PlayingCard> levelCards = _pyramidLevels[actualLevel];

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 32,
                                      child: Text(
                                        "${actualLevel + 1}🍺",
                                        style: const TextStyle(
                                          color: Color(0xFFA855F7),
                                          fontWeight: FontWeight.w900,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: List.generate(levelCards.length, (cardIndex) {
                                        bool isCurrent = actualLevel == _currentLevel &&
                                            cardIndex == _currentCardIndexInLevel;

                                        return Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 3.5),
                                          child: GestureDetector(
                                            onTap: () => _flipPyramidCard(actualLevel, cardIndex),
                                            child: PremiumCardWidget(
                                              card: levelCards[cardIndex],
                                              isCurrent: isCurrent,
                                              width: cardWidth,
                                              height: cardHeight,
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          );
                        },
                      ),
              ),

              Container(
                height: 50,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _players.length,
                  itemBuilder: (context, index) {
                    String player = _players[index];
                    bool isCurrentDistrib = _isDistributionPhase && index == _distribPlayerIndex;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ActionChip(
                        backgroundColor: isCurrentDistrib ? const Color(0xFFA855F7) : const Color(0xFF1E1B4B),
                        side: BorderSide(
                          color: isCurrentDistrib ? Colors.white : const Color(0xFFA855F7).withValues(alpha: 0.5),
                        ),
                        avatar: CircleAvatar(
                          backgroundColor: Colors.transparent,
                          child: Text(
                            player.isNotEmpty ? player[0].toUpperCase() : '?',
                            style: TextStyle(
                              color: isCurrentDistrib ? Colors.white : const Color(0xFFA855F7),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        label: Text(
                          "$player (${_playerHands[player]?.length ?? 0}/4)",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: isCurrentDistrib ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        onPressed: () => _showPlayerHandDialog(player),
                      ),
                    );
                  },
                ),
              ),

              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 70),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF13102B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white12, width: 1.2),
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
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (_subMessage.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        _subMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11.5,
                          height: 1.2,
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
      ),
    );
  }

  Widget _buildDistributionButtons() {
    switch (_distribQuestionStep) {
      case 0:
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _answerDistribution('ROUGE'),
                child: const Text('🔴 ROUGE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  side: const BorderSide(color: Colors.white30),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _answerDistribution('NOIR'),
                child: const Text('⚫ NOIR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        );
      case 1:
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _answerDistribution('PLUS'),
                child: const Text('⬆️ PLUS (+)', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF2A75),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _answerDistribution('MOINS'),
                child: const Text('⬇️ MOINS (-)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        );
      case 2:
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA855F7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _answerDistribution('INT'),
                child: const Text('🎯 INTÉRIEUR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7A00),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _answerDistribution('EXT'),
                child: const Text('🚀 EXTÉRIEUR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        );
      case 3:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _suits.map((suit) {
            return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1B4B),
                side: const BorderSide(color: Color(0xFFA855F7), width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              onPressed: () => _answerDistribution(suit),
              child: Text(suit, style: const TextStyle(fontSize: 22)),
            );
          }).toList(),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}