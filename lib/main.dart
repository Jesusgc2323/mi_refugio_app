import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
import 'lugar_card.dart';
import 'detalle_lugar_screen.dart';
import 'kit_menu_screen.dart';
import 'mapa_sensorial_screen.dart';
import 'add_lugar_screen.dart';

part 'main.g.dart';

@HiveType(typeId: 0)
class Lugar extends HiveObject {
  @HiveField(0)
  String nombre;
  @HiveField(1)
  List<String> comentarios;
  @HiveField(2)
  List<int> ratingsRuido;
  @HiveField(3)
  List<int> ratingsLuces;
  @HiveField(4)
  List<int> ratingsGente;
  @HiveField(5)
  double latitud;
  @HiveField(6)
  double longitud;

  double get averageRuido => ratingsRuido.isEmpty ? 0 : ratingsRuido.reduce((a, b) => a + b) / ratingsRuido.length;
  double get averageLuces => ratingsLuces.isEmpty ? 0 : ratingsLuces.reduce((a, b) => a + b) / ratingsLuces.length;
  double get averageGente => ratingsGente.isEmpty ? 0 : ratingsGente.reduce((a, b) => a + b) / ratingsGente.length;

  Lugar({
    required this.nombre,
    required this.comentarios,
    required this.ratingsRuido,
    required this.ratingsLuces,
    required this.ratingsGente,
    required this.latitud,
    required this.longitud,
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(LugarAdapter());
  await Hive.openBox<Lugar>('lugaresBox');
  runApp(const MiApp());
}

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        // Sin cardTheme global para evitar conflictos
      ),
      home: PaginaPrincipal(),
    );
  }
}

class PaginaPrincipal extends StatefulWidget {
  PaginaPrincipal({super.key});

  @override
  State<PaginaPrincipal> createState() => _PaginaPrincipalState();
}

class _PaginaPrincipalState extends State<PaginaPrincipal> {
  int _indiceSeleccionado = 0;
  List<Lugar> _listaCompletaDeLugares = [];
  List<Lugar> _listaFiltradaDeLugares = [];
  final _searchController = TextEditingController();

  int? _filtroRuidoSeleccionado;
  int? _filtroLucesSeleccionado;
  int? _filtroGenteSeleccionado;

