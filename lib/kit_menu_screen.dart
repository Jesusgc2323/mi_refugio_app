import 'package:flutter/material.dart';
import 'breathing_exercise_screen.dart'; // Importamos la pantalla del ejercicio
import 'relaxing_sounds_screen.dart'; // Importamos la nueva pantalla de sonidos

class KitMenuScreen extends StatelessWidget {
  const KitMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kit de Herramientas de Calma'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Opción para la Guía de Respiración
            _MenuOptionCard(
              title: 'Guía de Respiración',
              subtitle: 'Un ejercicio para calmar la mente y el cuerpo.',
              icon: Icons.self_improvement,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BreathingExerciseScreen()),
                );
              },
            ),
            const SizedBox(height: 12), // Un espacio entre las tarjetas
            // Opción para los Sonidos Relajantes
            _MenuOptionCard(
              title: 'Sonidos Relajantes',
              subtitle: 'Escucha sonidos ambientales para enfocarte o relajarte.',
              icon: Icons.music_note,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RelaxingSoundsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Widget de ayuda reutilizable para crear las tarjetas del menú.
class _MenuOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(icon, color: Colors.teal, size: 40),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
