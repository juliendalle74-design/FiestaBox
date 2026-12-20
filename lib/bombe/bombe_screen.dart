import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BombeScreen extends StatefulWidget {
  const BombeScreen({super.key});

  @override
  State<BombeScreen> createState() => _BombeScreenState();
}

class _BombeScreenState extends State<BombeScreen> {
  final Random _rand = Random();
  Timer? _tickTimer;
  Timer? _explodeTimer;

  bool _isRunning = false;
  bool _exploded = false;
  bool _pulse = false;
  int _remainingSeconds = 0;
  String _currentTheme = '';

  final List<String> _themes = const [
    'Marques de voitures',
    'Trucs dans une salle de bain',
    'Prénoms qui commencent par M',
    'Pays d’Europe',
    'Choses qu’on fait en soirée',
    'Marques de fast-food',
    'Objets qu’on met dans sa poche',
    'Sports olympiques',
    'Films cultes français',
    'Trucs qu’on trouve dans un frigo',
    'Chanteurs / rappeurs francophones',
    'Villes de France',
    'Animaux dangereux',
    'Boissons de bar',
    'Trucs qu’on fait sous la douche',
    'Raisons d’arriver en retard',
  ];

  void _startBomb() {
    _cancelTimers();
    final theme = _themes[_rand.nextInt(_themes.length)];
    final durationSec = 8 + _rand.nextInt(18); // Entre 8 et 25 secondes

    setState(() {
      _currentTheme = theme;
      _remainingSeconds = durationSec;
      _isRunning = true;
      _exploded = false;
      _pulse = false;
    });

    _explodeTimer = Timer(Duration(seconds: durationSec), () {
      _cancelTimers();
      HapticFeedback.heavyImpact();
      if (mounted) {
        setState(() {
          _isRunning = false;
          _exploded = true;
          _remainingSeconds = 0;
        });
      }
    });

    _scheduleTick();
  }

  void _scheduleTick() {
    if (!_isRunning) return;
    final delayMs = _remainingSeconds <= 4
        ? 250
        : _remainingSeconds <= 8
            ? 450
            : 800;

    _tickTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted || !_isRunning) return;
      HapticFeedback.selectionClick();
      setState(() => _pulse = !_pulse);
      _scheduleTick();
    });

    // Décrémente grossièrement pour accélérer les vibrations
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _isRunning && _remainingSeconds > 0) {
        _remainingSeconds--;
      }
    });
  }

  void _cancelTimers() {
    _tickTimer?.cancel();
    _explodeTimer?.cancel();
    _tickTimer = null;
    _explodeTimer = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _exploded
        ? const Color(0xFF7F1D1D)
        : _isRunning
            ? (_pulse ? const Color(0xFF450A0A) : const Color(0xFF1E1B4B))
            : const Color(0xFF0F172A);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('La Bombe',
            style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // Bombe animée
              AnimatedScale(
                scale: _isRunning && _pulse ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 180),
                child: Text(
                  _exploded ? '💥' : '💣',
                  style: const TextStyle(fontSize: 120),
                ),
              ),
              const SizedBox(height: 24),
              if (!_isRunning && !_exploded) ...[
                const Text(
                  'Prêts à passer le téléphone ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Un thème s’affiche. Donne une réponse puis passe vite le téléphone avant que la bombe n’explose !',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 15,
                  ),
                ),
              ],
              if (_isRunning) ...[
                Text(
                  'THÈME',
                  style: TextStyle(
                    color: const Color(0xFFFACC15).withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFFACC15).withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    _currentTheme,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'TIC... TAC... PASSE LE TÉLÉPHONE !',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ],
              if (_exploded) ...[
                const Text(
                  'BOUM !',
                  style: TextStyle(
                    color: Color(0xFFFACC15),
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Celui qui tient le téléphone boit 4 gorgées !',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFACC15),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _isRunning ? null : _startBomb,
                  child: Text(
                    _exploded
                        ? 'NOUVELLE BOMBE'
                        : (_isRunning ? 'EN COURS...' : 'LANCER LA BOMBE'),
                    style: const TextStyle(
                      fontSize: 15.5,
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