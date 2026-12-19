import 'dart:math';
import 'package:flutter/material.dart';
import '../fiesta_feedback.dart';

class _PlayingCard {
  final int value; // 2 à 14 (11=V, 12=D, 13=R, 14=A)
  final String suit; // ♠ ♥ ♦ ♣

  const _PlayingCard(this.value, this.suit);

  bool get isRed => suit == '♥' || suit == '♦';

  String get label {
    switch (value) {
      case 11:
        return 'V';
      case 12:
        return 'D';
      case 13:
        return 'R';
      case 14:
        return 'A';
      default:
        return '$value';
    }
  }
}

class DealerScreen extends StatefulWidget {
  const DealerScreen({super.key});

  @override
  State<DealerScreen> createState() => _DealerScreenState();
}

class _DealerScreenState extends State<DealerScreen> {
  final Random _random = Random();
  List<_PlayingCard> _deck = [];
  _PlayingCard? _currentCard;

  int _attempt = 1; // 1 ou 2
  int? _firstGuess;
  String? _hint; // "PLUS !" ou "MOINS !"
  String _statusMessage = 'Choisis une carte pour le 1er essai.';
  bool _roundOver = false;
  bool _cardRevealed = false;
  int _dealerStreak = 0; // 3 échecs de suite = changement de Dealer

  @override
  void initState() {
    super.initState();
    _initDeck();
    _drawNextCard();
  }

  void _initDeck() {
    const suits = ['♠', '♥', '♦', '♣'];
    _deck = [
      for (final suit in suits)
        for (int v = 2; v <= 14; v++) _PlayingCard(v, suit),
    ]..shuffle(_random);
  }

  void _drawNextCard() {
    if (_deck.isEmpty) _initDeck();
    setState(() {
      _currentCard = _deck.removeLast();
      _attempt = 1;
      _firstGuess = null;
      _hint = null;
      _roundOver = false;
      _cardRevealed = false;
      _statusMessage = '1er essai : devine la valeur de la carte !';
    });
  }

  void _makeGuess(int guess) {
    if (_roundOver || _currentCard == null) return;
    final target = _currentCard!.value;

    if (guess == target) {
      FiestaFeedback.vibrateMedium();
      final sips = _attempt == 1 ? 5 : 3;
      setState(() {
        _cardRevealed = true;
        _roundOver = true;
        _dealerStreak = 0;
        _hint = 'TROUVÉ !';
        _statusMessage = 'Bravo ! Le Dealer boit $sips gorgées 🎉';
      });
      return;
    }

    if (_attempt == 1) {
      FiestaFeedback.vibrateLight();
      setState(() {
        _firstGuess = guess;
        _attempt = 2;
        _hint = guess < target ? 'C’EST PLUS ! ⬆️' : 'C’EST MOINS ! ⬇️';
        _statusMessage = '2e essai : tente de trouver la bonne carte !';
      });
    } else {
      FiestaFeedback.vibrateError();
      final diff = (guess - target).abs();
      final nextStreak = _dealerStreak + 1;
      setState(() {
        _cardRevealed = true;
        _roundOver = true;
        _dealerStreak = nextStreak >= 3 ? 0 : nextStreak;
        _hint = 'RATÉ !';
        _statusMessage = nextStreak >= 3
            ? 'Tu bois $diff gorgée(s) ! Et 3 défaites : le Dealer change 🔄'
            : 'Raté ! Tu bois $diff gorgée(s) 🍻';
      });
    }
  }

  String _valueLabel(int v) {
    switch (v) {
      case 11:
        return 'V';
      case 12:
        return 'D';
      case 13:
        return 'R';
      case 14:
        return 'A';
      default:
        return '$v';
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFFF59E0B);
    const bg = Color(0xFF0F172A);
    const surface = Color(0xFF1E293B);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Le Dealer', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: primary.withValues(alpha: 0.5)),
                ),
                child: Text(
                  'Échecs : $_dealerStreak/3',
                  style: const TextStyle(color: primary, fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              // CARTE DU DEALER
              Container(
                width: 140,
                height: 196,
                decoration: BoxDecoration(
                  color: _cardRevealed ? Colors.white : surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _cardRevealed
                        ? primary
                        : Colors.white.withValues(alpha: 0.18),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: _cardRevealed && _currentCard != null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentCard!.label,
                              style: TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.w900,
                                color: _currentCard!.isRed ? Colors.red.shade700 : Colors.black87,
                              ),
                            ),
                            Text(
                              _currentCard!.suit,
                              style: TextStyle(
                                fontSize: 40,
                                color: _currentCard!.isRed ? Colors.red.shade700 : Colors.black87,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🃏', style: TextStyle(fontSize: 52)),
                            const SizedBox(height: 8),
                            Text(
                              'Essai $_attempt / 2',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 18),

              // INDICE (PLUS / MOINS / TROUVÉ / RATÉ)
              if (_hint != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primary),
                  ),
                  child: Text(
                    _hint!,
                    style: const TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
                ),

              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),

              // GRILLE DE CHOIX (2 à As)
              Expanded(
                child: GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: 13,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.25,
                  ),
                  itemBuilder: (context, index) {
                    final value = index + 2;
                    final isFirst = _firstGuess == value;
                    final disabled = _roundOver || isFirst;

                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isFirst
                            ? Colors.white.withValues(alpha: 0.08)
                            : surface,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.white.withValues(alpha: 0.06),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isFirst
                                ? Colors.white24
                                : primary.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      onPressed: disabled ? null : () => _makeGuess(value),
                      child: Text(
                        _valueLabel(value),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),
              if (_roundOver)
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _drawNextCard,
                    child: const Text(
                      'CARTE SUIVANTE',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.8),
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