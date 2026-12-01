import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'formulario_cita.dart';
import 'package:intl/intl.dart';

class CitasAdminPage extends StatefulWidget {
  const CitasAdminPage({super.key});

  @override
  State<CitasAdminPage> createState() => _CitasAdminPageState();
}

class _CitasAdminPageState extends State<CitasAdminPage> {
  List<dynamic> _citas = [];
  bool _isLoading = true;
  DateTime _fechaSeleccionada = DateTime.now();

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/citas'
      : 'https://vetangel-api.onrender.com/api/citas';

  @override
  void initState() {
    super.initState();
    _cargarCitas();
  }

  Future<void> _cargarCitas() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        setState(() {
          _citas = jsonDecode(res.body);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _actualizarEstado(String id, String nuevoEstado) async {
    await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'estado': nuevoEstado}),
    );
    _cargarCitas();
  }

  // Filtramos las citas por la fecha seleccionada
  List<dynamic> get _citasDelDia {
    final fechaStr = DateFormat('yyyy-MM-dd').format(_fechaSeleccionada);
    return _citas.where((c) => c['fecha'] == fechaStr).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 15.0 : 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado con botón para nueva cita
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Agenda de Citas',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF252b43),
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  'Nueva Cita',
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
                    MaterialPageRoute(builder: (_) => const FormularioCita()),
                  );
                  if (result == true) _cargarCitas();
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Selector de fecha (Calendario) con botón de actualizar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: Color(0xFF329b80)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Citas del ${DateFormat('dd/MM/yyyy').format(_fechaSeleccionada)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                // BOTÓN DE ACTUALIZAR
                IconButton(
                  icon: const Icon(Icons.refresh, color: Color(0xFF329b80)),
                  tooltip: 'Actualizar Citas',
                  onPressed: () {
                    setState(() => _isLoading = true);
                    _cargarCitas();
                  },
                ),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _fechaSeleccionada,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                      locale: const Locale('es', 'ES'),
                    );
                    if (picked != null)
                      setState(() => _fechaSeleccionada = picked);
                  },
                  child: const Text('Cambiar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Lista de citas
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF329b80)),
                  )
                : _citasDelDia.isEmpty
                ? const Center(child: Text('No hay citas para este día.'))
                : ListView.builder(
                    itemCount: _citasDelDia.length,
                    itemBuilder: (context, index) {
                      final c = _citasDelDia[index];
                      Color colorEstado;
                      switch (c['estado']) {
                        case 'Confirmada':
                          colorEstado = Colors.green;
                          break;
                        case 'Atendida':
                          colorEstado = Colors.blue;
                          break;
                        case 'Cancelada':
                          colorEstado = Colors.red;
                          break;
                        default:
                          colorEstado = Colors.orange;
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${c['hora']} - ${c['mascota']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      c['estado'],
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.white,
                                      ),
                                    ),
                                    backgroundColor: colorEstado,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text('Dueño: ${c['propietario']}'),
                              Text('Motivo: ${c['motivo']}'),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (c['estado'] == 'Pendiente')
                                    ElevatedButton(
                                      onPressed: () => _actualizarEstado(
                                        c['_id'],
                                        'Confirmada',
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                      ),
                                      child: const Text(
                                        'Confirmar',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 8),
                                  if (c['estado'] == 'Confirmada')
                                    ElevatedButton(
                                      onPressed: () => _actualizarEstado(
                                        c['_id'],
                                        'Atendida',
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                      ),
                                      child: const Text(
                                        'Atender',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 8),
                                  if (c['estado'] != 'Atendida' &&
                                      c['estado'] != 'Cancelada')
                                    TextButton(
                                      onPressed: () => _actualizarEstado(
                                        c['_id'],
                                        'Cancelada',
                                      ),
                                      child: const Text(
                                        'Cancelar',
                                        style: TextStyle(color: Colors.red),
                                      ),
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
}
