class Usuario {
  final String id;
  final String nombre;
  final String email;
  final String numeroEmpleado;
  final String region;
  final String zona;
  final String rol; // tecnico, supervisor, admin
  final bool activo;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.numeroEmpleado,
    required this.region,
    required this.zona,
    required this.rol,
    this.activo = true,
  });

  factory Usuario.fromFirestore(Map<String, dynamic> data, String id) {
    return Usuario(
      id: id,
      nombre: data['nombre'] ?? '',
      email: data['email'] ?? '',
      numeroEmpleado: data['numeroEmpleado'] ?? '',
      region: data['region'] ?? '',
      zona: data['zona'] ?? '',
      rol: data['rol'] ?? 'tecnico',
      activo: data['activo'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'nombre': nombre,
        'email': email,
        'numeroEmpleado': numeroEmpleado,
        'region': region,
        'zona': zona,
        'rol': rol,
        'activo': activo,
      };
}
