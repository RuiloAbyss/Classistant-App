import 'package:flutter/material.dart';
import 'database.dart';
import 'profesor.dart';
import 'materia.dart';
import 'asistencia.dart';

class AsistenciasScreen extends StatefulWidget {
  const AsistenciasScreen({super.key});

  @override
  State<AsistenciasScreen> createState() => _AsistenciasScreenState();
}

class _AsistenciasScreenState extends State<AsistenciasScreen> {
  late Future<List<Map<String, dynamic>>> _asistenciasFuture;

  List<Map<String, dynamic>> _asistenciasView = [];
  DateTime _selectedDate = DateTime.now(); // Fecha actual

  // Estados para los filtros
  String _filtroProfesor = 'TODOS';
  String _filtroMateria = 'TODOS';
  String _filtroAsistencia = 'TODOS'; // TODOS/SI/NO

  // Listas de claves para los filtros
  List<Profesor> _profesores = [];
  List<Materia> _materias = [];

  @override
  void initState() {
    super.initState();
    // Se inicializa con una lista vacía para evitar errores de late
    _asistenciasFuture = Future.value([]);
    _loadFiltersAndAsistencias();
  }

  // --- Lógica de Carga y Refresco ---

  void _refrescarAsistencias() {
    setState(() {
      _asistenciasFuture = BaseDatos.getHorariosConAsistencia(_selectedDate).then((data) {
        _asistenciasView = data;
        return data;
      });
    });
  }

  void _loadFiltersAndAsistencias() async { // Cargar Filtros
    final profMaps = await BaseDatos.mostrarProfesoresMap();
    _profesores = profMaps.map((map) => Profesor(
      nprofesor: map['NPROFESOR'] as String,
      nombre: map['NOMBRE'] as String,
      carrera: map ['CARRERA'] as String,
    )).toList();

    final matMaps = await BaseDatos.mostrarMateriasMap();
    _materias = matMaps.map((map) => Materia(
      nmat: map['NMAT'] as String,
      descripcion: map['DESCRIPCION'] as String,
    )).toList();

    _refrescarAsistencias();
  }

  // --- Funcionamiento ---

  void _toggleAsistencia(int nhorario, bool newValue) async {
    final String fechaStr = _selectedDate.toIso8601String().substring(0, 10); //Estilo de Fecha

    final Asistencia asistencia = Asistencia(
      idasistencia: 0,
      nhorario: nhorario,
      fecha: fechaStr,
      asist: newValue,
    );

    await BaseDatos.saveOrUpdateAsistencia(asistencia);

    final index = _asistenciasView.indexWhere((h) => h['NHORARIO'] == nhorario);
    if (index != -1) {
      setState(() {
        _asistenciasView[index]['ASISTENCIA'] = newValue;
      });
    }
  }

  // --- Filtros ---

  List<Map<String, dynamic>> get _filteredAsistencias {
    return _asistenciasView.where((item) {
      final bool asistio = item['ASISTENCIA'] as bool;
      // Filtro por Profesor
      if (_filtroProfesor != 'TODOS' && item['NPROFESOR'] != _filtroProfesor) {
        return false;
      }
      // Filtro por Materia
      if (_filtroMateria != 'TODOS' && item['NMAT'] != _filtroMateria) {
        return false;
      }
      // Filtro por Asistencia (el dropdown de 'SI'/'NO'/'TODOS')
      if (_filtroAsistencia == 'SI' && !asistio) {
        return false;
      }
      if (_filtroAsistencia == 'NO' && asistio) {
        return false;
      }
      return true;
    }).toList();
  }

  // --- WIDGETS DE VISTA ---

