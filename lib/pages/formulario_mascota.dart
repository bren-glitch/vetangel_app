import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class FormularioMascota extends StatefulWidget {
  final Map<String, dynamic>? mascotaExistente;
  const FormularioMascota({super.key, this.mascotaExistente});

  @override
  State<FormularioMascota> createState() => _FormularioMascotaState();
}

class _FormularioMascotaState extends State<FormularioMascota> {
  final _nombreController = TextEditingController();
  final _especieController = TextEditingController();
  final _razaController = TextEditingController();
  final _edadController = TextEditingController();
  final _propietarioController = TextEditingController();
  final _telefonoController = TextEditingController();

  String _imagenBase64 = '';
  bool _isLoading = false;

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/mascotas'
      : 'https://vetangel-api.onrender.com/api/mascotas';

  @override
  void initState() {
    super.initState();
    if (widget.mascotaExistente != null) {
      final m = widget.mascotaExistente!;
      _nombreController.text = m['nombre'] ?? '';
      _especieController.text = m['especie'] ?? '';
      _razaController.text = m['raza'] ?? '';
      _edadController.text = m['edad'] ?? '';
      _propietarioController.text = m['propietario'] ?? '';
      _telefonoController.text = m['telefono'] ?? '';
      _imagenBase64 = m['imagen'] ?? '';
    }
  }

  Future<void> _seleccionarImagen() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => _imagenBase64 = base64Encode(bytes));
    }
  }

  Future<void> _guardar() async {
    if (_nombreController.text.isEmpty || _propietarioController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nombre y Propietario son obligatorios'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      'nombre': _nombreController.text,
      'especie': _especieController.text,
      'raza': _razaController.text,
      'edad': _edadController.text,
      'propietario': _propietarioController.text,
      'telefono': _telefonoController.text,
      'imagen': _imagenBase64,
    };

    try {
      // 🌟 AQUÍ ESTÁ LA CORRECCIÓN: Solo es edición si hay un _id válido
      final bool isEditing =
          widget.mascotaExistente != null &&
          widget.mascotaExistente!['_id'] != null;

      String idMascota = '';
      if (isEditing) {
        idMascota = widget.mascotaExistente!['_id'].toString();
      }

      final url = isEditing
          ? Uri.parse('$baseUrl/$idMascota')
          : Uri.parse(baseUrl);

      final response = isEditing
          ? await http.put(
              url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(data),
            )
          : await http.post(
              url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(data),
            );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) Navigator.pop(context, true);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error ${response.statusCode}: ${response.body}'),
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
    // El título cambia dinámicamente si hay ID o no
    final bool isEditing =
        widget.mascotaExistente != null &&
        widget.mascotaExistente!['_id'] != null;

    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      appBar: AppBar(
        title: Text(
          isEditing ? 'Editar Mascota' : 'Registrar Mascota',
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
            constraints: const BoxConstraints(maxWidth: 600),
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
                  GestureDetector(
                    onTap: _seleccionarImagen,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFFe5f5f0),
                        shape: BoxShape.circle,
                        image: _imagenBase64.isNotEmpty
                            ? DecorationImage(
                                image: MemoryImage(base64Decode(_imagenBase64)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _imagenBase64.isEmpty
                          ? const Icon(
                              Icons.add_a_photo,
                              size: 40,
                              color: Color(0xFF329b80),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Toca para subir/cambiar foto',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _especieController,
                          decoration: const InputDecoration(
                            labelText: 'Especie',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _razaController,
                          decoration: const InputDecoration(
                            labelText: 'Raza',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _edadController,
                          decoration: const InputDecoration(
                            labelText: 'Edad',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _propietarioController,
                          decoration: const InputDecoration(
                            labelText: 'Propietario *',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _telefonoController,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono',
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
                              isEditing ? 'Guardar Cambios' : 'Guardar Mascota',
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
