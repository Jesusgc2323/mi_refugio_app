import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  // Guardaremos la ubicación del centro del mapa aquí.
  LatLng? _ubicacionCentral;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecciona la Ubicación'),
        backgroundColor: Colors.teal,
      ),
      body: Stack(
        children: [
          FlutterMap(
            // Opciones del mapa
            options: MapOptions(
              // Centramos el mapa inicialmente en Sullana
              initialCenter: const LatLng(-4.8975, -80.6878),
              initialZoom: 16.0,
              // Esta función se activa cada vez que el mapa se mueve.
              onPositionChanged: (posicion, tieneGesto) {
                // Actualizamos la variable con la nueva ubicación del centro.
                _ubicacionCentral = posicion.center;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              ),
            ],
          ),
          // Este es el marcador fijo que siempre estará en el centro de la pantalla.
          const Center(
            child: Icon(
              Icons.location_pin,
              color: Colors.red,
              size: 50,
            ),
          ),
        ],
      ),
      // Un botón flotante para confirmar la selección.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Si tenemos una ubicación, la devolvemos a la pantalla anterior.
          if (_ubicacionCentral != null) {
            Navigator.pop(context, _ubicacionCentral);
          }
        },
        label: const Text('Confirmar Ubicación'),
        icon: const Icon(Icons.check),
        backgroundColor: Colors.teal,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