  // Widget para seleccionar la fecha
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _refrescarAsistencias(); // Recarga
    }
  }

  Widget _buildFechaFilter() {
    final String formattedDate = "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Card(
        color: Colors.blue.shade50,
        elevation: 2,
        child: ListTile(
          leading: const Icon(Icons.calendar_today, color: Colors.blueAccent),
          title: const Text('Filtro Fecha'),
          subtitle: Text(formattedDate, style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: const Icon(Icons.edit, color: Colors.blueAccent),
          onTap: _selectDate,
        ),
      ),
    );
  }

  // Widget para el filtro de Profesor
  Widget _buildProfesorFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _filtroProfesor,
              hint: const Text('Filtrar por Profesor'),
              items: [
                const DropdownMenuItem(value: 'TODOS', child: Text('Profesor: Todos')),
                ..._profesores.map((p) => DropdownMenuItem(
                    value: p.nprofesor,
                    child: Text(p.nombre, overflow: TextOverflow.ellipsis)
                )).toList(),
              ],
              onChanged: (value) => setState(() => _filtroProfesor = value ?? 'TODOS'),
            ),
          ),
        ),
      ),
    );
  }

  // Widget para los filtros de Materia y Asistencia
  Widget _buildMateriaAsistenciaFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Filtro por Materia
          Expanded(
            flex: 2,
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _filtroMateria,
                    hint: const Text('Filtrar por Materia'),
                    items: [
                      const DropdownMenuItem(value: 'TODOS', child: Text('Materia: Todas')),
                      ..._materias.map((m) => DropdownMenuItem(
                          value: m.nmat,
                          child: Text(m.descripcion, overflow: TextOverflow.ellipsis)
                      )).toList(),
                    ],
                    onChanged: (value) => setState(() => _filtroMateria = value ?? 'TODOS'),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Filtro por Asistencia
          Expanded(
            flex: 1,
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _filtroAsistencia,
                    items: const [
                      DropdownMenuItem(value: 'TODOS', child: Text('Asist: Todos')),
                      DropdownMenuItem(value: 'SI', child: Text('Asist: Sí')),
                      DropdownMenuItem(value: 'NO', child: Text('Asist: No')),
                    ],
                    onChanged: (value) => setState(() => _filtroAsistencia = value ?? 'TODOS'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAsistenciaCard(Map<String, dynamic> asistenciaData) {
    final int nHorarioKey = asistenciaData['NHORARIO'] as int;
    final bool asistio = asistenciaData['ASISTENCIA'] as bool;

    return AsistenciaCard(
      data: asistenciaData,
      asistio: asistio,
      onToggle: (newValue) => _toggleAsistencia(nHorarioKey, newValue),
    );
  }

  // --- Builder ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          _buildFechaFilter(), // Filtro de Fecha
          _buildProfesorFilter(), // Filtro de Profesor
          _buildMateriaAsistenciaFilters(), // Filtros de Materia y Asistencia
          // Lista de Horarios/Asistencias
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _asistenciasFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final List<Map<String, dynamic>> filteredList = _filteredAsistencias;
                if (_asistenciasView.isEmpty) {
                  return const Center(child: Text("No hay horarios registrados."));
                }
                if (filteredList.isEmpty) {
                  return const Center(child: Text("No hay resultados que coincidan con los filtros."));
                }

                // Lista de Asistencias
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  children: filteredList
                      .map((asistenciaData) => _buildAsistenciaCard(asistenciaData))
                      .toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- Card --------------------------
class AsistenciaCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool asistio;
  final ValueChanged<bool> onToggle;

  const AsistenciaCard({
    required this.data,
    required this.asistio,
    required this.onToggle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = asistio ? Colors.green.shade50 : Colors.red.shade50;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: asistio ? Colors.green : Colors.red, width: 1.5),
      ),
      color: cardColor,
      child: SwitchListTile(
        secondary: Icon(
            Icons.person,
            size: 30,
            color: asistio ? Colors.green.shade800 : Colors.red.shade800
        ),
        title: Text(
          data['profesor'] as String, // Nombre del profesor
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          "${data['materia']} (${data['HORA']})", // Materia y Hora
        ),
        value: asistio,
        onChanged: onToggle,
        activeColor: Colors.green,
        inactiveThumbColor: Colors.red,
        inactiveTrackColor: Colors.red[300],
        controlAffinity: ListTileControlAffinity.trailing,
      ),
    );
  }
}