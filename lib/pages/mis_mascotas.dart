import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../viewmodels/login_viewmodel.dart';
import 'formulario_mascota.dart';

class MisMascotas extends StatefulWidget {
  const MisMascotas({super.key});

  @override
  State<MisMascotas> createState() => _MisMascotasState();
}

class _MisMascotasState extends State<MisMascotas> {
  List<dynamic> _mascotas = [];
  bool _isLoading = true;
  String _nombreCliente = '';

  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/mascotas'
      : 'https://vetangel-api.onrender.com/api/mascotas';

  @override
  void initState() {
    super.initState();
    // Obtenemos el nombre del cliente que inició sesión
    final loginVM = Provider.of<LoginViewModel>(context, listen: false);
    _nombreCliente =
        loginVM.nombreUsuario ?? 'Brenda Rivera'; // Fallback por si acaso
    _cargarMisMascotas();
  }

  Future<void> _cargarMisMascotas() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        final todas = jsonDecode(res.body) as List;
        setState(() {
          // Filtramos solo las mascotas de este cliente
          _mascotas = todas
              .where(
                (m) =>
                    (m['propietario'] ?? '').toString().toLowerCase() ==
                    _nombreCliente.toLowerCase(),
              )
              .toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mis Mascotas',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252b43),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.add_circle,
                    color: Color(0xFF329b80),
                    size: 35,
                  ),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FormularioMascota(
                          mascotaExistente: {'propietario': _nombreCliente},
                        ),
                      ),
                    );
                    if (result == true) _cargarMisMascotas();
                  },
                ),
              ],
            ),
            const Text(
              'Aquí puedes ver y administrar a tus compañeros.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF329b80),
                      ),
                    )
                  : _mascotas.isEmpty
                  ? const Center(child: Text('Aún no has registrado mascotas.'))
                  : GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: MediaQuery.of(context).size.width > 600
                            ? 3
                            : 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: _mascotas.length,
                      itemBuilder: (context, index) {
                        final m = _mascotas[index];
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
                          child: Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(15),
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
                                            size: 50,
                                            color: Color(0xFF329b80),
                                          ),
                                        ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m['nombre'] ?? 'Mascota',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF252b43),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            m['especie'] ?? '',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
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
                                        if (result == true)
                                          _cargarMisMascotas();
                                      },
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
      ),
    );
  }
}
