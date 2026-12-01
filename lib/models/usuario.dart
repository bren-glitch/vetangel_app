class Usuario {
  final String id;
  final String nombre;
  final String email;
  final String rol;
  final String token;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
    required this.token,
  });

  // Mapeo del JSON que devuelve tu API de Node.js
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['_id'] ?? '',
      nombre: json['nombre'] ?? '',
      email: json['email'] ?? '',
      rol: json['rol'] ?? 'cliente',
      token: json['token'] ?? '',
    );
  }
}
