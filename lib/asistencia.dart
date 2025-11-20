class Asistencia {

  int idasistencia;
  int nhorario;
  String fecha;
  bool asist;

  Asistencia({
    required this.idasistencia,
    required this.nhorario,
    required this.fecha,
    required this.asist
  });


  Map<String, dynamic> toJSON(){
    return{
      'idasistencia':idasistencia,
      'nhorario':nhorario,
      'fecha':fecha,
      'asist':asist
    };
  }

}