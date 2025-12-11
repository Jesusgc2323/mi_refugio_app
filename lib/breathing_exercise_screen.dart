import 'package:flutter/material.dart';
import 'dart:async'; // Necesario para el temporizador

// CAMBIO 1: Renombramos la clase para que sea más descriptiva.
class BreathingExerciseScreen extends StatefulWidget {
  const BreathingExerciseScreen({super.key});

  @override
  // CAMBIO 2: Actualizamos la referencia al State.
  State<BreathingExerciseScreen> createState() => _BreathingExerciseScreenState();
}

// CAMBIO 3: Renombramos la clase del State.
class _BreathingExerciseScreenState extends State<BreathingExerciseScreen> {
  Timer? _timer;

  bool _isBreathingIn = true;
  String _displayText = 'Inhala...';
  double _circleSize = 100.0;

  @override
  void initState() {
    super.initState();
    _startBreathingCycle();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startBreathingCycle() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _isBreathingIn = !_isBreathingIn;

          if (_isBreathingIn) {
            _displayText = 'Inhala...';
            _circleSize = 250.0;
          } else {
            _displayText = 'Exhala...';
            _circleSize = 100.0;
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guía de Respiración'),
        backgroundColor: Colors.teal,
      ),
      backgroundColor: Colors.blueGrey[900],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              width: _circleSize,
              height: _circleSize,
              duration: const Duration(seconds: 4),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                color: Colors.tealAccent[400],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 50),
            Text(
              _displayText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}