import 'package:flutter/material.dart';
import 'database.dart';
import 'profesor.dart';

class ProfesoresScreen extends StatefulWidget {
  const ProfesoresScreen({super.key});

  @override
  State<ProfesoresScreen> createState() => _ProfesoresScreenState();
}

class _ProfesoresScreenState extends State<ProfesoresScreen> {

  final TextEditingController nProfesorCTRL = TextEditingController();
  final TextEditingController nombreCTRL = TextEditingController();
  final TextEditingController carreraCTRL = TextEditingController();

  late Future<List<Map<String, dynamic>>> _profesoresFuture;

  @override
  void initState() {
    super.initState();
    _refrescarProfesores();
  }

  void _refrescarProfesores() {
    setState(() {
      _profesoresFuture = BaseDatos.mostrarProfesoresMap();
    });
  }

  // --- Funciones CRUD ---

  void _addProfesor(Map<String, dynamic> datos) async {
    final nuevoProfesor = Profesor(nprofesor: datos['nprofesor'], nombre: datos['nombre'], carrera: datos['carrera']);
    await BaseDatos.insertarProfesor(nuevoProfesor);
    _refrescarProfesores();
  }

  void _editProfesor(String nprofesor, Map<String, dynamic> datos) async {
    final profesorActualizado = Profesor(nprofesor: nprofesor, nombre: datos['nombre'], carrera: datos['carrera']);
    await BaseDatos.actualizarProfesor(profesorActualizado);
    _refrescarProfesores();
  }

  void _deleteProfesor(String nprofesor) async {
    await BaseDatos.eliminarProfesor(nprofesor);
    _refrescarProfesores();
  }

  Widget _buildProfesorCard(Map<String, dynamic> profesorMap) {
    final profesorParaAccion = Profesor(
      nprofesor: profesorMap['NPROFESOR'] as String,
      nombre: profesorMap['NOMBRE'] as String,
      carrera: profesorMap['CARRERA'] as String,
    );

    return ProfesorCard(
      profesor: profesorParaAccion,
      onEdit: () => _showAddEditDialog(profesorParaAccion),
      onDeleteConfirm: () => _confirmDelete(profesorParaAccion.nprofesor, profesorParaAccion.nombre),
    );
  }


  // --- Builder ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(null),
        backgroundColor: Colors.blueAccent,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _profesoresFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final List<Map<String, dynamic>> profesoresMaps = snapshot.data ?? [];

          if (profesoresMaps.isEmpty) {
            return const Center(child: Text("No hay profesores registrados."));
          }

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            children: profesoresMaps
                .map((profesorMap) => _buildProfesorCard(profesorMap))
                .toList(),
          );
        },
      ),
    );
  }

  // --- Funcionamiento ---

  void _showAddEditDialog(Profesor? currentProfesor) {
    final isEditing = currentProfesor != null;

    if (isEditing) {
      nProfesorCTRL.text = currentProfesor!.nprofesor;
      nombreCTRL.text = currentProfesor.nombre;
      carreraCTRL.text = currentProfesor.carrera;
    } else {
      nProfesorCTRL.clear();
      nombreCTRL.clear();
      carreraCTRL.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? "Editar Profesor" : "Nuevo Profesor"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nProfesorCTRL, "Clave Profesor (NPROFESOR)", Icons.vpn_key, isEditing: isEditing),
              const SizedBox(height: 12),
              _buildTextField(nombreCTRL, "Nombre", Icons.person),
              const SizedBox(height: 12),
              _buildTextField(carreraCTRL, "Carrera", Icons.school),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton.icon(
            onPressed: () {
              final Map<String, dynamic> datos = {
                'nprofesor': nProfesorCTRL.text.trim(),
                'nombre': nombreCTRL.text.trim(),
                'carrera': carreraCTRL.text.trim(),
              };
              if (isEditing) {
                _editProfesor(currentProfesor!.nprofesor, datos);
              } else {
                _addProfesor(datos);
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

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isEditing = false}) {
    return TextField(
      controller: controller,
      enabled: !isEditing, // Clave Primaria NO se puede cambiar
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
        fillColor: isEditing ? Colors.grey[200] : Colors.white,
        filled: isEditing,
      ),
    );
  }

  void _confirmDelete(String nprofesorKey, String nombre) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmar Eliminación"),
        content: Text("¿Estás seguro de que quieres eliminar al profesor **$nombre** ($nprofesorKey)?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () {
              _deleteProfesor(nprofesorKey);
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

class ProfesorCard extends StatelessWidget {
  final Profesor profesor;
  final VoidCallback onEdit;
  final VoidCallback onDeleteConfirm;

  const ProfesorCard({
    required this.profesor,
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
        leading: const Icon(Icons.person, size: 30, color: Colors.indigo),
        title: Text(
          profesor.nombre,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        subtitle: Text("Carrera: ${profesor.carrera}\nClave: ${profesor.nprofesor}"),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (result) {
            if (result == 'edit') {
              onEdit();
            } else if (result == 'delete') {
              onDeleteConfirm();
            }
          },
          itemBuilder: (context) => const [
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
        ),
      ),
    );
  }
}