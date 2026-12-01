import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'formulario_consulta.dart';
import 'receta_page.dart';

class ConsultasPage extends StatefulWidget {
  const ConsultasPage({super.key});

  @override
  State<ConsultasPage> createState() => _ConsultasPageState();
}

class _ConsultasPageState extends State<ConsultasPage> {
  List<dynamic> _consultasOriginales = [];
  List<dynamic> _consultasFiltradas = [];
  bool _isLoading = true;
  String _busqueda = '';

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/consultas'
      : 'https://vetangel-api.onrender.com/api/consultas';

  @override
  void initState() {
    super.initState();
    _cargarConsultas();
  }

  Future<void> _cargarConsultas() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        setState(() {
          _consultasOriginales = jsonDecode(res.body);
          _consultasFiltradas = _consultasOriginales;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _filtrarConsultas(String texto) {
    setState(() {
      _busqueda = texto;
      if (texto.isEmpty) {
        _consultasFiltradas = _consultasOriginales;
      } else {
        _consultasFiltradas = _consultasOriginales.where((c) {
          final propietario = (c['propietario'] ?? '').toString().toLowerCase();
          final busquedaLower = texto.toLowerCase();
          return propietario.contains(busquedaLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 15.0 : 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ENCABEZADO ADAPTATIVO
          isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Expedientes Clínicos',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF252b43),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Busca el historial de tus pacientes.',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text(
                          'Nueva Consulta',
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF329b80),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FormularioConsulta(),
                            ),
                          );
                          if (result == true) _cargarConsultas();
                        },
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Expedientes Clínicos',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF252b43),
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Busca el historial de tus pacientes.',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text(
                        'Nueva Consulta',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF329b80),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FormularioConsulta(),
                          ),
                        );
                        if (result == true) _cargarConsultas();
                      },
                    ),
                  ],
                ),
          const SizedBox(height: 20),

          // BARRA DE BÚSQUEDA
          TextField(
            onChanged: _filtrarConsultas,
            decoration: InputDecoration(
              hintText: 'Buscar por nombre del propietario...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF329b80)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 20),

          // LISTA DE CONSULTAS
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF329b80)),
                  )
                : _consultasFiltradas.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    itemCount: _consultasFiltradas.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final c = _consultasFiltradas[index];
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: const BorderSide(color: Color(0xFFe8ebf2)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: const Color(0xFFe5f5f0),
                                    child: const Icon(
                                      Icons.pets,
                                      color: Color(0xFF329b80),
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${c['mascota'] ?? 'Mascota'} (${c['propietario'] ?? 'Sin dueño'})',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Color(0xFF252b43),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Fecha: ${c['fecha'] ?? ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Dx: ${c['diagnostico'] ?? 'Sin diagnóstico'}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF252b43),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Chip(
                                    label: const Text(
                                      'Atendida',
                                      style: TextStyle(fontSize: 10),
                                    ),
                                    backgroundColor: const Color(0xFFe8f6f1),
                                    padding: EdgeInsets.zero,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.receipt_long,
                                          color: Color(0xFF329b80),
                                          size: 20,
                                        ),
                                        tooltip: 'Ver Receta',
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  RecetaPage(consulta: c),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: const BoxDecoration(
              color: Color(0xFFe5f5f0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.folder_shared,
              size: 60,
              color: Color(0xFF329b80),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _busqueda.isEmpty
                ? 'No hay expedientes registrados'
                : 'No se encontraron resultados para "$_busqueda"',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF252b43),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            _busqueda.isEmpty
                ? 'Las consultas médicas aparecerán aquí.'
                : 'Intenta buscar con otro nombre.',
            style: const TextStyle(color: Colors.grey, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
