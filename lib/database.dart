import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'materia.dart';
import 'profesor.dart';
import 'horario.dart';
import 'asistencia.dart';

class BaseDatos {
  static Future<Database> _conectarDB() async{
    return openDatabase(
        join ( await getDatabasesPath(), "UniversidadApp.db"),
        version: 1,
        onConfigure: (db){
          return db.execute("PRAGMA foreign_keys = ON"); // Habilitar llaves foráneas
        },
        onCreate: (db, version) async{
          // Tabla PROFESOR
          await db.execute('''
          CREATE TABLE PROFESOR (
            NPROFESOR TEXT PRIMARY KEY,
            NOMBRE TEXT NOT NULL,
            CARRERA TEXT
          )
        ''');

          // Tabla MATERIA
          await db.execute('''
          CREATE TABLE MATERIA (
            NMAT TEXT PRIMARY KEY,
            DESCRIPCION TEXT NOT NULL
          )
        ''');

          // Tabla HORARIO (FK a Profesor y Materia)
          await db.execute('''
          CREATE TABLE HORARIO (
            NHORARIO INTEGER PRIMARY KEY AUTOINCREMENT,
            NPROFESOR TEXT NOT NULL,
            NMAT TEXT NOT NULL,
            HORA TEXT,
            EDIFICIO TEXT,
            SALON TEXT,
            FOREIGN KEY (NPROFESOR) REFERENCES PROFESOR(NPROFESOR) ON DELETE CASCADE ON UPDATE CASCADE,
            FOREIGN KEY (NMAT) REFERENCES MATERIA(NMAT) ON DELETE CASCADE ON UPDATE CASCADE
          )
        ''');

          // Tabla ASISTENCIA (FK a Horario)
          await db.execute('''
          CREATE TABLE ASISTENCIA (
            IDASISTENCIA INTEGER PRIMARY KEY AUTOINCREMENT,
            NHORARIO INTEGER NOT NULL,
            FECHA TEXT NOT NULL,
            ASISTENCIA INTEGER NOT NULL,
            FOREIGN KEY (NHORARIO) REFERENCES HORARIO(NHORARIO) ON DELETE CASCADE ON UPDATE CASCADE
          )
        ''');
        }
    );
  }

  // --- CRUD PROFESOR ---

  static Future <List<Map<String, dynamic>>> mostrarProfesoresMap() async {
    Database base = await _conectarDB();
    return await base.query("PROFESOR");
  }

  static Future<int> insertarProfesor(Profesor profesor) async {
    Database base = await _conectarDB();
    return base.insert("PROFESOR", profesor.toJSON());
  }

  static Future<int> actualizarProfesor(Profesor profesor) async {
    Database base = await _conectarDB();
    return base.update("PROFESOR", profesor.toJSON(), where: "NPROFESOR=?", whereArgs: [profesor.nprofesor]);
  }

  static Future<int> eliminarProfesor(String nprofesor) async{
    Database base = await _conectarDB();
    return base.delete("PROFESOR", where: "NPROFESOR=?", whereArgs: [nprofesor]);
  }

  // --- CRUD MATERIA ---

  static Future <List<Map<String, dynamic>>> mostrarMateriasMap() async {
    Database base = await _conectarDB();
    return await base.query("MATERIA");
  }

  static Future<int> insertarMateria(Materia materia) async {
    Database base = await _conectarDB();
    return base.insert("MATERIA", materia.toJSON());
  }

  static Future<int> actualizarMateria(Materia materia) async {
    Database base = await _conectarDB();
    return base.update("MATERIA", materia.toJSON(), where: "NMAT=?", whereArgs: [materia.nmat]);
  }

  static Future<int> eliminarMateria(String nmat) async{
    Database base = await _conectarDB();
    return base.delete("MATERIA", where: "NMAT=?", whereArgs: [nmat]);
  }

  // --- CRUD HORARIO ---

  static Future<int> insertarHorario(Horario h) async{
    Database base = await _conectarDB();
    final map = h.toJSON();
    map.remove('NHORARIO'); // Asegura que no se incluya NHORARIO en el mapaño para que jale
    return base.insert("HORARIO", map);
  }

  static Future<int> eliminarHorario(int nhorario) async{
    Database base = await _conectarDB();
    return base.delete("HORARIO", where: "NHORARIO=?", whereArgs: [nhorario]);
  }

  static Future<int> actualizarHorario(Horario h) async{
    Database base = await _conectarDB();
    return base.update("HORARIO", h.toJSON(), where: "NHORARIO=?", whereArgs: [h.nhorario]);
  }

  // Obtener horarios con detalles del profe y la materia
  static Future <List<Map<String, dynamic>>> mostrarHorariosMap() async {
    Database base = await _conectarDB();
    List<Map<String, dynamic>> temp = await base.rawQuery(
        "SELECT H.*, P.NOMBRE AS profesor, M.DESCRIPCION AS materia "
            "FROM HORARIO H "
            "INNER JOIN PROFESOR P ON H.NPROFESOR = P.NPROFESOR "
            "INNER JOIN MATERIA M ON H.NMAT = M.NMAT "
            "ORDER BY H.HORA"
    );
    return temp;
  }

  // --- CRUD ASISTENCIA ---

  static Future<List<Map<String, dynamic>>> getHorariosConAsistencia(DateTime date) async {
    Database base = await _conectarDB();
    final String dateString = date.toIso8601String().substring(0, 10);

    List<Map<String, dynamic>> temp = await base.rawQuery('''
      SELECT 
        H.NHORARIO, H.HORA, H.NPROFESOR, H.NMAT, H.EDIFICIO, H.SALON,
        P.NOMBRE AS profesor, M.DESCRIPCION AS materia,
        A.ASISTENCIA, A.IDASISTENCIA
      FROM HORARIO H
      INNER JOIN PROFESOR P ON H.NPROFESOR = P.NPROFESOR
      INNER JOIN MATERIA M ON H.NMAT = M.NMAT
      LEFT JOIN ASISTENCIA A 
        ON H.NHORARIO = A.NHORARIO AND A.FECHA = ?
      ORDER BY H.HORA
    ''', [dateString]);

    return temp.map((map) {
      final int? asistInt = map['ASISTENCIA'] as int?;
      return {
        ...map,
        'ASISTENCIA': asistInt == 1, // true si es 1, false si es 0 o null porque parece que sqflite no soporta boleanos
      };
    }).toList();
  }

  static Future<int> saveOrUpdateAsistencia(Asistencia asistencia) async {
    Database base = await _conectarDB();
    final int asistenciaValue = asistencia.asist ? 1 : 0;
    final int nhorario = asistencia.nhorario;
    final String fecha = asistencia.fecha;

    final existing = await base.query(
      "ASISTENCIA",
      where: 'NHORARIO = ? AND FECHA = ?',
      whereArgs: [nhorario, fecha],
      limit: 1,
    );

    final Map<String, dynamic> values = {
      'NHORARIO': nhorario,
      'FECHA': fecha,
      'ASISTENCIA': asistenciaValue, // 1 o 0
    };

    if (existing.isNotEmpty) {
      int id = existing.first['IDASISTENCIA'] as int;
      return await base.update("ASISTENCIA", values, where: 'IDASISTENCIA = ?', whereArgs: [id]);
    } else {
      return await base.insert("ASISTENCIA", values);
    }
  }
}