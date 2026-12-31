import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ApocalypseRadarMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult;
  const ApocalypseRadarMiniGame({super.key, required this.onResult});

  @override
  State<ApocalypseRadarMiniGame> createState() =>
      _ApocalypseRadarMiniGameState();
}

class _ApocalypseRadarMiniGameState extends State<ApocalypseRadarMiniGame> {
  final _rng = Random();
  bool _scanned = false;
  bool _danger = false;

  void _scan() {
    if (_scanned) return;
    HapticFeedback.heavyImpact();
    // 20% de chance de tomber sur une horde (perdu = boit direct)
    final isDanger = _rng.nextDouble() < 0.20;
    setState(() {
      _scanned = true;
      _danger = isDanger;
    });
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) widget.onResult(!_danger);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _scan,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _scanned
                ? (_danger ? 'ALERTE : HORDE DÉTECTÉE !' : 'ZONE SÛRE !')
                : 'SCANNER LA ZONE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _scanned
                  ? (_danger
                      ? const Color(0xFFF87171)
                      : const Color(0xFF4ADE80))
                  : const Color(0xFFEF4444),
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
              shadows: const [
                Shadow(color: Colors.black, blurRadius: 16, offset: Offset(0, 3)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AnimatedScale(
            scale: _scanned ? 1.15 : 1.0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: Text(
              _scanned ? (_danger ? '🧟' : '🩺') : '📡',
              style: const TextStyle(fontSize: 150),
            ),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              _scanned
                  ? (_danger
                      ? 'Mordu ! Tu bois la pénalité direct 💥'
                      : 'La bombe va s’allumer : tiens-toi prêt !')
                  : 'Appuie sur le radar pour vérifier la zone',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}