import 'package:flutter/material.dart'; // ¡Esta es la línea corregida!
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'main.dart';

class MapaSensorialScreen extends StatelessWidget {
  final List<Lugar> lugares;

  const MapaSensorialScreen({super.key, required this.lugares});

  @override
  Widget build(BuildContext context) {
    final List<Marker> marcadores = lugares.map((lugar) {
      return Marker(
        point: LatLng(lugar.latitud, lugar.longitud),
        child: GestureDetector(
          onTap: () {
              showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(lugar.nombre),
                content: Text(lugar.nombre),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            );
          },
          child: const Icon(
            Icons.location_pin,
            color: Colors.red,
            size: 40,
          ),
        ),
      );
    }).toList();

    return FlutterMap(
      options: const MapOptions(
        initialCenter: LatLng(-4.8975, -80.6878),
        initialZoom: 15.5,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        ),
        MarkerLayer(markers: marcadores),
      ],
    );
  }
}