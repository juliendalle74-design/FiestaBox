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
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) widget.onResult(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _applyStamp,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF071F21),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF14B8A6).withValues(alpha: 0.7),
            width: 1.8,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🛂', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF2DD4BF), width: 2),
              ),
              child: Text(
                _stamped ? (_stamp ?? 'VALIDÉ') : 'TAMPONNER LE PASSEPORT',
                style: const TextStyle(
                  color: Color(0xFF5EEAD4),
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _stamped
                  ? 'Bon voyage ! Place à la question.'
                  : 'Appuie pour valider ton escale.',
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