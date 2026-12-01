import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'recibo_page.dart'; // Lo crearemos abajo

class PagosAdminPage extends StatefulWidget {
  const PagosAdminPage({super.key});

  @override
  State<PagosAdminPage> createState() => _PagosAdminPageState();
}

class _PagosAdminPageState extends State<PagosAdminPage> {
  List<dynamic> _pagos = [];
  bool _isLoading = true;
  DateTime _fechaSeleccionada = DateTime.now();

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/carts'
      : 'https://vetangel-api.onrender.com/api/carts';

  @override
  void initState() {
    super.initState();
    _cargarPagos();
  }

  Future<void> _cargarPagos() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        setState(() {
          _pagos = jsonDecode(res.body);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // Filtramos los pagos por la fecha seleccionada
  List<dynamic> get _pagosDelDia {
    final fechaStr = DateFormat('yyyy-MM-dd').format(_fechaSeleccionada);
    return _pagos.where((p) {
      // Asumiendo que el pago tiene un campo 'fecha' o 'fechaRegistro'
      final fechaPago = (p['fecha'] ?? p['fechaRegistro'] ?? '')
          .toString()
          .split('T')[0];
      return fechaPago == fechaStr;
    }).toList();
  }

  // Sumamos el total de ingresos del día
  double get _totalIngresos {
    double total = 0;
    for (var p in _pagosDelDia) {
      total += double.tryParse(p['total'].toString()) ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 15.0 : 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pagos y Recibos',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF252b43),
            ),
          ),
          const Text(
            'Consulta el historial de ventas y el corte de caja.',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 20),

          // Selector de fecha (Calendario)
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
                    'Corte del ${DateFormat('dd/MM/yyyy').format(_fechaSeleccionada)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Color(0xFF329b80)),
                  onPressed: () {
                    setState(() => _isLoading = true);
                    _cargarPagos();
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

          // Tarjetas de resumen (Corte de Caja)
          Row(
            children: [
              Expanded(
                child: _buildResumenCard(
                  'Ingresos del Día',
                  '\$${_totalIngresos.toStringAsFixed(2)}',
                  Icons.attach_money,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _buildResumenCard(
                  'Ventas Realizadas',
                  '${_pagosDelDia.length}',
                  Icons.shopping_bag,
                  Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Lista de transacciones
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF329b80)),
                  )
                : _pagosDelDia.isEmpty
                ? const Center(
                    child: Text('No hay ventas registradas para este día.'),
                  )
                : ListView.builder(
                    itemCount: _pagosDelDia.length,
                    itemBuilder: (context, index) {
                      final p = _pagosDelDia[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFe5f5f0),
                            child: Icon(
                              Icons.receipt,
                              color: Color(0xFF329b80),
                            ),
                          ),
                          title: Text(
                            'Venta #${p['_id'].toString().substring(18)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Cliente: ${p['usuario'] ?? 'Mostrador'}',
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${p['total']} MXN',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF329b80),
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 12,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReciboPage(pago: p),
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
    );
  }

  Widget _buildResumenCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252b43),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
