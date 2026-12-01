import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'formulario_mascota.dart';

class MascotasAdminPage extends StatefulWidget {
  const MascotasAdminPage({super.key});

  @override
  State<MascotasAdminPage> createState() => _MascotasAdminPageState();
}

class _MascotasAdminPageState extends State<MascotasAdminPage> {
  List<dynamic> _mascotasOriginales = [];
  List<dynamic> _mascotasFiltradas = [];
  bool _isLoading = true;

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/mascotas'
      : 'https://vetangel-api.onrender.com/api/mascotas';

  @override
  void initState() {
    super.initState();
    _cargarMascotas();
  }

  Future<void> _cargarMascotas() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        setState(() {
          _mascotasOriginales = jsonDecode(res.body);
          _mascotasFiltradas = _mascotasOriginales;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _filtrar(String texto) {
    setState(() {
      if (texto.isEmpty) {
        _mascotasFiltradas = _mascotasOriginales;
      } else {
        _mascotasFiltradas = _mascotasOriginales.where((m) {
          final nombre = (m['nombre'] ?? '').toString().toLowerCase();
          final propietario = (m['propietario'] ?? '').toString().toLowerCase();
          final busquedaLower = texto.toLowerCase();
          return nombre.contains(busquedaLower) ||
              propietario.contains(busquedaLower);
        }).toList();
      }
    });
  }

  Future<void> _eliminarMascota(String id) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar mascota?'),
        content: const Text('Esta acción no se puede deshacer.'),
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
      await http.delete(Uri.parse('$baseUrl/$id'));
      _cargarMascotas();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Padding(
      padding: EdgeInsets.all(isMobile ? 15.0 : 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ENCABEZADO ADAPTATIVO
          isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Directorio de Mascotas',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF252b43),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Pacientes registrados.',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add, color: Colors.white),
                        label: const Text(
                          'Nueva Mascota',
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
                            MaterialPageRoute(
                              builder: (_) => const FormularioMascota(),
                            ),
                          );
                          if (result == true) _cargarMascotas();
                        },
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Directorio de Mascotas',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF252b43),
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Pacientes registrados en la clínica.',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text(
                        'Nueva Mascota',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF329b80),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FormularioMascota(),
                          ),
                        );
                        if (result == true) _cargarMascotas();
                      },
                    ),
                  ],
                ),
          const SizedBox(height: 20),

          // BUSCADOR
          TextField(
            onChanged: _filtrar,
            decoration: InputDecoration(
              hintText: 'Buscar por mascota o propietario...',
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

          // LISTA DE MASCOTAS ADAPTATIVA
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF329b80)),
                  )
                : _mascotasFiltradas.isEmpty
                ? const Center(child: Text('No hay mascotas registradas.'))
                : GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isMobile
                          ? 1
                          : (MediaQuery.of(context).size.width > 1100 ? 4 : 3),
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      // Ajustamos un poco más la proporción para que quepa todo
                      childAspectRatio: isMobile ? 2.8 : 0.75,
                    ),
                    itemCount: _mascotasFiltradas.length,
                    itemBuilder: (context, index) {
                      final m = _mascotasFiltradas[index];

                      // DISEÑO HORIZONTAL PARA CELULAR
                      if (isMobile) {
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Foto
                              ClipRRect(
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(15),
                                ),
                                child:
                                    m['imagen'] != null &&
                                        m['imagen'].isNotEmpty
                                    ? Image.memory(
                                        base64Decode(m['imagen']),
                                        width: 120,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 120,
                                        height: double.infinity,
                                        color: const Color(0xFFe5f5f0),
                                        child: const Icon(
                                          Icons.pets,
                                          size: 40,
                                          color: Color(0xFF329b80),
                                        ),
                                      ),
                              ),
                              // Datos (Ajustados para que no se desborden)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        m['nombre'] ?? 'Mascota',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: Color(0xFF252b43),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '${m['especie']} · ${m['raza']}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Dueño: ${m['propietario'] ?? 'Sin dueño'}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF329b80),
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      // Botones alineados a la derecha pero más pequeños y con menos espacio
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          InkWell(
                                            onTap: () async {
                                              final result =
                                                  await Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          FormularioMascota(
                                                            mascotaExistente: m,
                                                          ),
                                                    ),
                                                  );
                                              if (result == true)
                                                _cargarMascotas();
                                            },
                                            child: const Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 6.0,
                                              ),
                                              child: Icon(
                                                Icons.edit,
                                                size: 18,
                                                color: Colors.blueAccent,
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () =>
                                                _eliminarMascota(m['_id']),
                                            child: const Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 6.0,
                                              ),
                                              child: Icon(
                                                Icons.delete,
                                                size: 18,
                                                color: Colors.redAccent,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // DISEÑO VERTICAL PARA PC
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                                child:
                                    m['imagen'] != null &&
                                        m['imagen'].isNotEmpty
                                    ? Image.memory(
                                        base64Decode(m['imagen']),
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: double.infinity,
                                        color: const Color(0xFFe5f5f0),
                                        child: const Icon(
                                          Icons.pets,
                                          size: 60,
                                          color: Color(0xFF329b80),
                                        ),
                                      ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m['nombre'] ?? 'Mascota',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Color(0xFF252b43),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${m['especie']} · ${m['raza']}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Dueño: ${m['propietario'] ?? 'Sin dueño'}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF329b80),
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          size: 18,
                                          color: Colors.blueAccent,
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () async {
                                          final result = await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => FormularioMascota(
                                                mascotaExistente: m,
                                              ),
                                            ),
                                          );
                                          if (result == true) _cargarMascotas();
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          size: 18,
                                          color: Colors.redAccent,
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () =>
                                            _eliminarMascota(m['_id']),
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
