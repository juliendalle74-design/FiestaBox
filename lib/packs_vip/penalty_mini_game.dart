import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PenaltyMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult; // true = BUT !, false = ARRÊTÉ !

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
  int? _chosenZone; // 0: HG, 1: HD, 2: Centre, 3: BG, 4: BD
  int? _keeperZone;
  bool? _isGoal;

  static const String _goalAsset = 'assets/images/packs/but_5_cibles_512.png';

  // Coordonnées Alignment (x, y) calées sur les 5 cibles rouges de l'image
  static const List<Alignment> _targetAlignments = [
    Alignment(-0.52, -0.45), // 0 : Haut gauche
    Alignment(0.52, -0.45),  // 1 : Haut droit
    Alignment(0.0, -0.04),   // 2 : Centre
    Alignment(-0.52, 0.30),  // 3 : Bas gauche
    Alignment(0.52, 0.30),   // 4 : Bas droit
  ];

  void _shoot(int zone) {
    if (_hasShot) return;

    HapticFeedback.mediumImpact();
    // Le gardien plonge sur 1 des 5 cibles au hasard (4 chances sur 5 de marquer)
    final keeper = _random.nextInt(5);
    final goal = zone != keeper;

    setState(() {
      _hasShot = true;
      _chosenZone = zone;
      _keeperZone = keeper;
      _isGoal = goal;
    });

    Future.delayed(const Duration(milliseconds: 1150), () {
      if (!mounted) return;
      if (goal) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.vibrate();
      }
      widget.onResult(goal);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _isGoal == null
                ? '⚽ CHOISIS TA CIBLE !'
                : (_isGoal! ? '🥅 BUUUUUT !' : '🧤 ARRÊTÉ !'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _isGoal == null
                  ? const Color(0xFF4ADE80)
                  : (_isGoal! ? const Color(0xFF4ADE80) : const Color(0xFFF87171)),
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
              shadows: const [
                Shadow(color: Colors.black, blurRadius: 16, offset: Offset(0, 3)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isGoal == null
                ? 'Appuie sur l\'un des 5 anneaux rouges'
                : (_isGoal!
                    ? 'Lucarne ! Place au quiz Football.'
                    : 'Le gardien a sorti ton tir !'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              shadows: const [Shadow(color: Colors.black, blurRadius: 10)],
            ),
          ),
          const SizedBox(height: 20),

          // Le but en grand, sans boîte derrière
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  _goalAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(
                      Icons.sports_soccer,
                      size: 120,
                      color: Colors.white54,
                    ),
                  ),
                ),

                // 5 zones tactiles invisibles sur les anneaux rouges
                for (int i = 0; i < _targetAlignments.length; i++)
                  Align(
                    alignment: _targetAlignments[i],
                    child: GestureDetector(
                      onTap: () => _shoot(i),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _chosenZone == i
                              ? (_isGoal == true
                                  ? const Color(0xFF22C55E).withValues(alpha: 0.35)
                                  : const Color(0xFFEF4444).withValues(alpha: 0.4))
                              : Colors.transparent,
                          border: _chosenZone == i
                              ? Border.all(
                                  color: _isGoal == true
                                      ? const Color(0xFF4ADE80)
                                      : const Color(0xFFF87171),
                                  width: 3,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),

                // Gants du gardien qui plongent sur une des 5 cibles
                if (_hasShot && _keeperZone != null)
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    alignment: _targetAlignments[_keeperZone!],
                    child: const Text('🧤', style: TextStyle(fontSize: 48)),
                  ),

                // Ballon qui file dans la cible choisie
                AnimatedAlign(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutQuart,
                  alignment: _hasShot && _chosenZone != null
                      ? _targetAlignments[_chosenZone!]
                      : const Alignment(0.0, 0.92),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 300),
                    scale: _hasShot ? 0.68 : 1.0,
                    child: const Text('⚽', style: TextStyle(fontSize: 40)),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: const Text(
              '4 cibles = BUT   •   1 cible = ARRÊT',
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