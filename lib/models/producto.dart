class Producto {
  final String id;
  final String nombre;
  final double precio;
  final String categoria;
  final String imagen;

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.categoria,
    required this.imagen,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['_id'] ?? '',
      nombre: json['nombre'] ?? '',
      precio: (json['precio'] ?? 0).toDouble(),
      categoria: json['categoria'] ?? '',
      imagen: json['imagen'] ?? '',
    );
  }

  // ESTA ES LA FUNCIÓN QUE FALTABA
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'nombre': nombre,
      'precio': precio,
      'categoria': categoria,
      'imagen': imagen,
    };
  }
}
