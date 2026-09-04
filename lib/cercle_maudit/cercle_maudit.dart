import 'package:flutter/material.dart';

// STRUCTURE DE LA CARTE
class CercleCard {
  final String suit;
  final String value;
  bool isPicked;

  CercleCard({required this.suit, required this.value, this.isPicked = false});
}

class CercleMauditScreen extends StatefulWidget {
  const CercleMauditScreen({super.key});

  @override
  State<CercleMauditScreen> createState() => _CercleMauditScreenState();
}

class _CercleMauditScreenState extends State<CercleMauditScreen> {
  late List<CercleCard> _cards;
  CercleCard? _currentCard;
  String _ruleTitle = "Bienvenue dans le Cercle Maudit !";
  String _ruleDescription = "Touches une carte dans le cercle pour lancer la partie et découvrir ta sentence.";
  int _kingsCount = 0;

  @override
  void initState() {
    super.initState();
    _setupDeck();
  }

  void _setupDeck() {
    List<String> suits = ['♠️', '♥️', '♣️', '♦️'];
    List<String> values = ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'V', 'D', 'R'];
    _cards = [];

    for (var suit in suits) {
      for (var value in values) {
        _cards.add(CercleCard(suit: suit, value: value));
      }
    }
    _cards.shuffle();
    _currentCard = null;
    _kingsCount = 0;
    _ruleTitle = "Cercle reformé !";
    _ruleDescription = "Sélectionne une carte pour démarrer.";
  }

  void _pickCard(CercleCard card) {
    if (card.isPicked) return;
    setState(() {
      card.isPicked = true;
      _currentCard = card;
      _evaluateRule(card.value);
    });
  }

  void _evaluateRule(String value) {
    switch (value) {
      case 'A':
        _ruleTitle = "👑 L'AS : DISTRIBUTION";
        _ruleDescription = "Tu as le pouvoir ! Distribue 3 gorgées au(x) joueur(s) de ton choix.";
        break;
      case '2':
        _ruleTitle = "🍺 LE 2 : POUR TOI";
        _ruleDescription = "Pas de chance, la sentence est directe : tu bois 2 gorgées !";
        break;
      case '3':
        _ruleTitle = "🍺 LE 3 : POUR TOI";
        _ruleDescription = "Ça grimpe... tu bois 3 gorgées !";
        break;
      case '4':
        _ruleTitle = "🍺 LE 4 : POUR TOI";
        _ruleDescription = "Aïe... tu bois 4 gorgées !";
        break;
      case '5':
        _ruleTitle = "🍺 LE 5 : POUR TOI";
        _ruleDescription = "Le compte est bon : tu bois 5 gorgées !";
        break;
      case '6':
        _ruleTitle = "👍 LE 6 : LE POUCE";
        _ruleDescription = "À partir de maintenant et quand tu veux, pose discrètement ton pouce sur la table. Le dernier à t'imiter boit 2 gorgées !";
        break;
      case '7':
        _ruleTitle = "🎯 LE 7 : LE BIZKIT";
        _ruleDescription = "Jeu du 7 autour de la table ! Comptez chacun votre tour (1, 2, 3...). Interdit de prononcer le chiffre 7 ou un de ses multiples (ex: 14), remplacez-le par 'Bizkit'. Le premier qui se trompe boit !";
        break;
      case '8':
        _ruleTitle = "🧠 LE 8 : LE THÈME";
        _ruleDescription = "Choisis un thème (ex: Marques de bière, Animaux...). Tour de table, le premier qui répète ou sèche boit 2 gorgées !";
        break;
      case '9':
        _ruleTitle = "🎶 LE 9 : LA RIME";
        _ruleDescription = "Dis un mot à haute voix. Tour de table rapide, tout le monde doit trouver un mot qui rime avec. Le premier qui bugge boit !";
        break;
      case '10':
        _ruleTitle = "🤫 LE 10 : JE N'AI JAMAIS";
        _ruleDescription = "Fais une confession commençant par 'Je n'ai jamais...'. Tous les joueurs autour de la table qui l'ont déjà fait doivent boire 1 gorgée !";
        break;
      case 'V':
        _ruleTitle = "📜 LE VALET : LA RÈGLE";
        _ruleDescription = "Deviens le maître du jeu ! Invente une règle loufoque valable jusqu'à la fin de la partie (ex: Interdit de dire des prénoms, obligation de boire de la main gauche). Quiconque l'enfreint boit !";
        break;
      case 'D':
        _ruleTitle = "🧳 LA DAME : DANS MA VALISE";
        _ruleDescription = "Jeu de mémoire ! Tu commences : 'Dans ma valise, il y a [objet]'. Le joueur suivant répète et ajoute un objet. Le premier qui oublie la liste boit 2 gorgées !";
        break;
      case 'R':
        _kingsCount++;
        _ruleTitle = "👑 LE ROI : LE VERRE CENTRAL ($_kingsCount/4)";
        if (_kingsCount < 4) {
          _ruleDescription = "Verse un fond de ton propre verre dans le verre placé au centre de la table. Tu es sauf pour cette fois...";
        } else {
          _ruleDescription = "💥 C'EST LE QUATRIÈME ROI ! Fin de la rigolade, tu dois boire d'une traite l'intégralité du verre central ! Santé 🍻";
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    List<CercleCard> activeCards = _cards.where((c) => !c.isPicked).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF090717),
      appBar: AppBar(
        title: const Text('🔮 Le Cercle Maudit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFFB800)),
            onPressed: _setupDeck,
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white54),
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // BARRE INDICATRICE DE ROIS
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF8B5CF6), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "VERRE DU ROI CENTRAL",
                    style: TextStyle(color: Color(0xFF8B5CF6), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1),
                  ),
                  Text(
                    "👑 $_kingsCount / 4 Rois",
                    style: TextStyle(
                      color: _kingsCount == 4 ? const Color(0xFFFF2A75) : const Color(0xFFFFB800),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // REGLE COURANTE
            Expanded(
              flex: 45,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF13102B),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5), width: 1.5),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF8B5CF6).withValues(alpha: 0.15), blurRadius: 20)
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_currentCard != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00F0FF).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "Carte : ${_currentCard!.value}${_currentCard!.suit}",
                            style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 16, fontWeight: FontWeight.w900),
                          ),
                        ),
                      Text(
                        _ruleTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFFFB800), fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _ruleDescription,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ZONE DU CERCLE / GRILLE DE CARTES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "CARTES DANS L'ANNEAU",
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5),
                ),
                Text(
                  "${activeCards.length} restantes",
                  style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Expanded(
              flex: 55,
              child: activeCards.isEmpty
                  ? Center(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFB800),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _setupDeck,
                        child: const Text("MÉLANGER UN NOUVEAU PAQUET 🔄", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    )
                  : GridView.builder(
                      itemCount: activeCards.length,
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.7,
                      ),
                      itemBuilder: (context, index) {
                        var card = activeCards[index];
                        return GestureDetector(
                          onTap: () => _pickCard(card),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF13102B),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.6), width: 1),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFF8B5CF6).withValues(alpha: 0.2), blurRadius: 4)
                              ],
                            ),
                            child: const Center(
                              child: Text("🔮", style: TextStyle(fontSize: 14)),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}