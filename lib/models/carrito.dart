import 'package:flutter/foundation.dart';

class ItemCarrito {
  final String productId;
  final String titulo;
  final double precio;
  int cantidad;

  ItemCarrito({
    required this.productId,
    required this.titulo,
    required this.precio,
    this.cantidad = 1,
  });
}

class CarritoViewModel extends ChangeNotifier {
  final Map<String, ItemCarrito> _items = {};

  Map<String, ItemCarrito> get items => _items;

  double get total =>
      _items.values.fold(0, (sum, item) => sum + (item.precio * item.cantidad));

  void agregarProducto(String id, String titulo, double precio) {
    if (_items.containsKey(id)) {
      _items[id]!.cantidad++; // Si ya existe, suma cantidad (US09 Escenario 2)
    } else {
      _items[id] = ItemCarrito(productId: id, titulo: titulo, precio: precio);
    }
    notifyListeners();
  }

  void quitarProducto(String id) {
    if (_items.containsKey(id)) {
      if (_items[id]!.cantidad > 1) {
        _items[id]!.cantidad--; // Resta cantidad
      } else {
        _items.remove(id); // Si llega a 0, lo elimina (US10 Escenario 2)
      }
      notifyListeners();
    }
  }

  void vaciarCarrito() {
    _items.clear();
    notifyListeners();
  }
}
