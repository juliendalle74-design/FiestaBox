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
    final isDanger = _rng.nextBool();
    setState(() {
      _scanned = true;
      _danger = isDanger;
    });
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) widget.onResult(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _scan,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1C0C0C),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFEF4444).withValues(alpha: 0.7),
            width: 1.8,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _scanned ? (_danger ? '🧟' : '🩺') : '📡',
              style: const TextStyle(fontSize: 66),
            ),
            const SizedBox(height: 10),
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
                    : Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _scanned
                  ? 'La bombe va s’allumer : tiens-toi prêt !'
                  : 'Appuie pour vérifier si la zone est infestée.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}