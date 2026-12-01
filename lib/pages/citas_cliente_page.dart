import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../viewmodels/login_viewmodel.dart';
import 'formulario_cita_cliente.dart';

class CitasClientePage extends StatefulWidget {
  const CitasClientePage({super.key});

  @override
  State<CitasClientePage> createState() => _CitasClientePageState();
}

class _CitasClientePageState extends State<CitasClientePage> {
  List<dynamic> _misCitas = [];
  bool _isLoading = true;
  String _nombreCliente = '';

  // URL para obtener las citas del cliente
  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/citas/propietario'
      : 'https://vetangel-api.onrender.com/api/citas/propietario';

  // URL para actualizar una cita (sin el /propietario)
  String get baseUrlUpdate => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/citas'
      : 'https://vetangel-api.onrender.com/api/citas';

  @override
  void initState() {
    super.initState();
    final loginVM = Provider.of<LoginViewModel>(context, listen: false);
    _nombreCliente = loginVM.nombreUsuario ?? 'Brenda Rivera';
    _cargarMisCitas();
  }

  Future<void> _cargarMisCitas() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/$_nombreCliente'));
      if (res.statusCode == 200) {
        setState(() {
          _misCitas = jsonDecode(res.body);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _cancelarCita(String id) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Cancelar cita?'),
        content: const Text('¿Estás seguro de que deseas cancelar esta cita?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Sí, cancelar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // 🌟 USAMOS baseUrlUpdate PARA QUE NO LLEVE EL /propietario
      await http.put(
        Uri.parse('$baseUrlUpdate/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'estado': 'Cancelada'}),
      );
      _cargarMisCitas();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      appBar: AppBar(
        title: const Text(
          'Mis Citas',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF329b80),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FormularioCitaCliente(),
                ),
              );
              if (result == true) _cargarMisCitas();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF329b80)),
            )
          : Padding(
              padding: EdgeInsets.all(isMobile ? 15.0 : 30.0),
              child: _misCitas.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 80,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 20),
                          Text(
                            'No tienes citas agendadas.',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _misCitas.length,
                      itemBuilder: (context, index) {
                        final c = _misCitas[index];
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
                          margin: const EdgeInsets.only(bottom: 12),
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
                                      '${c['fecha']} - ${c['hora']}',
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
                                const SizedBox(height: 10),
                                Text(
                                  'Mascota: ${c['mascota']}',
                                  style: const TextStyle(fontSize: 15),
                                ),
                                Text(
                                  'Motivo: ${c['motivo']}',
                                  style: const TextStyle(fontSize: 15),
                                ),
                                if (c['estado'] == 'Pendiente' ||
                                    c['estado'] == 'Confirmada')
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      icon: const Icon(
                                        Icons.cancel,
                                        color: Colors.red,
                                        size: 18,
                                      ),
                                      label: const Text(
                                        'Cancelar Cita',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                      onPressed: () => _cancelarCita(c['_id']),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
