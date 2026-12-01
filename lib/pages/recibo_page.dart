import 'package:flutter/material.dart';

class ReciboPage extends StatelessWidget {
  final Map<String, dynamic> pago;
  const ReciboPage({super.key, required this.pago});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      appBar: AppBar(
        title: const Text(
          'Detalle del Recibo',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF329b80),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.pets, size: 50, color: Color(0xFF329b80)),
                const Text(
                  'VetAngel',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF329b80),
                  ),
                ),
                const Text(
                  'RECIBO DE PAGO',
                  style: TextStyle(
                    letterSpacing: 2,
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const Divider(height: 30),

                _buildLinea(
                  'Folio',
                  '#${pago['_id'].toString().substring(18)}',
                ),
                _buildLinea('Cliente', pago['usuario'] ?? 'Mostrador'),
                _buildLinea('Total', '\$${pago['total']} MXN'),
                const Divider(height: 30),

                const Text(
                  'Productos / Servicios',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...(pago['productos'] as List)
                    .map(
                      (prod) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(prod['titulo'] ?? 'Producto'),
                            Text('x${prod['cantidad']} - \$${prod['precio']}'),
                          ],
                        ),
                      ),
                    )
                    .toList(),

                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.print, color: Colors.white),
                    label: const Text(
                      'Imprimir Recibo',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF329b80),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      // Aquí iría la función de impresión
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Impresión simulada')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLinea(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(titulo, style: const TextStyle(color: Colors.grey)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
