import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'main.dart';
import 'map_picker_screen.dart';

class AddLugarScreen extends StatefulWidget {
  // Si recibimos un lugar aquí, estamos en modo "Editar". Si es null, es "Crear".
  final Lugar? lugarParaEditar;

  const AddLugarScreen({super.key, this.lugarParaEditar});

  @override
  State<AddLugarScreen> createState() => _AddLugarScreenState();
}

class _AddLugarScreenState extends State<AddLugarScreen> {
  final _nombreController = TextEditingController();
  final _comentarioController = TextEditingController();

  LatLng? _ubicacionSeleccionada;
  double _nivelRuido = 1;
  double _nivelLuces = 1;
  double _nivelGente = 1;

  // Propiedad para saber fácilmente si estamos editando
  bool get esModoEdicion => widget.lugarParaEditar != null;

  @override
  void initState() {
    super.initState();
    // Si estamos en modo edición, rellenamos los campos con los datos actuales
    if (esModoEdicion) {
      _nombreController.text = widget.lugarParaEditar!.nombre;
      _ubicacionSeleccionada = LatLng(
        widget.lugarParaEditar!.latitud,
        widget.lugarParaEditar!.longitud,
      );
    }
  }

  void _abrirMapaParaSeleccionar() async {
    final LatLng? resultado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MapPickerScreen()),
    );
    if (resultado != null) {
      setState(() {
        _ubicacionSeleccionada = resultado;
      });
    }
  }

  void _guardar() {
    // Validaciones básicas
    if (_nombreController.text.isEmpty || _ubicacionSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre y la ubicación son obligatorios.')),
      );
      return;
    }

    if (esModoEdicion) {
      // --- LÓGICA DE EDICIÓN ---
      // Actualizamos solo el nombre y la ubicación del objeto existente
      widget.lugarParaEditar!.nombre = _nombreController.text;
      widget.lugarParaEditar!.latitud = _ubicacionSeleccionada!.latitude;
      widget.lugarParaEditar!.longitud = _ubicacionSeleccionada!.longitude;
      
      // Guardamos los cambios en la base de datos Hive
      widget.lugarParaEditar!.save();
      
      // Volvemos atrás indicando éxito (true)
      Navigator.pop(context, true); 
    } else {
      // --- LÓGICA DE CREACIÓN ---
      if (_comentarioController.text.isEmpty) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor escribe un primer comentario.')),
        );
        return;
      }

      // Creamos un nuevo objeto Lugar
      final nuevoLugar = Lugar(
        nombre: _nombreController.text,
        comentarios: [_comentarioController.text],
        ratingsRuido: [_nivelRuido.toInt()],
        ratingsLuces: [_nivelLuces.toInt()],
        ratingsGente: [_nivelGente.toInt()],
        latitud: _ubicacionSeleccionada!.latitude,
        longitud: _ubicacionSeleccionada!.longitude,
      );

      // Devolvemos el nuevo objeto a la pantalla anterior
      Navigator.pop(context, nuevoLugar);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(esModoEdicion ? 'Editar Lugar' : 'Añadir Nuevo Lugar'),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nombreController,
              decoration: const InputDecoration(labelText: 'Nombre del Lugar'),
            ),
            const SizedBox(height: 30),
            
            // Selector de Ubicación
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ubicación', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  if (_ubicacionSeleccionada == null)
                    const Text('Ninguna ubicación seleccionada.'),
                  if (_ubicacionSeleccionada != null)
                    Text(
                      'Lat: ${_ubicacionSeleccionada!.latitude.toStringAsFixed(4)}, Lon: ${_ubicacionSeleccionada!.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  const SizedBox(height: 10),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _abrirMapaParaSeleccionar,
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Seleccionar en el Mapa'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Si estamos EDITANDO, ocultamos los campos de comentarios y ratings iniciales
            // para no complicar la edición ni sobrescribir datos históricos.
            if (!esModoEdicion) ...[
              TextField(
                controller: _comentarioController,
                decoration: const InputDecoration(labelText: 'Tu primer comentario sobre el lugar'),
              ),
              const SizedBox(height: 20),
              Text('Tu Calificación de Ruido: ${_nivelRuido.toInt()}/3'),
              Slider(value: _nivelRuido, min: 1, max: 3, divisions: 2, label: _nivelRuido.toInt().toString(), onChanged: (value) => setState(() => _nivelRuido = value)),
              const SizedBox(height: 20),
              Text('Tu Calificación de Luces: ${_nivelLuces.toInt()}/3'),
              Slider(value: _nivelLuces, min: 1, max: 3, divisions: 2, label: _nivelLuces.toInt().toString(), onChanged: (value) => setState(() => _nivelLuces = value)),
              const SizedBox(height: 20),
              Text('Tu Calificación de Gente: ${_nivelGente.toInt()}/3'),
              Slider(value: _nivelGente, min: 1, max: 3, divisions: 2, label: _nivelGente.toInt().toString(), onChanged: (value) => setState(() => _nivelGente = value)),
            ],

            const SizedBox(height: 40),
            Center(
              child: ElevatedButton(
                onPressed: _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: Text(
                  esModoEdicion ? 'Guardar Cambios' : 'Crear Lugar',
                  style: const TextStyle(fontSize: 16, color: Colors.white)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}






