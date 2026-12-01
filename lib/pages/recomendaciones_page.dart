import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class RecomendacionesPage extends StatefulWidget {
  final String diagnostico;
  final String especie;
  const RecomendacionesPage({
    super.key,
    required this.diagnostico,
    required this.especie,
  });

  @override
  State<RecomendacionesPage> createState() => _RecomendacionesPageState();
}

class _RecomendacionesPageState extends State<RecomendacionesPage> {
  Map<String, dynamic>? _resultado;
  bool _isLoading = true;

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/ml/recomendar-diagnostico'
      : 'https://vetangel-api.onrender.com/api/ml/recomendar-diagnostico';

  @override
  void initState() {
    super.initState();
    _obtenerRecomendaciones();
  }

  Future<void> _obtenerRecomendaciones() async {
    try {
      final res = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'diagnostico': widget.diagnostico,
          'especie': widget.especie,
        }),
      );
      if (res.statusCode == 200) {
        setState(() {
          _resultado = jsonDecode(res.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      appBar: AppBar(
        title: const Text(
          'Recomendaciones IA',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF329b80),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF329b80)),
            )
          : _resultado == null
          ? const Center(child: Text('No hay recomendaciones disponibles.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Diagnóstico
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
                            'Diagnóstico: ${_resultado!['diagnostico']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF252b43),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Alimentos sugeridos
                  const Text(
                    '🍽️ Alimentos Recomendados',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF252b43),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if ((_resultado!['productosSugeridos'] as List).isEmpty)
                    const Text(
                      'No hay productos específicos en el catálogo, pero mantén su dieta habitual.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ...(_resultado!['productosSugeridos'] as List)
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
                              subtitle: Text('\$${prod['precio']} MXN'),
                            ),
                          ),
                        )
                        .toList(),
                  const SizedBox(height: 25),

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
                      border: Border.all(color: const Color(0xFFe8ebf2)),
                    ),
                    child: Text(
                      _resultado!['vitaminas'],
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF252b43),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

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
                      border: Border.all(color: const Color(0xFFFFCC80)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.restaurant, color: Colors.orange),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _resultado!['recetaCasera'],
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
    );
  }
}
