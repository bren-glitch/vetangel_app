import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart'; // <-- IMPORT PARA FORMATEAR FECHAS

class FormularioCita extends StatefulWidget {
  const FormularioCita({super.key});

  @override
  State<FormularioCita> createState() => _FormularioCitaState();
}

class _FormularioCitaState extends State<FormularioCita> {
  final _fechaController = TextEditingController();
  final _horaController = TextEditingController();
  final _motivoController = TextEditingController();
  String? _mascotaSeleccionada;
  List<dynamic> _mascotas = [];
  bool _isLoading = false;
  bool _cargandoMascotas = true;

  // Variable para guardar la fecha en formato YYYY-MM-DD internamente
  String _fechaParaBD = '';

  String get baseUrl =>
      kIsWeb ? 'https://vetangel-api.onrender.com/api' : 'https://vetangel-api.onrender.com/api';

  @override
  void initState() {
    super.initState();
    _cargarMascotas();
  }

  Future<void> _cargarMascotas() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/mascotas'));
      if (res.statusCode == 200) {
        setState(() {
          _mascotas = jsonDecode(res.body);
          _cargandoMascotas = false;
        });
      }
    } catch (e) {
      setState(() => _cargandoMascotas = false);
    }
  }

  Future<void> _guardar() async {
    if (_mascotaSeleccionada == null ||
        _fechaParaBD.isEmpty ||
        _horaController.text.isEmpty ||
        _motivoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Llena todos los campos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final mascota = _mascotas.firstWhere(
      (m) => m['nombre'] == _mascotaSeleccionada,
    );

    final data = {
      'mascotaId': mascota['_id'].toString(),
      'mascota': mascota['nombre'],
      'propietario': mascota['propietario'],
      'fecha': _fechaParaBD, // Enviamos la fecha en formato YYYY-MM-DD
      'hora': _horaController.text,
      'motivo': _motivoController.text,
      'estado': 'Pendiente',
    };

    try {
      final res = await http.post(
        Uri.parse('$baseUrl/citas'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (res.statusCode == 201) {
        if (mounted) Navigator.pop(context, true);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${res.body}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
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
          'Nueva Cita',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF329b80),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _cargandoMascotas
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
                        const Icon(
                          Icons.calendar_month,
                          size: 60,
                          color: Color(0xFF329b80),
                        ),
                        const SizedBox(height: 20),

                        // SELECTOR DE MASCOTA
                        DropdownButtonFormField<String>(
                          value: _mascotaSeleccionada,
                          decoration: const InputDecoration(
                            labelText: 'Mascota *',
                            border: OutlineInputBorder(),
                          ),
                          items: _mascotas
                              .map(
                                (m) => DropdownMenuItem<String>(
                                  value: m['nombre'],
                                  child: Text(
                                    '${m['nombre']} (${m['propietario']})',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _mascotaSeleccionada = val),
                        ),
                        const SizedBox(height: 15),

                        // SELECTOR DE FECHA
                        TextField(
                          controller: _fechaController,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Fecha *',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                              locale: const Locale('es', 'ES'),
                            );
                            if (picked != null) {
                              // Mostramos la fecha en formato DD/MM/YYYY
                              _fechaController.text = DateFormat(
                                'dd/MM/yyyy',
                              ).format(picked);
                              // Guardamos la fecha en formato YYYY-MM-DD para la BD
                              _fechaParaBD = DateFormat(
                                'yyyy-MM-dd',
                              ).format(picked);
                            }
                          },
                        ),
                        const SizedBox(height: 15),

                        // SELECTOR DE HORA
                        TextField(
                          controller: _horaController,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Hora *',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.access_time),
                          ),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (picked != null) {
                              // Formato HH:MM
                              _horaController.text =
                                  "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
                            }
                          },
                        ),
                        const SizedBox(height: 15),

                        // MOTIVO
                        TextField(
                          controller: _motivoController,
                          decoration: const InputDecoration(
                            labelText: 'Motivo *',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 25),

                        // BOTÓN GUARDAR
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
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    'Agendar Cita',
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
