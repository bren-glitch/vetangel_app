import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/login_viewmodel.dart';
import 'login_page.dart';
import 'catalogo_page.dart';
import 'carrito_page.dart';
import 'mis_mascotas.dart';
import 'prediccion_page.dart';
import 'mis_recetas_page.dart';
import 'mis_datos_page.dart';
import 'citas_cliente_page.dart';

class HomeCliente extends StatefulWidget {
  const HomeCliente({super.key});

  @override
  State<HomeCliente> createState() => _HomeClienteState();
}

class _HomeClienteState extends State<HomeCliente> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const CatalogoPage(), // 0
    const MisMascotas(), // 1
    const CitasClientePage(), // 2 <-- AQUÍ ESTÁ EL CAMBIO
    const CarritoPage(), // 3
    const PrediccionPage(), // 4
    const MisRecetasPage(), // 5
     const MisDatosPage(), // 6 <-- NUEVA PANTALLA
  ];

  @override
  Widget build(BuildContext context) {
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
                _buildMenuItem(
                  Icons.storefront,
                  'Tienda / Catálogo',
                  0,
                  context,
                ),
                _buildMenuItem(Icons.pets, 'Mis Mascotas', 1, context),
                _buildMenuItem(Icons.calendar_today, 'Mis Citas', 2, context),
                _buildMenuItem(Icons.shopping_cart, 'Mi Carrito', 3, context),
                _buildMenuItem(Icons.psychology, 'Asistente IA', 4, context),
                _buildMenuItem(Icons.receipt_long, 'Mis Recetas', 5, context),
                _buildMenuItem(Icons.person,'Mis Datos', 6, context,), // <-- NUEVA OPCIÓN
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
                'VetAngel',
                style: TextStyle(
                  color: Color(0xFF252b43),
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      body: Row(
        children: [
          if (!isMobile) menuLateral,
          Expanded(child: _pages[_selectedIndex]),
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
          if (MediaQuery.of(context).size.width < 800) Navigator.pop(context);
        },
      ),
    );
  }
}
