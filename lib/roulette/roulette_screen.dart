import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _WheelSlice {
  final String label;
  final String detail;
  final Color color;
  const _WheelSlice(this.label, this.detail, this.color);
}

class RouletteScreen extends StatefulWidget {
  const RouletteScreen({super.key});

  @override
  State<RouletteScreen> createState() => _RouletteScreenState();
}

class _RouletteScreenState extends State<RouletteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Animation<double>? _animation;
  double _currentAngle = 0.0;
  bool _isSpinning = false;
  _WheelSlice? _result;
  final math.Random _rand = math.Random();

  final List<_WheelSlice> _slices = const [
    _WheelSlice('DONNE 3', 'Distribue 3 gorgées à qui tu veux !', Color(0xFFE11D48)),
    _WheelSlice('BOIS 2', 'Santé ! Tu bois 2 gorgées.', Color(0xFF7C3AED)),
    _WheelSlice('TOUS SAUF TOI', 'Tout le groupe boit 1 gorgée sauf toi !', Color(0xFF0EA5E9)),
    _WheelSlice('DUEL PFC', 'Duel Pierre-Feuille-Ciseaux : le perdant boit 4 gorgées.', Color(0xFFF59E0B)),
    _WheelSlice('NOUVELLE RÈGLE', 'Invente une règle valable jusqu’à la fin de la partie.', Color(0xFF10B981)),
    _WheelSlice('VOISINS', 'Tes voisins de gauche et de droite boivent 2 gorgées.', Color(0xFFEC4899)),
    _WheelSlice('CUL SEC !', 'Courage… cul sec ou 5 grosses gorgées.', Color(0xFFDC2626)),
    _WheelSlice('IMMUNITÉ', 'Tu es immunisé pour le prochain tour !', Color(0xFF14B8A6)),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..addListener(() {
        if (_animation != null) {
          setState(() => _currentAngle = _animation!.value);
        }
      });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        HapticFeedback.heavyImpact();
        _computeResult();
      }
    });
  }

  void _spin() {
    if (_isSpinning) return;
    HapticFeedback.lightImpact();
    setState(() {
      _isSpinning = true;
      _result = null;
    });

    final extraTurns = (5 + _rand.nextInt(4)) * 2 * math.pi;
    final randomOffset = _rand.nextDouble() * 2 * math.pi;
    final target = _currentAngle + extraTurns + randomOffset;

    _animation = Tween<double>(begin: _currentAngle, end: target).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
    );
    _controller
      ..reset()
      ..forward();
  }

  void _computeResult() {
    final sliceAngle = (2 * math.pi) / _slices.length;
    // Le pointeur est en haut (-pi/2)
    final normalized = (2 * math.pi - ((_currentAngle + math.pi / 2) % (2 * math.pi))) % (2 * math.pi);
    final index = (normalized / sliceAngle).floor() % _slices.length;

    setState(() {
      _isSpinning = false;
      _result = _slices[index];
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text('Roulette de la Malédiction',
            style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              // Pointeur en haut
              const Icon(Icons.arrow_drop_down_rounded,
                  color: Color(0xFFFACC15), size: 46),
              // Roue
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: _spin,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Transform.rotate(
                        angle: _currentAngle,
                        child: CustomPaint(
                          painter: _WheelPainter(_slices),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Résultat
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _result != null
                      ? _result!.color.withValues(alpha: 0.2)
                      : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _result != null
                        ? _result!.color
                        : Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _isSpinning
                          ? 'La roue tourne...'
                          : (_result?.label ?? 'Appuie sur la roue pour tourner'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (_result != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _result!.detail,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFACC15),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _isSpinning ? null : _spin,
                  child: Text(
                    _isSpinning ? 'EN COURS...' : 'TOURNER LA ROUE',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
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

class _WheelPainter extends CustomPainter {
  final List<_WheelSlice> slices;
  _WheelPainter(this.slices);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final sliceAngle = (2 * math.pi) / slices.length;

    for (int i = 0; i < slices.length; i++) {
      final startAngle = i * sliceAngle;
      final paint = Paint()
        ..color = slices[i].color
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, startAngle, sliceAngle, true, paint);

      final border = Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawArc(rect, startAngle, sliceAngle, true, border);

      // Texte
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(startAngle + sliceAngle / 2);
      final tp = TextPainter(
        text: TextSpan(
          text: slices[i].label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: radius * 0.65);
      tp.paint(canvas, Offset(radius * 0.32, -tp.height / 2));
      canvas.restore();
    }

    // Centre
    canvas.drawCircle(center, 22, Paint()..color = const Color(0xFF0F172A));
    canvas.drawCircle(
      center,
      22,
      Paint()
        ..color = const Color(0xFFFACC15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) => false;
}