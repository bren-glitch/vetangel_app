import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../viewmodels/login_viewmodel.dart';

class MisDatosPage extends StatefulWidget {
  const MisDatosPage({super.key});

  @override
  State<MisDatosPage> createState() => _MisDatosPageState();
}

class _MisDatosPageState extends State<MisDatosPage> {
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _direccionController = TextEditingController();
  bool _isLoading = false;
  bool _cargandoDatos = true;
  String _idUsuario = '';

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/auth/users'
      : 'https://vetangel-api.onrender.com/api/auth/users';

  @override
  void initState() {
    super.initState();
    _cargarMisDatos();
  }

  Future<void> _cargarMisDatos() async {
    final loginVM = Provider.of<LoginViewModel>(context, listen: false);
    final nombre = loginVM.nombreUsuario ?? '';

    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        final usuarios = jsonDecode(res.body) as List;
        // Buscamos el usuario que coincida con el nombre logueado
        final miUsuario = usuarios.firstWhere(
          (u) =>
              (u['nombre'] ?? '').toString().toLowerCase() ==
              nombre.toLowerCase(),
          orElse: () => null,
        );

        if (miUsuario != null) {
          setState(() {
            _idUsuario = miUsuario['_id'].toString();
            _nombreController.text = miUsuario['nombre'] ?? '';
            _emailController.text = miUsuario['email'] ?? '';
            _telefonoController.text = miUsuario['telefono'] ?? '';
            _direccionController.text = miUsuario['direccion'] ?? '';
            _cargandoDatos = false;
          });
        } else {
          setState(() => _cargandoDatos = false);
        }
      }
    } catch (e) {
      setState(() => _cargandoDatos = false);
    }
  }

  Future<void> _guardarDatos() async {
    if (_nombreController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nombre y Correo son obligatorios'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validación de ID
    if (_idUsuario.isEmpty || _idUsuario == 'null') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Error: No se encontró tu ID de usuario. Cierra sesión y vuelve a entrar.',
          ),
          backgroundColor: Colors.orange,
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
      final response = await http.put(
        Uri.parse('$baseUrl/$_idUsuario'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Datos actualizados correctamente!'),
              backgroundColor: Color(0xFF329b80),
            ),
          );
          // NO cerramos la pantalla para que el usuario vea que se guardó
        }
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
    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      appBar: AppBar(
        title: const Text(
          'Mis Datos Personales',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF329b80),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _cargandoDatos
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF329b80)),
            )
          : Center(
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
                        const CircleAvatar(
                          radius: 40,
                          backgroundColor: Color(0xFFe5f5f0),
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: Color(0xFF329b80),
                          ),
                        ),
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
                            onPressed: _isLoading ? null : _guardarDatos,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF329b80),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    'Guardar Cambios',
                                    style: TextStyle(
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
