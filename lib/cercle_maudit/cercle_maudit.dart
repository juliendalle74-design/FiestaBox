import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../season_theme.dart';

// ==========================================
// 0. UTILITAIRE THÈME DE SAISON
// ==========================================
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
// 1. MODÈLE DE CARTE
// ==========================================
class CercleCard {
  final String suit;
  final String value;
  bool isPicked;

  CercleCard({required this.suit, required this.value, this.isPicked = false});
}

// ==========================================
// 2. ÉCRAN PRINCIPAL DU CERCLE MAUDIT (3D)
// ==========================================
class CercleMauditScreen extends StatefulWidget {
  const CercleMauditScreen({super.key});

  @override
  State<CercleMauditScreen> createState() => _CercleMauditScreenState();
}

class _CercleMauditScreenState extends State<CercleMauditScreen> {
  SeasonConfig _season = SeasonManager.getCurrentSeason();
  late List<CercleCard> _cards;
  CercleCard? _currentCard;
  String _ruleTitle = "Le Cercle Maudit";
  String _ruleDescription = "Touche une carte dans l'anneau pour découvrir ta sentence !";
  int _kingsCount = 0;

  @override
  void initState() {
    super.initState();
    _initSeason();
    _setupDeck();
  }

  Future<void> _initSeason() async {
    final season = await _loadCurrentSeason();
    if (!mounted) return;
    setState(() => _season = season);
  }

  void _setupDeck() {
    const List<String> suits = ['♠️', '♥️', '♣️', '♦️'];
    const List<String> values = ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'V', 'D', 'R'];
    _cards = [];

    for (var suit in suits) {
      for (var value in values) {
        _cards.add(CercleCard(suit: suit, value: value));
      }
    }
    _cards.shuffle();
    setState(() {
      _currentCard = null;
      _kingsCount = 0;
      _ruleTitle = "Cercle reformé !";
      _ruleDescription = "Touche une carte dans l'anneau pour démarrer.";
    });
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
        _ruleDescription = "Quand tu veux, pose discrètement ton pouce sur la table. Le dernier à t'imiter boit 2 gorgées !";
        break;
      case '7':
        _ruleTitle = "🎯 LE 7 : LE BIZKIT";
        _ruleDescription = "Comptez chacun votre tour (1, 2, 3...). Interdit de dire 7 ou un multiple (ex: 14), remplacez par 'Bizkit' !";
        break;
      case '8':
        _ruleTitle = "🧠 LE 8 : LE THÈME";
        _ruleDescription = "Choisis un thème (ex: Marques de bière, Animaux...). Le premier qui répète ou sèche boit 2 gorgées !";
        break;
      case '9':
        _ruleTitle = "🎶 LE 9 : LA RIME";
        _ruleDescription = "Dis un mot à haute voix. Chacun doit trouver un mot qui rime. Le premier qui bugge boit !";
        break;
      case '10':
        _ruleTitle = "🤫 LE 10 : JE N'AI JAMAIS";
        _ruleDescription = "Fais une confession commençant par 'Je n'ai jamais...'. Ceux qui l'ont déjà fait boivent 1 gorgée !";
        break;
      case 'V':
        _ruleTitle = "📜 LE VALET : LA RÈGLE";
        _ruleDescription = "Invente une règle valable jusqu'à la fin de la partie (ex: boire de la main gauche). Quiconque l'enfreint boit !";
        break;
      case 'D':
        _ruleTitle = "🧳 LA DAME : DANS MA VALISE";
        _ruleDescription = "'Dans ma valise, il y a [objet]'. Le suivant répète et ajoute un objet. Le premier qui oublie boit 2 gorgées !";
        break;
      case 'R':
        _kingsCount++;
        _ruleTitle = "👑 LE ROI : VERRE CENTRAL ($_kingsCount/4)";
        if (_kingsCount < 4) {
          _ruleDescription = "Verse un fond de ton verre dans le verre central. Tu es sauf pour cette fois...";
        } else {
          _ruleDescription = "💥 4e ROI ! Fin de la rigolade, tu bois l'intégralité du verre central d'une traite ! Santé 🍻";
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _season;
    final List<CercleCard> activeCards = _cards.where((c) => !c.isPicked).toList();
    final bool isFourthKing = _kingsCount == 4;
    final Color accent = isFourthKing ? const Color(0xFFFF2A75) : s.primary;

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
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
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
                              '🔮 Le Cercle Maudit',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '👑 $_kingsCount / 4 ROIS  •  ${activeCards.length} RESTANTES',
                              style: TextStyle(
                                color: isFourthKing ? const Color(0xFFFF2A75) : const Color(0xFFFFB800),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFFB800)),
                        tooltip: 'Mélanger',
                        onPressed: _setupDeck,
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white70),
                        onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                      ),
                    ],
                  ),

                  // RÈGLE COURANTE EN GROS, CENTRÉE, SANS CARTE
                  Expanded(
                    flex: 42,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_currentCard != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: accent, width: 1.6),
                                ),
                                child: Text(
                                  '${_currentCard!.value} ${_currentCard!.suit}',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            Text(
                              _ruleTitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFFFB800),
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                shadows: [
                                  Shadow(color: Colors.black, blurRadius: 14),
                                  Shadow(color: Color(0xFFFFB800), blurRadius: 8),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _ruleDescription,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                height: 1.38,
                                shadows: [Shadow(color: Colors.black, blurRadius: 12)],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // GRILLE DES CARTES EN 3D
                  Expanded(
                    flex: 58,
                    child: activeCards.isEmpty
                        ? Center(
                            child: _CercleButton3D(
                              label: 'MÉLANGER UN NOUVEAU PAQUET 🔄',
                              color: const Color(0xFFFFB800),
                              textColor: Colors.black,
                              onTap: _setupDeck,
                            ),
                          )
                        : GridView.builder(
                            itemCount: activeCards.length,
                            physics: const BouncingScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 0.72,
                            ),
                            itemBuilder: (context, index) {
                              final card = activeCards[index];
                              return GestureDetector(
                                onTap: () => _pickCard(card),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      top: 3,
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: s.primary.withValues(alpha: 0.4),
                                          borderRadius: BorderRadius.circular(9),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      right: 0,
                                      bottom: 3,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [s.surface, const Color(0xFF0A0818)],
                                          ),
                                          borderRadius: BorderRadius.circular(9),
                                          border: Border.all(
                                            color: s.primary.withValues(alpha: 0.75),
                                            width: 1.2,
                                          ),
                                        ),
                                        child: const Center(
                                          child: Text('🔮', style: TextStyle(fontSize: 15)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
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
}

// ==========================================
// BOUTON 3D STYLE FIESTABOX
// ==========================================
class _CercleButton3D extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _CercleButton3D({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<_CercleButton3D> createState() => _CercleButton3DState();
}

class _CercleButton3DState extends State<_CercleButton3D> {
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