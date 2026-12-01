import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/carrito.dart';
import '../models/producto.dart';

class DetalleProductoPage extends StatelessWidget {
  final Producto producto;

  const DetalleProductoPage({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf7f8fc),
      appBar: AppBar(
        title: const Text(
          'Detalle del Producto',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF329b80),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Imagen Grande
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: producto.imagen.isNotEmpty
                      ? Image.network(
                          producto.imagen,
                          width: double.infinity,
                          height: 350,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: double.infinity,
                          height: 350,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image, size: 100),
                        ),
                ),
                const SizedBox(height: 25),

                // Categoría
                Text(
                  producto.categoria.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF329b80),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 5),

                // Nombre
                Text(
                  producto.nombre,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252b43),
                  ),
                ),
                const SizedBox(height: 15),

                // Precio
                Text(
                  '\$${producto.precio.toStringAsFixed(2)} MXN',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF329b80),
                  ),
                ),
                const SizedBox(height: 20),

                // Descripción genérica (ya que no la tenemos en la BD, ponemos una de relleno)
                const Text(
                  'Descripción del producto:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Este producto ha sido cuidadosamente seleccionado por VetAngel para garantizar la salud y el bienestar de tu mascota. Contiene los nutrientes esenciales y está fabricado con materiales de la más alta calidad.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 30),

                // Botones (solo si es cliente, porque el admin ya los tiene en la tarjeta)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    icon: const Icon(
                      Icons.add_shopping_cart,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Agregar al Carrito',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF329b80),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      context.read<CarritoViewModel>().agregarProducto(
                        producto.id,
                        producto.nombre,
                        producto.precio,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Producto agregado al carrito'),
                          backgroundColor: Color(0xFF329b80),
                        ),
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
}
