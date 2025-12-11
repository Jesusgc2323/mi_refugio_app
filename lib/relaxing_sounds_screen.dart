import 'package:flutter/material.dart';

// Esta pantalla será un StatefulWidget porque necesita recordar qué sonido está "sonando".
class RelaxingSoundsScreen extends StatefulWidget {
  const RelaxingSoundsScreen({super.key});

  @override
  State<RelaxingSoundsScreen> createState() => _RelaxingSoundsScreenState();
}

class _RelaxingSoundsScreenState extends State<RelaxingSoundsScreen> {
  // Una variable de estado para guardar el nombre del sonido seleccionado.
  String? _sonidoSeleccionado;

  // Una función para manejar el toque en una opción de sonido.
  void _seleccionarSonido(String nombreSonido) {
    setState(() {
      // Si tocamos el sonido que ya está sonando, lo detenemos.
      if (_sonidoSeleccionado == nombreSonido) {
        _sonidoSeleccionado = null;
      } else {
        // Si no, seleccionamos el nuevo sonido.
        _sonidoSeleccionado = nombreSonido;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sonidos Relajantes'),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        children: [
          // Creamos una lista de opciones de sonido.
          _SoundOptionTile(
            title: 'Lluvia Suave',
            icon: Icons.water_drop,
            isSelected: _sonidoSeleccionado == 'Lluvia Suave',
            onTap: () => _seleccionarSonido('Lluvia Suave'),
          ),
          _SoundOptionTile(
            title: 'Olas del Mar',
            icon: Icons.waves,
            isSelected: _sonidoSeleccionado == 'Olas del Mar',
            onTap: () => _seleccionarSonido('Olas del Mar'),
          ),
          _SoundOptionTile(
            title: 'Viento en los Árboles',
            icon: Icons.air,
            isSelected: _sonidoSeleccionado == 'Viento en los Árboles',
            onTap: () => _seleccionarSonido('Viento en los Árboles'),
          ),
        ],
      ),
    );
  }
}

// Un widget de ayuda para crear cada fila de la lista de sonidos.
class _SoundOptionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SoundOptionTile({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 30, color: isSelected ? Colors.teal : Colors.grey),
      title: Text(title, style: TextStyle(fontSize: 18, color: isSelected ? Colors.teal : Colors.black)),
      // Cambiamos el ícono final para mostrar si el sonido está "sonando".
      trailing: isSelected
          ? const Icon(Icons.volume_up, color: Colors.teal)
          : const Icon(Icons.play_arrow, color: Colors.grey),
      onTap: onTap,
      tileColor: isSelected ? Colors.teal.withOpacity(0.1) : null,
    );
  }
}
