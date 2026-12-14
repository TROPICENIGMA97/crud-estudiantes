class Estudiante {
  final int? id;
  final String numeroControl;
  final String nombre;
  final String apellidos;
  final String carrera;
  final int semestre;
  final String? email;

  const Estudiante({
    this.id,
    required this.numeroControl,
    required this.nombre,
    required this.apellidos,
    required this.carrera,
    required this.semestre,
    this.email,
  });

  String get nombreCompleto => '$nombre $apellidos';

  factory Estudiante.fromJson(Map<String, dynamic> json) => Estudiante(
        id: json['id'] as int?,
        numeroControl: json['numero_control'] as String,
        nombre: json['nombre'] as String,
        apellidos: json['apellidos'] as String,
        carrera: json['carrera'] as String,
        semestre: json['semestre'] as int,
        email: json['email'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'numero_control': numeroControl,
        'nombre': nombre,
        'apellidos': apellidos,
        'carrera': carrera,
        'semestre': semestre,
        'email': (email == null || email!.isEmpty) ? null : email,
      };
}
