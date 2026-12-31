import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class VoyagePassportMiniGame extends StatefulWidget {
  final ValueChanged<bool> onResult;
  const VoyagePassportMiniGame({super.key, required this.onResult});

  @override
  State<VoyagePassportMiniGame> createState() => _VoyagePassportMiniGameState();
}

class _VoyagePassportMiniGameState extends State<VoyagePassportMiniGame> {
  final _rng = Random();
  static const _stamps = [
    '✈️ EMBARQUEMENT',
    '🛂 CONTRÔLE DOUANE',
    '🥂 SURCLASSEMENT',
    '⏱️ VOL RETARDÉ',
  ];
  bool _stamped = false;
  String? _stamp;

  void _applyStamp() {
    if (_stamped) return;
    HapticFeedback.heavyImpact();
    setState(() {
      _stamped = true;
      _stamp = _stamps[_rng.nextInt(_stamps.length)];
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) widget.onResult(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _applyStamp,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _stamped ? 'ESCALE VALIDÉE !' : 'TAMPONNE TON PASSEPORT !',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _stamped
                  ? const Color(0xFF5EEAD4)
                  : const Color(0xFF14B8A6),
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
            scale: _stamped ? 1.15 : 1.0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: AnimatedRotation(
              turns: _stamped ? -0.04 : 0.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: const Text('🛂', style: TextStyle(fontSize: 155)),
            ),
          ),
          const SizedBox(height: 24),
          if (_stamped && _stamp != null)
            Transform.rotate(
              angle: -0.08,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2DD4BF), width: 2.5),
                ),
                child: Text(
                  _stamp!,
                  style: const TextStyle(
                    color: Color(0xFF5EEAD4),
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              _stamped
                  ? 'Bon voyage ! Place à la question...'
                  : 'Appuie sur le passeport pour valider ton escale',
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