  @override
  void initState() {
    super.initState();
    _cargarLugares();
    _searchController.addListener(_filtrarLugares);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filtrarLugares);
    _searchController.dispose();
    super.dispose();
  }

  void _cargarLugares() {
    final box = Hive.box<Lugar>('lugaresBox');
    if (box.isEmpty) {
      box.addAll([
        Lugar(nombre: 'Biblioteca Municipal de Sullana', comentarios: ['Un espacio silencioso ideal para leer y concentrarse.'], ratingsRuido: [1], ratingsLuces: [2], ratingsGente: [1], latitud: -4.8980, longitud: -80.6870),
        Lugar(nombre: 'Plaza de Armas de Sullana', comentarios: ['Centro de la ciudad. Puede ser ruidoso en las tardes.'], ratingsRuido: [3], ratingsLuces: [3], ratingsGente: [3], latitud: -4.8975, longitud: -80.6878),
        Lugar(nombre: 'Cafetería "El Buen Café"', comentarios: ['Café acogedor con música de fondo suave.'], ratingsRuido: [2], ratingsLuces: [2], ratingsGente: [2], latitud: -4.8970, longitud: -80.6885),
      ]);
    }
    setState(() {
      _listaCompletaDeLugares = box.values.toList();
      _listaFiltradaDeLugares = _listaCompletaDeLugares;
      _filtrarLugares();
    });
  }

  void _filtrarLugares() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _listaFiltradaDeLugares = _listaCompletaDeLugares.where((lugar) {
        final coincideNombre = lugar.nombre.toLowerCase().contains(query);
        bool coincideFiltroRuido = _filtroRuidoSeleccionado == null || lugar.averageRuido.round() == _filtroRuidoSeleccionado;
        bool coincideFiltroLuces = _filtroLucesSeleccionado == null || lugar.averageLuces.round() == _filtroLucesSeleccionado;
        bool coincideFiltroGente = _filtroGenteSeleccionado == null || lugar.averageGente.round() == _filtroGenteSeleccionado;
        return coincideNombre && coincideFiltroRuido && coincideFiltroLuces && coincideFiltroGente;
      }).toList();
    });
  }

  // --- FUNCIÓN CORREGIDA DEL PANEL DESLIZANTE ---
  void _mostrarFiltros() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            // Usamos SingleChildScrollView para evitar el desbordamiento (líneas amarillas)
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  // Eliminamos la altura fija (height: 500) para que se ajuste al contenido
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // Se encoge para ajustarse al contenido
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40, 
                          height: 4, 
                          decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Filtros', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.black87)),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _filtroRuidoSeleccionado = null;
                                _filtroLucesSeleccionado = null;
                                _filtroGenteSeleccionado = null;
                                _filtrarLugares();
                              });
                              setModalState(() {});
                            },
                            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                            child: const Text('Borrar todo'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(color: Colors.black12),
                      const SizedBox(height: 20),
                      
                      _buildAestheticFilterSection(
                        title: 'Nivel de Ruido', 
                        icon: Icons.volume_up_outlined,
                        color: Colors.green,
                        groupValue: _filtroRuidoSeleccionado, 
                        onChanged: (val) {
                          setModalState(() => _filtroRuidoSeleccionado = val);
                          setState(() => _filtrarLugares());
                        }
                      ),
                      const SizedBox(height: 24),
                      _buildAestheticFilterSection(
                        title: 'Nivel de Luces', 
                        icon: Icons.lightbulb_outline,
                        color: Colors.orange,
                        groupValue: _filtroLucesSeleccionado, 
                        onChanged: (val) {
                          setModalState(() => _filtroLucesSeleccionado = val);
                          setState(() => _filtrarLugares());
                        }
                      ),
                      const SizedBox(height: 24),
                      _buildAestheticFilterSection(
                        title: 'Nivel de Gente', 
                        icon: Icons.people_outline,
                        color: Colors.blue,
                        groupValue: _filtroGenteSeleccionado, 
                        onChanged: (val) {
                          setModalState(() => _filtroGenteSeleccionado = val);
                          setState(() => _filtrarLugares());
                        }
                      ),
                      
                      const SizedBox(height: 30), // Espacio antes del botón en lugar de Spacer()
                      
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black87,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text(
                            'Ver Resultados', 
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                          ),
                        ),
                      ),
                      const SizedBox(height: 20), // Un poco de margen extra abajo
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAestheticFilterSection({required String title, required IconData icon, required MaterialColor color, required int? groupValue, required Function(int?) onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, size: 20, color: Colors.grey[600]), const SizedBox(width: 8), Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87))]),
      const SizedBox(height: 12),
      Row(children: [Expanded(child: _buildModernChip('Bajo', 1, groupValue, onChanged, color)), const SizedBox(width: 10), Expanded(child: _buildModernChip('Medio', 2, groupValue, onChanged, color)), const SizedBox(width: 10), Expanded(child: _buildModernChip('Alto', 3, groupValue, onChanged, color))]),
    ]);
  }

  Widget _buildModernChip(String label, int value, int? groupValue, Function(int?) onChanged, MaterialColor color) {
    final isSelected = groupValue == value;
    return GestureDetector(
      onTap: () => onChanged(isSelected ? null : value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.shade50 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color.shade200 : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Center(child: Text(label, style: TextStyle(color: isSelected ? color.shade800 : Colors.grey.shade600, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, fontSize: 14))),
      ),
    );
  }

  void _navegarYAnadirLugar(BuildContext context) async {
    final nuevoLugar = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddLugarScreen()));
    if (nuevoLugar != null) {
      final box = Hive.box<Lugar>('lugaresBox');
      final existe = box.values.any((lugar) => lugar.nombre.toLowerCase() == nuevoLugar.nombre.toLowerCase());
      if (existe) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"${nuevoLugar.nombre}" ya existe.')));
      } else {
        await box.add(nuevoLugar);
        _cargarLugares();
        _filtrarLugares();
      }
    }
  }

  void _onItemTapped(int index) { setState(() { _indiceSeleccionado = index; }); }

  @override
  Widget build(BuildContext context) {
    final List<Widget> paginas = [
      ListView.builder(
        padding: const EdgeInsets.only(top: 8),
        itemCount: _listaFiltradaDeLugares.length,
        itemBuilder: (context, index) {
          final lugar = _listaFiltradaDeLugares[index];
          return GestureDetector(
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (context) => DetalleLugarScreen(lugarKey: lugar.key)));
              _cargarLugares();
              _filtrarLugares();
            },
            child: LugarCard(lugar: lugar),
          );
        },
      ),
      MapaSensorialScreen(lugares: _listaFiltradaDeLugares),
    ];
    bool hayFiltrosActivos = _filtroRuidoSeleccionado != null || _filtroLucesSeleccionado != null || _filtroGenteSeleccionado != null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal, elevation: 0,
        title: Container(width: double.infinity, height: 40, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Center(child: TextField(controller: _searchController, decoration: InputDecoration(prefixIcon: const Icon(Icons.search, color: Colors.teal), suffixIcon: IconButton(icon: const Icon(Icons.clear, color: Colors.grey, size: 20), onPressed: () => _searchController.clear()), hintText: 'Buscar un refugio...', hintStyle: const TextStyle(fontSize: 14, color: Colors.grey), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 8))))),
        actions: [
          IconButton(icon: Stack(children: [const Icon(Icons.tune, color: Colors.white), if (hayFiltrosActivos) Positioned(right: 0, top: 0, child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.amberAccent, shape: BoxShape.circle)))]), tooltip: 'Filtrar', onPressed: _mostrarFiltros),
          IconButton(icon: const Icon(Icons.self_improvement, color: Colors.white), tooltip: 'Kit de Calma', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const KitMenuScreen()))),
        ],
      ),
      body: paginas[_indiceSeleccionado],
      floatingActionButton: FloatingActionButton(onPressed: () => _navegarYAnadirLugar(context), tooltip: 'Añadir Lugar', backgroundColor: Colors.teal, elevation: 4, child: const Icon(Icons.add, color: Colors.white)),
      bottomNavigationBar: NavigationBar(selectedIndex: _indiceSeleccionado, onDestinationSelected: _onItemTapped, backgroundColor: Colors.white, elevation: 10, destinations: const [NavigationDestination(icon: Icon(Icons.list_alt_rounded), label: 'Lista'), NavigationDestination(icon: Icon(Icons.map_rounded), label: 'Mapa')]),
    );
  }
}