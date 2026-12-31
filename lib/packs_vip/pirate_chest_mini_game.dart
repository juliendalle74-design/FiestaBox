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

  static const String _closedAsset = 'assets/images/packs/chest_closed.png';
  static const String _goldAsset = 'assets/images/packs/chest_gold.png';
  static const String _trapAsset = 'assets/images/packs/chest_trap.png';

  void _openChest(int index) {
    if (_picked != null) return;
    HapticFeedback.mediumImpact();
    final trap = _rng.nextInt(3);
    final success = index != trap;

    setState(() {
      _picked = index;
      _trapIndex = trap;
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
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

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _picked == null
                  ? 'À L\'ABORDAGE !'
                  : (isTrap ? '💀 PIÉGÉ !' : '💰 TRÉSOR !'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _picked == null
                    ? const Color(0xFFFDE047)
                    : (isTrap
                        ? const Color(0xFFF87171)
                        : const Color(0xFF4ADE80)),
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                shadows: const [
                  Shadow(
                    color: Colors.black,
                    blurRadius: 16,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _picked == null
                  ? 'Choisis un coffre pour lancer le duel'
                  : (isTrap
                      ? 'Mauvais coffre ! Tu bois la pénalité.'
                      : 'Bravo ! Place au duel.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                shadows: const [Shadow(color: Colors.black, blurRadius: 10)],
              ),
            ),
            const SizedBox(height: 18),

            // 3 gros coffres seuls, en vertical, sans fond ni label
            Column(
              children: List.generate(3, (i) {
                final bool isThisPicked = _picked == i;
                final bool isRevealed = _picked != null;
                final bool isThisTrap = i == _trapIndex;

                String asset = _closedAsset;
                Color glowColor = const Color(0xFFEAB308);

                if (isRevealed) {
                  if (isThisTrap) {
                    asset = _trapAsset;
                    glowColor = const Color(0xFFEF4444);
                  } else {
                    asset = _goldAsset;
                    glowColor = const Color(0xFF22C55E);
                  }
                }

                return GestureDetector(
                  onTap: () => _openChest(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutBack,
                    scale: isThisPicked ? 1.12 : (isRevealed ? 0.9 : 1.0),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: SizedBox(
                        height: 145,
                        width: 175,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Image.asset(
                            asset,
                            key: ValueKey(asset + i.toString()),
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.inventory_2_rounded,
                              size: 86,
                              color: glowColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 14),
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
      ),
    );
  }
}