import 'package:flutter/material.dart';
import 'materiasCRUD.dart';
import 'profesoresCRUD.dart';
import 'asistenciasCRUD.dart';
import 'horariosCRUD.dart';

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({Key? key}) : super(key: key);

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    MateriasScreen(),
    ProfesoresScreen(),
    HorariosScreen(),
    AsistenciasScreen(),
  ];

  final List<String> _titles = [
    "Materias",
    "Profesores",
    "Horarios",
    "Asistencias",
    "Consultas"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: Colors.blue.shade100,
        centerTitle: true,
      ),
      body: contenido(),
      bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.book), label: "Materias"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profesores"),
            BottomNavigationBarItem(icon: Icon(Icons.schedule), label: "Horarios"),
            BottomNavigationBarItem(icon: Icon(Icons.check_circle), label: "Asistencias"),
          ],
        onTap: (x){
            setState(() {
              _selectedIndex = x;
            });
        },

        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.blue.shade200,
        unselectedItemColor: Colors.white,
        selectedFontSize: 15,
      ),
    );
  }

  Widget contenido() {
    switch(_selectedIndex){
      case 1: return ProfesoresScreen();
      case 2: return HorariosScreen();
      case 3: return AsistenciasScreen();
    }
    return MateriasScreen();
  }
}
