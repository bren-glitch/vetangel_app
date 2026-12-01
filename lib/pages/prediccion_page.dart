import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../viewmodels/login_viewmodel.dart';

class PrediccionPage extends StatefulWidget {
  const PrediccionPage({super.key});

  @override
  State<PrediccionPage> createState() => _PrediccionPageState();
}

class _PrediccionPageState extends State<PrediccionPage> {
  List<dynamic> _misMascotas = [];
  String? _mascotaSeleccionada;
  Map<String, dynamic>? _resultadoIA;
  bool _isLoading = true;
  bool _analizando = false;
  String _nombreCliente = '';

  String get mascotasUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/mascotas'
      : 'https://vetangel-api.onrender.com/api/mascotas';
  String get iaUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/ml/recomendar-diagnostico'
      : 'https://vetangel-api.onrender.com/api/ml/recomendar-diagnostico';
  String get consultaUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/consultas/ultima-consulta'
      : 'https://vetangel-api.onrender.com/api/consultas/ultima-consulta';

  @override
  void initState() {
    super.initState();
    final loginVM = Provider.of<LoginViewModel>(context, listen: false);
    _nombreCliente = loginVM.nombreUsuario ?? 'Brenda Rivera';
    _cargarMascotas();
  }

  Future<void> _cargarMascotas() async {
    try {
      final res = await http.get(Uri.parse(mascotasUrl));
      if (res.statusCode == 200) {
        final todas = jsonDecode(res.body) as List;
        setState(() {
          _misMascotas = todas
              .where(
                (m) =>
                    (m['propietario'] ?? '').toString().toLowerCase() ==
                    _nombreCliente.toLowerCase(),
              )
              .toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _analizarMascota() async {
    if (_mascotaSeleccionada == null) return;

    setState(() {
      _analizando = true;
      _resultadoIA = null;
    });

    try {
      // 1. Buscar la última consulta de esa mascota
      final resConsulta = await http.get(
        Uri.parse('$consultaUrl/$_mascotaSeleccionada'),
      );

      if (resConsulta.statusCode == 200) {
        final consulta = jsonDecode(resConsulta.body);
        final diagnostico = consulta['diagnostico'] ?? 'Sin diagnóstico';
        final especie = consulta['especie'] ?? 'perro';

        // 2. Enviar el diagnóstico a la IA
        final resIA = await http.post(
          Uri.parse(iaUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'diagnostico': diagnostico, 'especie': especie}),
        );

        if (resIA.statusCode == 200) {
          setState(() {
            _resultadoIA = jsonDecode(resIA.body);
            _analizando = false;
          });
        } else {
          setState(() => _analizando = false);
          _mostrarError('Error al generar recomendaciones');
        }
      } else {
        setState(() => _analizando = false);
        _mostrarError('Esta mascota no tiene consultas registradas aún.');
      }
    } catch (e) {
      setState(() => _analizando = false);
      _mostrarError('Error de conexión');
    }
  }

  void _mostrarError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      appBar: AppBar(
        title: const Text(
          'Asistente IA VetAngel',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF329b80),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF329b80)),
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selecciona a tu mascota',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF252b43),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_misMascotas.isEmpty)
                    const Text(
                      'No tienes mascotas registradas. Agrega una primero.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    DropdownButtonFormField<String>(
                      value: _mascotaSeleccionada,
                      decoration: const InputDecoration(
                        labelText: 'Mascota',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: _misMascotas.map((m) {
                        return DropdownMenuItem<String>(
                          value: m['nombre'],
                          child: Text('${m['nombre']} (${m['especie']})'),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setState(() => _mascotaSeleccionada = val),
                    ),

                  const SizedBox(height: 20),

                  if (_mascotaSeleccionada != null)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _analizando ? null : _analizarMascota,
                        icon: const Icon(Icons.psychology, color: Colors.white),
                        label: _analizando
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Generar Recomendaciones IA',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF329b80),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Resultados
                  if (_resultadoIA != null)
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: const Color(0xFFe5f5f0),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.medical_services,
                                    color: Color(0xFF329b80),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Diagnóstico: ${_resultadoIA!['diagnostico']}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF252b43),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Productos
                            const Text(
                              '🍽️ Alimentos Recomendados',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF252b43),
                              ),
                            ),
                            const SizedBox(height: 10),
                            if ((_resultadoIA!['productosSugeridos'] as List)
                                .isEmpty)
                              const Text(
                                'No hay productos específicos en el catálogo.',
                                style: TextStyle(color: Colors.grey),
                              )
                            else
                              ...(_resultadoIA!['productosSugeridos'] as List)
                                  .map(
                                    (prod) => Card(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      child: ListTile(
                                        leading: const Icon(
                                          Icons.shopping_bag,
                                          color: Color(0xFF329b80),
                                        ),
                                        title: Text(
                                          prod['nombre'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '\$${prod['precio']} MXN',
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),

                            const SizedBox(height: 20),

                            // Vitaminas
                            const Text(
                              '💊 Vitaminas / Suplementos',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF252b43),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: const Color(0xFFe8ebf2),
                                ),
                              ),
                              child: Text(
                                _resultadoIA!['vitaminas'],
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF252b43),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Receta casera
                            const Text(
                              '👩‍🍳 Receta Casera Sugerida',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF252b43),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3E0),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: const Color(0xFFFFCC80),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.restaurant,
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _resultadoIA!['recetaCasera'],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF252b43),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
