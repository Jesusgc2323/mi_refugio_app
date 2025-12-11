import 'package:flutter/material.dart';
import 'main.dart';

class LugarCard extends StatelessWidget {
  final Lugar lugar;
  const LugarCard({super.key, required this.lugar});

  @override
  Widget build(BuildContext context) {
    return Card(
      // --- Estilo AESTHETIC aplicado directamente aquí ---
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0, // Sin sombra para un look moderno y plano
      color: Colors.white, // Fondo blanco limpio
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16), // Bordes muy redondeados
        side: BorderSide(color: Colors.grey.shade200, width: 1), // Un borde sutil gris
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nombre del Lugar
            Text(
              lugar.nombre,
              style: const TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.w700, // Un poco más grueso
                color: Colors.black87
              ),
            ),
            const SizedBox(height: 8),
            
            // Último Comentario (o mensaje si no hay)
            if (lugar.comentarios.isNotEmpty)
              Text(
                '"${lugar.comentarios.last}"', 
                style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic, fontSize: 14),
                maxLines: 2, // Limitamos a 2 líneas para que no se haga enorme
                overflow: TextOverflow.ellipsis,
              ),
            if (lugar.comentarios.isEmpty)
              Text(
                'No hay comentarios.', 
                style: TextStyle(color: Colors.grey[400], fontStyle: FontStyle.italic, fontSize: 14)
              ),
              
            const Divider(height: 24, thickness: 1, color: Color(0xFFEEEEEE)),
            
            // Fila de Iconos con Promedios
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _InfoIcono(
                  icono: Icons.volume_up_outlined, // Iconos outline son más elegantes
                  texto: 'Ruido',
                  nivel: lugar.averageRuido,
                ),
                _InfoIcono(
                  icono: Icons.lightbulb_outline,
                  texto: 'Luces',
                  nivel: lugar.averageLuces,
                ),
                _InfoIcono(
                  icono: Icons.people_outline,
                  texto: 'Gente',
                  nivel: lugar.averageGente,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// Widget auxiliar para los iconos de información
class _InfoIcono extends StatelessWidget {
  final IconData icono;
  final String texto;
  final double nivel;

  const _InfoIcono({
    required this.icono,
    required this.texto,
    required this.nivel,
  });

  Color _getColorForLevel(double nivel) {
    final roundedLevel = nivel.round();
    switch (roundedLevel) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icono, color: _getColorForLevel(nivel), size: 24),
        const SizedBox(height: 4),
        Text(texto, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
        Text(
          nivel.toStringAsFixed(1),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _getColorForLevel(nivel),
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}






