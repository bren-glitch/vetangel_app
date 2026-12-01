import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../viewmodels/producto_viewmodel.dart';
import '../viewmodels/login_viewmodel.dart';
import '../models/carrito.dart';
import 'formulario_producto.dart';
import 'detalle_producto_page.dart';

class CatalogoPage extends StatefulWidget {
  const CatalogoPage({super.key});

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/products'
      : 'https://vetangel-api.onrender.com/api/products';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductoViewModel>().cargarProductos();
    });
  }

  Future<void> _eliminarProducto(
    String id,
    ProductoViewModel productoVM,
  ) async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar producto?'),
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
      productoVM.cargarProductos();
    }
  }

  @override
  Widget build(BuildContext context) {
    final productoVM = Provider.of<ProductoViewModel>(context);
    final loginVM = Provider.of<LoginViewModel>(context);
    bool isAdmin = loginVM.rolActual == 'admin';
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Container(
      color: const Color(0xFFf7f8fc),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ENCABEZADO ADAPTATIVO
          Padding(
            padding: EdgeInsets.fromLTRB(
              isMobile ? 15 : 25,
              isMobile ? 15 : 25,
              isMobile ? 15 : 25,
              10,
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nuestros Productos',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF252b43),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Consiente a tu mascota con lo mejor.',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      if (isAdmin)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.add, color: Colors.white),
                            label: const Text(
                              'Nuevo Producto',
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
                                  builder: (_) => const FormularioProducto(),
                                ),
                              );
                              if (result == true) productoVM.cargarProductos();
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
                            'Nuestros Productos',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF252b43),
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Consiente a tu mascota con lo mejor.',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ],
                      ),
                      if (isAdmin)
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text(
                            'Nuevo Producto',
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
                                builder: (_) => const FormularioProducto(),
                              ),
                            );
                            if (result == true) productoVM.cargarProductos();
                          },
                        ),
                    ],
                  ),
          ),

          // CUADRÍCULA DE PRODUCTOS ADAPTATIVA
          Expanded(
            child: productoVM.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF329b80)),
                  )
                : productoVM.productos.isEmpty
                ? const Center(child: Text('No hay productos disponibles.'))
                : GridView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 15 : 25,
                      vertical: 15,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      // 1 columna en celular, 2 en tablet, 3 en PC
                      crossAxisCount: isMobile
                          ? 1
                          : (MediaQuery.of(context).size.width > 1100 ? 3 : 2),
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      // Proporción horizontal en celular para que quepa todo
                      childAspectRatio: isMobile ? 2.2 : 0.75,
                    ),
                    itemCount: productoVM.productos.length,
                    itemBuilder: (context, index) {
                      final producto = productoVM.productos[index];

                      // DISEÑO HORIZONTAL PARA CELULAR
                      if (isMobile) {
                        return InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DetalleProductoPage(producto: producto),
                              ),
                            );
                          },
                          child: Container(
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
                                  child: producto.imagen.isNotEmpty
                                      ? Image.network(
                                          producto.imagen,
                                          width: 130,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          width: 130,
                                          color: Colors.grey[100],
                                          child: const Icon(
                                            Icons.image,
                                            size: 40,
                                            color: Colors.grey,
                                          ),
                                        ),
                                ),
                                // Datos
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          producto.categoria.toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 9,
                                            color: Color(0xFF329b80),
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          producto.nombre,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF252b43),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 5),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '\$${producto.precio.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w900,
                                                color: Color(0xFF329b80),
                                              ),
                                            ),
                                            // Botón de carrito o admin
                                            if (!isAdmin)
                                              InkWell(
                                                onTap: () {
                                                  context
                                                      .read<CarritoViewModel>()
                                                      .agregarProducto(
                                                        producto.id,
                                                        producto.nombre,
                                                        producto.precio,
                                                      );
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        '${producto.nombre} agregado',
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      duration: const Duration(
                                                        seconds: 1,
                                                      ),
                                                      backgroundColor:
                                                          const Color(
                                                            0xFF329b80,
                                                          ),
                                                    ),
                                                  );
                                                },
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                child: Container(
                                                  padding: const EdgeInsets.all(
                                                    6,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFe5f5f0,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: const Icon(
                                                    Icons.add_shopping_cart,
                                                    color: Color(0xFF329b80),
                                                    size: 18,
                                                  ),
                                                ),
                                              )
                                            else
                                              Row(
                                                children: [
                                                  InkWell(
                                                    onTap: () async {
                                                      final result = await Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              FormularioProducto(
                                                                productoExistente:
                                                                    producto
                                                                        .toJson(),
                                                              ),
                                                        ),
                                                      );
                                                      if (result == true)
                                                        productoVM
                                                            .cargarProductos();
                                                    },
                                                    child: const Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 4.0,
                                                          ),
                                                      child: Icon(
                                                        Icons.edit,
                                                        size: 18,
                                                        color:
                                                            Colors.blueAccent,
                                                      ),
                                                    ),
                                                  ),
                                                  InkWell(
                                                    onTap: () =>
                                                        _eliminarProducto(
                                                          producto.id,
                                                          productoVM,
                                                        ),
                                                    child: const Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 4.0,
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
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      // DISEÑO VERTICAL PARA PC
                      return _buildProductCard(
                        context,
                        producto,
                        isAdmin,
                        productoVM,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    producto,
    bool isAdmin,
    ProductoViewModel productoVM,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalleProductoPage(producto: producto),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: producto.imagen.isNotEmpty
                    ? Image.network(
                        producto.imagen,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: Colors.grey[100],
                        child: const Icon(
                          Icons.image,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.categoria.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF329b80),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF252b43),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${producto.precio.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF329b80),
                        ),
                      ),
                      if (!isAdmin)
                        InkWell(
                          onTap: () {
                            context.read<CarritoViewModel>().agregarProducto(
                              producto.id,
                              producto.nombre,
                              producto.precio,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${producto.nombre} agregado',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor: const Color(0xFF329b80),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFe5f5f0),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.add_shopping_cart,
                              color: Color(0xFF329b80),
                              size: 20,
                            ),
                          ),
                        )
                      else
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blueAccent,
                                size: 22,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => FormularioProducto(
                                      productoExistente: producto.toJson(),
                                    ),
                                  ),
                                );
                                if (result == true)
                                  productoVM.cargarProductos();
                              },
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.redAccent,
                                size: 22,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () =>
                                  _eliminarProducto(producto.id, productoVM),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
