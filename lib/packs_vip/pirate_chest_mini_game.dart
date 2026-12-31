import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PirateChestMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult;
  const PirateChestMiniGame({super.key, required this.onResult});

  @override
  State<PirateChestMiniGame> createState() => _PirateChestMiniGameState();
}

class _PirateChestMiniGameState extends State<PirateChestMiniGame> {
  final _rng = Random();
  int? _picked;
  int? _trapIndex;

  void _openChest(int index) {
    if (_picked != null) return;
    HapticFeedback.mediumImpact();
    final trap = _rng.nextInt(3);
    final success = index != trap;

    setState(() {
      _picked = index;
      _trapIndex = trap;
    });

    Future.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      if (success) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.vibrate();
      }
      widget.onResult(success);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTrap = _picked != null && _picked == _trapIndex;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Titre flottant directement sur le décor Pirate
          Text(
            _picked == null
                ? 'À L\'ABORDAGE !'
                : (isTrap ? '💀 PIÉGÉ !' : '💰 TRÉSOR !'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _picked == null
                  ? const Color(0xFFFDE047)
                  : (isTrap ? const Color(0xFFF87171) : const Color(0xFF4ADE80)),
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              shadows: const [
                Shadow(color: Colors.black, blurRadius: 16, offset: Offset(0, 3)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _picked == null
                ? 'Choisis un coffre pour lancer le duel'
                : (isTrap
                    ? 'Mauvais coffre ! Tu bois la pénalité.'
                    : 'Bravo ! Place au duel.'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 15,
              fontWeight: FontWeight.w700,
              shadows: const [Shadow(color: Colors.black, blurRadius: 10)],
            ),
          ),
          const SizedBox(height: 32),

          // 3 gros coffres sans boîte noire derrière
          Row(
            children: List.generate(3, (i) {
              final bool isThisPicked = _picked == i;
              final bool isRevealed = _picked != null;
              String emoji = '🧰';
              Color glowColor = const Color(0xFFEAB308);

              if (isRevealed) {
                if (i == _trapIndex) {
                  emoji = '💣';
                  glowColor = const Color(0xFFEF4444);
                } else {
                  emoji = '💎';
                  glowColor = const Color(0xFF22C55E);
                }
              }

              return Expanded(
                child: GestureDetector(
                  onTap: () => _openChest(i),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 220),
                    scale: isThisPicked ? 1.12 : (isRevealed ? 0.9 : 1.0),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.symmetric(vertical: 22),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            glowColor.withValues(alpha: isThisPicked ? 0.45 : 0.22),
                            Colors.black.withValues(alpha: 0.55),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: glowColor.withValues(alpha: isThisPicked ? 1.0 : 0.65),
                          width: isThisPicked ? 2.6 : 1.6,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: glowColor.withValues(alpha: isThisPicked ? 0.55 : 0.25),
                            blurRadius: isThisPicked ? 24 : 12,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 46)),
                          const SizedBox(height: 8),
                          Text(
                            isRevealed
                                ? (i == _trapIndex ? 'PIÈGE' : 'OR')
                                : 'COFFRE ${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: const Text(
              '2 coffres = DUEL   •   1 coffre = PIÈGE',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}