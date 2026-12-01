import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/login_viewmodel.dart';
import 'login_page.dart';
import 'catalogo_page.dart';
import 'consultas_page.dart';
import 'mascotas_admin_page.dart';
import 'citas_admin_page.dart';
import 'propietarios_page.dart';
import 'pagos_admin_page.dart'; // <-- NUEVO IMPORT

class HomeAdmin extends StatefulWidget {
  const HomeAdmin({super.key});

  @override
  State<HomeAdmin> createState() => _HomeAdminState();
}

class _HomeAdminState extends State<HomeAdmin> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    // LISTA DE PANTALLAS (El orden debe coincidir con los índices del menú)
    final List<Widget> pages = [
      const _DashboardContenido(), // 0
      const PropietariosPage(), // 1
      const MascotasAdminPage(), // 2
      const CitasAdminPage(), // 3
      const ConsultasPage(), // 4
      const CatalogoPage(), // 5
      const PagosAdminPage(), // 6 <-- NUEVA PANTALLA
    ];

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
                _buildMenuItem(Icons.dashboard, 'Panel principal', 0, context),
                _buildMenuItem(Icons.people, 'Propietarios', 1, context),
                _buildMenuItem(Icons.pets, 'Mascotas', 2, context),
                _buildMenuItem(Icons.calendar_today, 'Citas', 3, context),
                _buildMenuItem(Icons.medical_services, 'Consultas', 4, context),
                _buildMenuItem(
                  Icons.storefront,
                  'Tienda / Inventario',
                  5,
                  context,
                ),
                _buildMenuItem(
                  Icons.receipt_long,
                  'Pagos y recibos',
                  6,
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
          Expanded(child: pages[_selectedIndex]),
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

// DASHBOARD CON DISEÑO RESPONSIVO
class _DashboardContenido extends StatefulWidget {
  const _DashboardContenido();

  @override
  State<_DashboardContenido> createState() => _DashboardContenidoState();
}

class _DashboardContenidoState extends State<_DashboardContenido> {
  Map<String, dynamic> _stats = {
    'clientes': 0,
    'auditores': 0,
    'admins': 0,
    'productos': 0,
  };
  bool _isLoading = true;

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/auth/stats'
      : 'https://vetangel-api.onrender.com/api/auth/stats';

  @override
  void initState() {
    super.initState();
    _cargarStats();
  }

  Future<void> _cargarStats() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        setState(() {
          _stats = jsonDecode(res.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 15.0 : 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '¡Bienvenido a VetAngel!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF252b43),
            ),
          ),
          const Text(
            'Administra la información de tu clínica desde un solo lugar.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),

          // Tarjetas de estadísticas adaptables
          LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = constraints.maxWidth > 900 ? 4 : 2;
              double childAspectRatio = constraints.maxWidth > 600 ? 2.5 : 2.0;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: childAspectRatio,
                children: [
                  _buildStatCard(
                    'Clientes',
                    _stats['clientes'].toString(),
                    Icons.people,
                    Colors.green[100]!,
                    Colors.green[800]!,
                  ),
                  _buildStatCard(
                    'Productos',
                    _stats['productos'].toString(),
                    Icons.inventory,
                    Colors.purple[100]!,
                    Colors.purple[800]!,
                  ),
                  _buildStatCard(
                    'Admins',
                    _stats['admins'].toString(),
                    Icons.admin_panel_settings,
                    Colors.orange[100]!,
                    Colors.orange[800]!,
                  ),
                  _buildStatCard(
                    'Auditores',
                    _stats['auditores'].toString(),
                    Icons.visibility,
                    Colors.pink[100]!,
                    Colors.pink[800]!,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 30),
          const Text(
            'Distribución de Usuarios',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF252b43),
            ),
          ),
          const SizedBox(height: 15),
          _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF329b80)),
                )
              : Container(
                  height: isMobile ? 350 : 300,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 15,
                      ),
                    ],
                  ),
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: isMobile ? 40 : 60,
                      sections: [
                        PieChartSectionData(
                          value: (_stats['clientes'] as num).toDouble(),
                          color: Colors.green,
                          title: 'Clientes\n${_stats['clientes']}',
                          radius: isMobile ? 50 : 60,
                          titleStyle: TextStyle(
                            fontSize: isMobile ? 9 : 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        PieChartSectionData(
                          value: (_stats['admins'] as num).toDouble(),
                          color: Colors.orange,
                          title: 'Admins\n${_stats['admins']}',
                          radius: isMobile ? 50 : 60,
                          titleStyle: TextStyle(
                            fontSize: isMobile ? 9 : 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        PieChartSectionData(
                          value: (_stats['auditores'] as num).toDouble() == 0
                              ? 0.1
                              : (_stats['auditores'] as num).toDouble(),
                          color: Colors.pink,
                          title: 'Auditores\n${_stats['auditores']}',
                          radius: isMobile ? 50 : 60,
                          titleStyle: TextStyle(
                            fontSize: isMobile ? 9 : 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color bgColor,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                  overflow: TextOverflow.ellipsis,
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
