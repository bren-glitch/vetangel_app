import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../viewmodels/login_viewmodel.dart';
import 'login_page.dart';

class HomeAuditor extends StatefulWidget {
  const HomeAuditor({super.key});

  @override
  State<HomeAuditor> createState() => _HomeAuditorState();
}

class _HomeAuditorState extends State<HomeAuditor> {
  int _selectedIndex = 0;
  List<dynamic> _usuarios = [];
  List<dynamic> _carritos = [];
  bool _isLoading = true;

  String get baseUrl =>
      kIsWeb ? 'https://vetangel-api.onrender.com/api' : 'https://vetangel-api.onrender.com/api';

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  Future<void> _cargarTodo() async {
    try {
      final resUsers = await http.get(Uri.parse('$baseUrl/auth/users'));
      final resCarts = await http.get(Uri.parse('$baseUrl/carts'));

      if (resUsers.statusCode == 200 && resCarts.statusCode == 200) {
        setState(() {
          _usuarios = jsonDecode(resUsers.body);
          _carritos = jsonDecode(resCarts.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Detecta si es una pantalla pequeña (celular)
    final isMobile = MediaQuery.of(context).size.width < 800;

    // Menú lateral unificado
    final menuLateral = Container(
      width: 250,
      color: Colors.white,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 30, horizontal: 20),
            child: Row(
              children: [
                Icon(Icons.pets, color: Color(0xFF329b80), size: 30),
                SizedBox(width: 10),
                Text(
                  'VetAngel.',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252b43),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _buildMenuItem(Icons.people, 'Usuarios', 0, context),
                _buildMenuItem(
                  Icons.receipt_long,
                  'Ventas (Carritos)',
                  1,
                  context,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () async {
                await context.read<LoginViewModel>().cerrarSesion();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      // Menú de hamburguesa en móvil
      drawer: isMobile ? Drawer(child: menuLateral) : null,
      appBar: isMobile
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: const IconThemeData(color: Color(0xFF329b80)),
              title: const Text(
                'VetAngel - Auditor',
                style: TextStyle(
                  color: Color(0xFF252b43),
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF329b80)),
            )
          : Row(
              children: [
                // En PC mostramos el menú fijo
                if (!isMobile) menuLateral,
                // Contenido
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(25.0),
                    child: _selectedIndex == 0
                        ? _buildUsuariosList()
                        : _buildCarritosList(),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    int index,
    BuildContext context,
  ) {
    final isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? const Color(0xFF329b80) : Colors.grey,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? const Color(0xFF329b80) : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        tileColor: isSelected ? const Color(0xFFe8f6f1) : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onTap: () {
          setState(() => _selectedIndex = index);
          // Si estamos en móvil, cerramos el menú al seleccionar
          if (MediaQuery.of(context).size.width < 800) Navigator.pop(context);
        },
      ),
    );
  }

  Widget _buildUsuariosList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Directorio de Usuarios',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF252b43),
          ),
        ),
        const Text(
          'Vista de solo lectura',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.builder(
            itemCount: _usuarios.length,
            itemBuilder: (context, index) {
              final user = _usuarios[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.person, color: Color(0xFF329b80)),
                  title: Text(user['nombre']),
                  subtitle: Text(user['email']),
                  trailing: Chip(
                    label: Text(
                      user['rol'].toUpperCase(),
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCarritosList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Historial de Ventas',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF252b43),
          ),
        ),
        const Text(
          'Vista de solo lectura',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),
        _carritos.isEmpty
            ? const Center(child: Text('Aún no hay ventas registradas.'))
            : Expanded(
                child: ListView.builder(
                  itemCount: _carritos.length,
                  itemBuilder: (context, index) {
                    final cart = _carritos[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ExpansionTile(
                        leading: const Icon(
                          Icons.shopping_bag,
                          color: Color(0xFF329b80),
                        ),
                        title: Text(
                          'Venta #${cart['_id'].toString().substring(18)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Total: \$${cart['total']} MXN'),
                        children: (cart['productos'] as List)
                            .map(
                              (prod) => ListTile(
                                title: Text(prod['titulo']),
                                trailing: Text('x${prod['cantidad']}'),
                              ),
                            )
                            .toList(),
                      ),
                    );
                  },
                ),
              ),
      ],
    );
  }
}
