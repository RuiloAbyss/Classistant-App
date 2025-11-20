import 'package:flutter/material.dart';
import 'database.dart';
import 'materia.dart';

class MateriasScreen extends StatefulWidget {
  const MateriasScreen({super.key});

  @override
  State<MateriasScreen> createState() => _MateriasScreenState();
}

class _MateriasScreenState extends State<MateriasScreen> {

  final TextEditingController nMatCTRL = TextEditingController(); // Clave
  final TextEditingController descCTRL = TextEditingController();

  late Future<List<Map<String, dynamic>>> _materiasFuture;

  @override
  void initState() {
    super.initState();
    _refrescarMaterias();
  }

  void _refrescarMaterias() {
    setState(() {
      _materiasFuture = BaseDatos.mostrarMateriasMap();
    });
  }

  // --- Funciones CRUD (usan métodos estáticos y refrescan) ---

  void _addMateria(Map<String, dynamic> datos) async {
    final nuevaMateria = Materia(nmat: datos['nmat'], descripcion: datos['descripcion']);
    await BaseDatos.insertarMateria(nuevaMateria);
    _refrescarMaterias();
  }

  void _editMateria(String nmat, Map<String, dynamic> datos) async {
    final materiaActualizada = Materia(nmat: nmat, descripcion: datos['descripcion']);
    await BaseDatos.actualizarMateria(materiaActualizada);
    _refrescarMaterias();
  }

  void _deleteMateria(String nmat) async {
    await BaseDatos.eliminarMateria(nmat);
    _refrescarMaterias();
  }

  // 💡 Nuevo método para construir el widget desde el Map (Siguiendo el estilo _buildCitaCard)
  Widget _buildMateriaCard(Map<String, dynamic> materiaMap) {
    final materiaParaAccion = Materia(
      nmat: materiaMap['NMAT'] as String,
      descripcion: materiaMap['DESCRIPCION'] as String,
    );

    return MateriaCard(
      materia: materiaParaAccion,
      onEdit: () => _showAddEditDialog(materiaParaAccion),
      onDeleteConfirm: () => _confirmDelete(materiaParaAccion.nmat, materiaParaAccion.descripcion),
    );
  }


  // --- 2. WIDGET PRINCIPAL Y UI ---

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
        future: _materiasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final List<Map<String, dynamic>> materiasMaps = snapshot.data ?? [];

          if (materiasMaps.isEmpty) {
            return const Center(child: Text("No hay materias registradas."));
          }

          // 💡 IMPLEMENTACIÓN DEL ESTILO: Usar map().toList() para construir widgets
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
            children: materiasMaps
                .map((materiaMap) => _buildMateriaCard(materiaMap))
                .toList(),
          );
        },
      ),
    );
  }

  // --- 3. DIÁLOGOS Y WIDGETS AUXILIARES (Lógica de UI) ---

  void _showAddEditDialog(Materia? currentMateria) {
    final isEditing = currentMateria != null;

    if (isEditing) {
      nMatCTRL.text = currentMateria!.nmat;
      descCTRL.text = currentMateria.descripcion;
    } else {
      [nMatCTRL, descCTRL].forEach((c) => c.clear());
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? "Editar Materia" : "Nueva Materia"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(nMatCTRL, "Clave Materia (NMAT)", Icons.vpn_key, isEditing: isEditing),
              const SizedBox(height: 12),
              _buildTextField(descCTRL, "Descripción", Icons.description),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton.icon(
            onPressed: () {
              final Map<String, dynamic> datos = {
                'nmat': nMatCTRL.text.trim(),
                'descripcion': descCTRL.text.trim(),
              };
              if (isEditing) {
                _editMateria(currentMateria!.nmat, datos);
              } else {
                _addMateria(datos);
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
      enabled: !isEditing,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
        fillColor: isEditing ? Colors.grey[200] : Colors.white,
        filled: isEditing,
      ),
    );
  }

  void _confirmDelete(String nmatKey, String descripcion) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmar Eliminación"),
        content: Text("¿Estás seguro de que quieres eliminar la materia **$descripcion** ($nmatKey)?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () {
              _deleteMateria(nmatKey);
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

class MateriaCard extends StatelessWidget {
  final Materia materia;
  final VoidCallback onEdit;
  final VoidCallback onDeleteConfirm;

  const MateriaCard({
    required this.materia,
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
        leading: const Icon(Icons.book, size: 30, color: Colors.blueAccent),
        title: Text(
          materia.descripcion,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        subtitle: Text("Clave: ${materia.nmat}"),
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