import 'package:flutter/material.dart';

class RecetaPage extends StatelessWidget {
  final Map<String, dynamic> consulta;
  const RecetaPage({super.key, required this.consulta});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200], // Fondo oscuro para simular hoja
      appBar: AppBar(
        title: const Text(
          'Receta Médica',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF329b80),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.print, color: Colors.white),
            onPressed: () {
              // Aquí iría el código para imprimir (usando la librería printing en un proyecto real)
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Función de impresión simulada'),
                  backgroundColor: Color(0xFF329b80),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: 600,
            constraints: const BoxConstraints(minHeight: 800),
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encabezado (Logo y Título)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.pets, size: 50, color: Color(0xFF329b80)),
                        SizedBox(width: 10),
                        Text(
                          'VetAngel',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF329b80),
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'RECETA MÉDICA',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Datos del paciente
                _buildLineaDato('Paciente:', consulta['mascota'] ?? ''),
                _buildLineaDato('Especie:', consulta['especie'] ?? ''),
                _buildLineaDato('Propietario:', consulta['propietario'] ?? ''),

                const SizedBox(height: 40),

                // Dx (Diagnóstico)
                const Text(
                  'Dx',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252b43),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  consulta['diagnostico'] ?? 'Sin diagnóstico registrado',
                  style: const TextStyle(fontSize: 18, height: 1.5),
                ),

                const SizedBox(height: 40),

                // Tx (Tratamiento)
                const Text(
                  'Tx',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252b43),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  consulta['tratamiento'] ?? 'Sin tratamiento registrado',
                  style: const TextStyle(fontSize: 18, height: 1.5),
                ),

                const SizedBox(height: 100),

                // Firma
                const Divider(thickness: 1, color: Colors.black),
                const Center(
                  child: Text(
                    'Firma y Sello del Médico Veterinario',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLineaDato(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Text(
            titulo,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(bottom: 5),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.black54, width: 1),
                ),
              ),
              child: Text(valor, style: const TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
