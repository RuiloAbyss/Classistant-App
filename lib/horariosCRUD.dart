import 'package:flutter/material.dart';
import 'database.dart';
import 'horario.dart';

class HorariosScreen extends StatefulWidget {
  const HorariosScreen({super.key});

  @override
  State<HorariosScreen> createState() => _HorariosScreenState();
}

class _HorariosScreenState extends State<HorariosScreen> {

  // Controladores
  final nProfesorCTRL = TextEditingController();
  final nMatCTRL = TextEditingController();
  final horaCTRL = TextEditingController();
  final edificioCTRL = TextEditingController();
  final salonCTRL = TextEditingController();

  late Future<List<Map<String, dynamic>>> _horariosFuture;

  @override
  void initState() {
    super.initState();
    _refrescarHorarios();
  }

  void _refrescarHorarios() {
    setState(() {
      _horariosFuture = BaseDatos.mostrarHorariosMap();
    });
  }

  // --- Funciones CRUD ---

  void _addHorario(Map<String, dynamic> datos) async {
    final nuevoHorario = Horario(
        nprofesor: datos['nprofesor'],
        nmat: datos['nmat'],
        hora: datos['hora'],
        edificio: datos['edificio'],
        salon: datos['salon']);
    await BaseDatos.insertarHorario(nuevoHorario);
    _refrescarHorarios();
  }

  void _editHorario(int nhorario, Map<String, dynamic> datos) async {
    final horarioActualizado = Horario(
        nhorario: nhorario,
        nprofesor: datos['nprofesor'],
        nmat: datos['nmat'],
        hora: datos['hora'],
        edificio: datos['edificio'],
        salon: datos['salon']);
    await BaseDatos.actualizarHorario(horarioActualizado);
    _refrescarHorarios();
  }

  void _deleteHorario(int nhorario) async {
    await BaseDatos.eliminarHorario(nhorario);
    _refrescarHorarios();
  }

  Widget _buildHorarioCard(Map<String, dynamic> horarioMap) {
    final int nHorarioKey = horarioMap['NHORARIO'] as int;
    return HorarioCard(
      horario: horarioMap,
      onEdit: () => _showAddEditHorarioDialog(nHorarioKey, horarioMap),
      onDeleteConfirm: () => _confirmDeleteHorario(nHorarioKey, horarioMap['materia'] as String),
    );
  }


  // --- Builder ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditHorarioDialog(null, null),
        backgroundColor: Colors.blueAccent,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _horariosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final List<Map<String, dynamic>> horarios = snapshot.data ?? [];

          if (horarios.isEmpty) {
            return const Center(child: Text("No hay horarios registrados."));
          }

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            children: horarios
                .map((horarioMap) => _buildHorarioCard(horarioMap))
                .toList(),
          );
        },
      ),
    );
  }

  // --- Funcionamiento ---

  void _showAddEditHorarioDialog(int? nHorarioKey, Map<String, dynamic>? currentHorario) {
    final isEditing = nHorarioKey != null;

    // 1. Cargar/Limpiar controladores
    if (isEditing) {
      nProfesorCTRL.text = currentHorario!['NPROFESOR'] as String;
      nMatCTRL.text = currentHorario['NMAT'] as String;
      horaCTRL.text = currentHorario['HORA'] as String;
      edificioCTRL.text = currentHorario['EDIFICIO'] as String;
      salonCTRL.text = currentHorario['SALON'] as String;
    } else {
      [nProfesorCTRL, nMatCTRL, horaCTRL, edificioCTRL, salonCTRL].forEach((c) => c.clear());
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? "Editar Horario (ID: $nHorarioKey)" : "Nuevo Horario"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nProfesorCTRL, "Clave Profesor (NPROFESOR)", Icons.person),
              const SizedBox(height: 12),
              _buildTextField(nMatCTRL, "Clave Materia (NMAT)", Icons.book),
              const SizedBox(height: 12),
              _buildTextField(horaCTRL, "Hora", Icons.schedule),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildTextField(edificioCTRL, "Edificio", Icons.business)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField(salonCTRL, "Salón", Icons.room)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton.icon(
            onPressed: () {
              final Map<String, dynamic> datos = {
                'nprofesor': nProfesorCTRL.text.trim(),
                'nmat': nMatCTRL.text.trim(),
                'hora': horaCTRL.text.trim(),
                'edificio': edificioCTRL.text.trim(),
                'salon': salonCTRL.text.trim(),
              };
              if (isEditing) {
                _editHorario(nHorarioKey!, datos);
              } else {
                _addHorario(datos);
              }
              Navigator.pop(context);
            },
            icon: const Icon(Icons.check),
            label: Text(isEditing ? "Actualizar" : "Guardar"),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
      ),
    );
  }

  void _confirmDeleteHorario(int nHorarioKey, String materia) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmar Eliminación"),
        content: Text("¿Estás seguro de que quieres eliminar $materia (ID: $nHorarioKey)?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () {
              _deleteHorario(nHorarioKey);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Eliminar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// --- Card ---

class HorarioCard extends StatelessWidget {
  final Map<String, dynamic> horario;
  final VoidCallback onEdit;
  final VoidCallback onDeleteConfirm;

  const HorarioCard({
    required this.horario,
    required this.onEdit,
    required this.onDeleteConfirm,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(horario['HORA']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                  const SizedBox(height: 4),
                  Text(horario['materia']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  Text("Prof: ${horario['profesor']}", style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 14, color: Colors.blueAccent),
                      const SizedBox(width: 4),
                      Text("${horario['EDIFICIO']!}/${horario['SALON']!}", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (String result) {
                if (result == 'edit') {
                  onEdit();
                } else if (result == 'delete') {
                  onDeleteConfirm();
                }
              },
              itemBuilder: (BuildContext context) => const <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                    value: 'edit',
                    child: Row(
                      children: [
                          Icon(Icons.edit, color: Colors.orange),
                          SizedBox(width: 8),
                          Text('Editar')
                        ],
                      )
                ),
                PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Eliminar')
                      ],
                    )
                ),
              ],
              icon: const Icon(Icons.more_vert, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}