import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class FormularioPropietario extends StatefulWidget {
  final Map<String, dynamic>? propietarioExistente;
  const FormularioPropietario({super.key, this.propietarioExistente});

  @override
  State<FormularioPropietario> createState() => _FormularioPropietarioState();
}

class _FormularioPropietarioState extends State<FormularioPropietario> {
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _direccionController = TextEditingController();
  bool _isLoading = false;

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/auth/users'
      : 'https://vetangel-api.onrender.com/api/auth/users';

  @override
  void initState() {
    super.initState();
    if (widget.propietarioExistente != null) {
      final p = widget.propietarioExistente!;
      _nombreController.text = p['nombre'] ?? '';
      _emailController.text = p['email'] ?? '';
      _telefonoController.text = p['telefono'] ?? '';
      _direccionController.text = p['direccion'] ?? '';
    }
  }

  Future<void> _guardar() async {
    if (_nombreController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nombre y Correo son obligatorios'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      'nombre': _nombreController.text,
      'email': _emailController.text,
      'telefono': _telefonoController.text,
      'direccion': _direccionController.text,
    };

    try {
      final isEditing = widget.propietarioExistente != null;
      final id = isEditing
          ? widget.propietarioExistente!['_id'].toString()
          : '';

      final url = isEditing
          ? Uri.parse('$baseUrl/$id')
          : Uri.parse(
              '$baseUrl/register',
            ); // Reutilizamos el registro para crear

      // Si es edición usamos PUT, si es creación usamos POST al registro
      // (Ojo: el registro requiere contraseña, pero para el Admin crearemos uno rápido)
      final response = isEditing
          ? await http.put(
              url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(data),
            )
          : await http.post(
              url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                ...data,
                'password':
                    'vetangel123', // Contraseña por defecto para nuevos clientes
              }),
            );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) Navigator.pop(context, true);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${response.body}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de conexión: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.propietarioExistente != null;

    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      appBar: AppBar(
        title: Text(
          isEditing ? 'Editar Propietario' : 'Nuevo Propietario',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF329b80),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.person, size: 60, color: Color(0xFF329b80)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _telefonoController,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _direccionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Dirección',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _guardar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF329b80),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              isEditing
                                  ? 'Guardar Cambios'
                                  : 'Crear Propietario',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
