import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'formulario_propietario.dart';

class PropietariosPage extends StatefulWidget {
  const PropietariosPage({super.key});

  @override
  State<PropietariosPage> createState() => _PropietariosPageState();
}

class _PropietariosPageState extends State<PropietariosPage> {
  List<dynamic> _propietarios = [];
  List<dynamic> _mascotas = [];
  List<dynamic> _pagos = [];
  bool _isLoading = true;
  String _busqueda = '';

  String get baseUrl =>
      kIsWeb ? 'https://vetangel-api.onrender.com/api' : 'https://vetangel-api.onrender.com/api';

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    try {
      final resUsers = await http.get(Uri.parse('$baseUrl/auth/users'));
      final resMascotas = await http.get(Uri.parse('$baseUrl/mascotas'));
      final resPagos = await http.get(Uri.parse('$baseUrl/carts'));

      if (resUsers.statusCode == 200 && resMascotas.statusCode == 200) {
        final todosUsers = jsonDecode(resUsers.body) as List;
        setState(() {
          _propietarios = todosUsers
              .where((u) => u['rol'] == 'cliente')
              .toList();
          _mascotas = jsonDecode(resMascotas.body);
          _pagos = resPagos.statusCode == 200 ? jsonDecode(resPagos.body) : [];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _eliminarPropietario(String id) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar propietario?'),
        content: const Text(
          'Esta acción eliminará al usuario, pero sus mascotas quedarán en el sistema.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await http.delete(Uri.parse('$baseUrl/auth/users/$id'));
      _cargarDatos();
    }
  }

  void _filtrar(String texto) {
    setState(() => _busqueda = texto);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    final filtrados = _propietarios.where((p) {
      final nombre = (p['nombre'] ?? '').toString().toLowerCase();
      final email = (p['email'] ?? '').toString().toLowerCase();
      final busquedaLower = _busqueda.toLowerCase();
      return nombre.contains(busquedaLower) || email.contains(busquedaLower);
    }).toList();

    return Padding(
      padding: EdgeInsets.all(isMobile ? 15.0 : 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Directorio de Propietarios',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF252b43),
            ),
          ),
          const Text(
            'Lista de clientes registrados en la clínica.',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 20),

          TextField(
            onChanged: _filtrar,
            decoration: InputDecoration(
              hintText: 'Buscar por nombre o correo...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF329b80)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF329b80)),
                  )
                : filtrados.isEmpty
                ? const Center(child: Text('No se encontraron propietarios.'))
                : ListView.builder(
                    itemCount: filtrados.length,
                    itemBuilder: (context, index) {
                      final p = filtrados[index];
                      final pId = p['_id'].toString();

                      // Filtramos las mascotas de este dueño
                      final misMascotas = _mascotas
                          .where(
                            (m) =>
                                (m['propietario'] ?? '')
                                    .toString()
                                    .toLowerCase() ==
                                (p['nombre'] ?? '').toString().toLowerCase(),
                          )
                          .toList();

                      // Calculamos el total gastado
                      double totalGastado = 0;
                      for (var pago in _pagos) {
                        if ((pago['usuario'] ?? '').toString().toLowerCase() ==
                            (p['nombre'] ?? '').toString().toLowerCase()) {
                          totalGastado +=
                              double.tryParse(pago['total'].toString()) ?? 0;
                        }
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFe5f5f0),
                            child: Text(
                              (p['nombre'] ?? 'S')[0].toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF329b80),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            p['nombre'] ?? 'Sin nombre',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF252b43),
                            ),
                          ),
                          subtitle: Text(
                            p['email'] ?? 'Sin correo',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(15.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Datos de contacto (Usamos Wrap para que no se desborde)
                                  Wrap(
                                    spacing: 15,
                                    runSpacing: 5,
                                    children: [
                                      if ((p['telefono'] ?? '')
                                          .toString()
                                          .isNotEmpty)
                                        Text(
                                          '📞 ${p['telefono']}',
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      if ((p['direccion'] ?? '')
                                          .toString()
                                          .isNotEmpty)
                                        Text(
                                          '📍 ${p['direccion']}',
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                    ],
                                  ),
                                  const Divider(height: 20),

                                  // Mascotas
                                  const Text(
                                    '🐾 Mascotas',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  misMascotas.isEmpty
                                      ? const Text(
                                          'No tiene mascotas registradas.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        )
                                      : Wrap(
                                          spacing: 10,
                                          runSpacing: 10,
                                          children: misMascotas.map((m) {
                                            return Chip(
                                              avatar:
                                                  (m['imagen'] != null &&
                                                      m['imagen'].isNotEmpty)
                                                  ? CircleAvatar(
                                                      backgroundImage:
                                                          MemoryImage(
                                                            base64Decode(
                                                              m['imagen'],
                                                            ),
                                                          ),
                                                    )
                                                  : const CircleAvatar(
                                                      child: Icon(
                                                        Icons.pets,
                                                        size: 15,
                                                      ),
                                                    ),
                                              label: Text(
                                                '${m['nombre']} (${m['especie']})',
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                  const Divider(height: 20),

                                  // Historial de compras
                                  Text(
                                    '💰 Total gastado: \$${totalGastado.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF329b80),
                                    ),
                                  ),

                                  const SizedBox(height: 15),

                                  // Acciones rápidas
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Colors.blueAccent,
                                        ),
                                        tooltip: 'Editar Propietario',
                                        onPressed: () async {
                                          final result = await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  FormularioPropietario(
                                                    propietarioExistente: p,
                                                  ),
                                            ),
                                          );
                                          if (result == true) _cargarDatos();
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.redAccent,
                                        ),
                                        tooltip: 'Eliminar Propietario',
                                        onPressed: () =>
                                            _eliminarPropietario(pId),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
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
