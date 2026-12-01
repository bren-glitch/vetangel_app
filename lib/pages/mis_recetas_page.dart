import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'receta_page.dart';
import 'recomendaciones_page.dart'; // <-- NUEVO IMPORT

class MisRecetasPage extends StatefulWidget {
  const MisRecetasPage({super.key});

  @override
  State<MisRecetasPage> createState() => _MisRecetasPageState();
}

class _MisRecetasPageState extends State<MisRecetasPage> {
  final _nombreController = TextEditingController();
  List<dynamic> _recetas = [];
  bool _isLoading = false;
  bool _buscado = false;

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/consultas/mis-recetas'
      : 'https://vetangel-api.onrender.com/api/consultas/mis-recetas';

  Future<void> _buscarRecetas() async {
    if (_nombreController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _buscado = true;
    });

    try {
      final res = await http.get(
        Uri.parse('$baseUrl/${_nombreController.text.trim()}'),
      );
      if (res.statusCode == 200) {
        setState(() {
          _recetas = jsonDecode(res.body);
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
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.receipt_long, size: 60, color: Color(0xFF329b80)),
            const SizedBox(height: 10),
            const Text(
              'Mis Recetas Médicas',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF252b43),
              ),
            ),
            const Text(
              'Ingresa tu nombre para ver las recetas de tus mascotas.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Buscador
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nombreController,
                    decoration: InputDecoration(
                      hintText: 'Tu nombre completo',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _buscarRecetas,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF329b80),
                    padding: const EdgeInsets.all(15),
                  ),
                  child: const Icon(Icons.search, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Resultados
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF329b80),
                      ),
                    )
                  : _buscado && _recetas.isEmpty
                  ? const Center(
                      child: Text('No se encontraron recetas para ese nombre.'),
                    )
                  : ListView.builder(
                      itemCount: _recetas.length,
                      itemBuilder: (context, index) {
                        final r = _recetas[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const Icon(
                              Icons.pets,
                              color: Color(0xFF329b80),
                            ),
                            title: Text(
                              r['mascota'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text('Fecha: ${r['fecha']}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // BOTÓN DE RECOMENDACIONES IA
                                IconButton(
                                  icon: const Icon(
                                    Icons.psychology,
                                    color: Color(0xFF329b80),
                                  ),
                                  tooltip: 'Recomendaciones IA',
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => RecomendacionesPage(
                                          diagnostico:
                                              r['diagnostico'] ??
                                              'Sin diagnóstico',
                                          especie: r['especie'] ?? 'perro',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RecetaPage(consulta: r),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
