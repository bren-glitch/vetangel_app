import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class FormularioProducto extends StatefulWidget {
  final Map<String, dynamic>? productoExistente;
  const FormularioProducto({super.key, this.productoExistente});

  @override
  State<FormularioProducto> createState() => _FormularioProductoState();
}

class _FormularioProductoState extends State<FormularioProducto> {
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _categoriaController = TextEditingController();
  final _imagenController = TextEditingController();

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/products'
      : 'https://vetangel-api.onrender.com/api/products';

  @override
  void initState() {
    super.initState();
    if (widget.productoExistente != null) {
      _nombreController.text = widget.productoExistente!['nombre'];
      _precioController.text = widget.productoExistente!['precio'].toString();
      _categoriaController.text = widget.productoExistente!['categoria'];
      _imagenController.text = widget.productoExistente!['imagen'] ?? '';
    }
  }

  Future<void> _guardar() async {
    final data = {
      "nombre": _nombreController.text,
      "precio": double.parse(_precioController.text),
      "categoria": _categoriaController.text,
      "imagen": _imagenController.text,
    };

    final url = widget.productoExistente == null
        ? Uri.parse(baseUrl)
        : Uri.parse('$baseUrl/${widget.productoExistente!['_id']}');

    final response = widget.productoExistente == null
        ? await http.post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data),
          )
        : await http.put(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data),
          );

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (mounted)
        Navigator.pop(context, true); // Regresa y avisa que hubo cambios
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.productoExistente == null
              ? 'Nuevo Producto'
              : 'Editar Producto',
        ),
        backgroundColor: const Color(0xFF329b80),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre del producto',
              ),
            ),
            TextField(
              controller: _precioController,
              decoration: const InputDecoration(labelText: 'Precio'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _categoriaController,
              decoration: const InputDecoration(labelText: 'Categoría'),
            ),
            TextField(
              controller: _imagenController,
              decoration: const InputDecoration(labelText: 'URL de la Imagen'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _guardar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF329b80),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                'Guardar Producto',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
