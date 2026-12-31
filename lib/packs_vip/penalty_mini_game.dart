import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PenaltyMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult; // true = BUT !, false = ARRÊTÉ

  const PenaltyMiniGame({
    super.key,
    required this.onResult,
  });

  @override
  State<PenaltyMiniGame> createState() => _PenaltyMiniGameState();
}

class _PenaltyMiniGameState extends State<PenaltyMiniGame> {
  final _random = Random();
  bool _hasShot = false;
  int? _chosenZone; // 0 = gauche, 1 = centre, 2 = droite
  int? _keeperZone;
  bool? _isGoal;

  void _shoot(int zone) {
    if (_hasShot) return;

    HapticFeedback.mediumImpact();
    final keeper = _random.nextInt(3);
    final goal = zone != keeper;

    setState(() {
      _hasShot = true;
      _chosenZone = zone;
      _keeperZone = keeper;
      _isGoal = goal;
    });

    Future.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      if (goal) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.vibrate();
      }
      widget.onResult(goal);
    });
  }

  double _zoneToAlignmentX(int? zone) {
    switch (zone) {
      case 0:
        return -0.72;
      case 2:
        return 0.72;
      case 1:
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF071F12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF22C55E).withValues(alpha: 0.6),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _isGoal == null
                ? '⚽ CHOISIS OÙ TIRER !'
                : (_isGoal! ? '🥅 BUUUUUT !' : '🧤 ARRÊTÉ !'),
            style: TextStyle(
              color: _isGoal == null
                  ? Colors.white
                  : (_isGoal! ? const Color(0xFF4ADE80) : const Color(0xFFF87171)),
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 16),

          // Zone du but
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF14532D),
                borderRadius: BorderRadius.circular(14),
                border: const Border(
                  top: BorderSide(color: Colors.white, width: 6),
                  left: BorderSide(color: Colors.white, width: 6),
                  right: BorderSide(color: Colors.white, width: 6),
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _NetPainter()),
                  ),
                  Row(
                    children: List.generate(3, (index) {
                      final isSelected = _chosenZone == index;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _shoot(index),
                          child: Container(
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (_isGoal == true
                                      ? Colors.green.withValues(alpha: 0.25)
                                      : Colors.red.withValues(alpha: 0.25))
                                  : Colors.white.withValues(alpha: _hasShot ? 0.0 : 0.06),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: _hasShot ? 0.0 : 0.2),
                              ),
                            ),
                            child: Center(
                              child: !_hasShot
                                  ? const Icon(
                                      Icons.my_location_rounded,
                                      color: Colors.white54,
                                      size: 28,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment(_zoneToAlignmentX(_keeperZone), 0.35),
                    child: const Text('🧤', style: TextStyle(fontSize: 44)),
                  ),
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutQuart,
                    alignment: _hasShot
                        ? Alignment(_zoneToAlignmentX(_chosenZone), -0.15)
                        : const Alignment(0.0, 0.95),
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 320),
                      scale: _hasShot ? 0.72 : 1.0,
                      child: const Text('⚽', style: TextStyle(fontSize: 34)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          Text(
            _isGoal == null
                ? 'Appuie à gauche, au centre ou à droite.'
                : (_isGoal!
                    ? 'Le gardien a plongé du mauvais côté : place au défi !'
                    : 'Le gardien l’a stoppé ! Tu prends le gage.'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _NetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..strokeWidth = 1;

    const step = 20.0;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}