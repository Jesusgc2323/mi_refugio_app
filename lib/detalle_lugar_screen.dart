import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'main.dart';
import 'add_lugar_screen.dart'; // Importamos para poder ir a la pantalla de edición

class DetalleLugarScreen extends StatefulWidget {
  final dynamic lugarKey; // La llave para encontrar el lugar en la base de datos
  const DetalleLugarScreen({super.key, required this.lugarKey});

  @override
  State<DetalleLugarScreen> createState() => _DetalleLugarScreenState();
}

class _DetalleLugarScreenState extends State<DetalleLugarScreen> {
  late Lugar lugar;
  final _comentarioController = TextEditingController();

  // Variables para la calificación que el usuario va a añadir
  double _nuevaRatingRuido = 1;
  double _nuevaRatingLuces = 1;
  double _nuevaRatingGente = 1;

  @override
  void initState() {
    super.initState();
    _cargarLugar();
  }

  void _cargarLugar() {
    final box = Hive.box<Lugar>('lugaresBox');
    lugar = box.get(widget.lugarKey)!;
  }

  // --- FUNCIÓN: IR A EDITAR ---
  void _irAEditar() async {
    // Navegamos al formulario en modo edición
    final seHicieronCambios = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddLugarScreen(lugarParaEditar: lugar),
      ),
    );

    // Si volvimos y hubo cambios, recargamos la información
    if (seHicieronCambios == true) {
      setState(() {
        _cargarLugar();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lugar actualizado correctamente')),
      );
    }
  }

  // --- FUNCIÓN: ELIMINAR LUGAR ---
  void _eliminarLugar() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Eliminación'),
        content: Text('¿Estás seguro de que quieres eliminar "${lugar.nombre}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmado ?? false) {
      await lugar.delete(); // Borra el lugar de Hive
      if (mounted) {
        Navigator.pop(context); // Cierra la pantalla de detalles
      }
    }
  }

  // --- FUNCIÓN: AGREGAR COMENTARIO ---
  void _agregarComentario() {
    if (_comentarioController.text.isEmpty) return;
    setState(() {
      lugar.comentarios.add(_comentarioController.text);
      lugar.save(); // Guarda cambios en Hive
      _comentarioController.clear();
      FocusScope.of(context).unfocus(); // Oculta el teclado
    });
  }

  // --- FUNCIÓN: AGREGAR CALIFICACIÓN ---
  void _agregarCalificacion() {
    setState(() {
      lugar.ratingsRuido.add(_nuevaRatingRuido.toInt());
      lugar.ratingsLuces.add(_nuevaRatingLuces.toInt());
      lugar.ratingsGente.add(_nuevaRatingGente.toInt());
      lugar.save(); // Guarda cambios en Hive
    });
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Gracias por tu calificación!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(lugar.nombre),
        backgroundColor: Colors.teal,
        actions: [
          // BOTÓN EDITAR (LÁPIZ)
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar Información',
            onPressed: _irAEditar,
          ),
          // BOTÓN ELIMINAR (PAPELERA)
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Eliminar Lugar',
            onPressed: _eliminarLugar,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título
            Text(lugar.nombre, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const Divider(height: 30, thickness: 1),

            // Sección de Promedios
            Text('Promedios Sensoriales', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal[800])),
            const SizedBox(height: 16),
            _buildAverageRow('Ruido', lugar.averageRuido),
            _buildAverageRow('Luces', lugar.averageLuces),
            _buildAverageRow('Gente', lugar.averageGente),
            const Divider(height: 30, thickness: 1),

            // Sección de Calificar
            Text('Añade tu Calificación', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal[800])),
            const SizedBox(height: 10),
            Text('Ruido: ${_nuevaRatingRuido.toInt()}/3'),
            Slider(value: _nuevaRatingRuido, min: 1, max: 3, divisions: 2, onChanged: (val) => setState(() => _nuevaRatingRuido = val)),
            Text('Luces: ${_nuevaRatingLuces.toInt()}/3'),
            Slider(value: _nuevaRatingLuces, min: 1, max: 3, divisions: 2, onChanged: (val) => setState(() => _nuevaRatingLuces = val)),
            Text('Gente: ${_nuevaRatingGente.toInt()}/3'),
            Slider(value: _nuevaRatingGente, min: 1, max: 3, divisions: 2, onChanged: (val) => setState(() => _nuevaRatingGente = val)),
            Center(child: ElevatedButton(onPressed: _agregarCalificacion, child: const Text('Enviar mi Calificación'))),
            const Divider(height: 30, thickness: 1),

            // Sección de Comentarios
            Text('Comentarios', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal[800])),
            const SizedBox(height: 10),
            if (lugar.comentarios.isEmpty)
              const Text('Aún no hay comentarios. ¡Sé el primero!'),
            // Lista de comentarios existentes
            for (var comentario in lugar.comentarios)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(comentario),
                ),
              ),
            const SizedBox(height: 20),
            // Campo para nuevo comentario
            TextField(
              controller: _comentarioController,
              decoration: const InputDecoration(
                labelText: 'Escribe un nuevo comentario',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Center(child: ElevatedButton(onPressed: _agregarComentario, child: const Text('Añadir Comentario'))),
          ],
        ),
      ),
    );
  }

  // Widget auxiliar para mostrar los promedios
  Widget _buildAverageRow(String label, double average) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$label:', style: const TextStyle(fontSize: 18)),
          Text(average.toStringAsFixed(1), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}








