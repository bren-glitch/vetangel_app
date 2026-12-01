import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/producto.dart';

class ProductoViewModel extends ChangeNotifier {
  List<Producto> productos = [];
  bool isLoading = false;

  // La misma lógica de URL para Web y Android
  String get baseUrl => kIsWeb
      ? 'https://vetangel-api.onrender.com/api/products'
      : 'https://vetangel-api.onrender.com/api/products';

  Future<void> cargarProductos() async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        productos = data.map((item) => Producto.fromJson(item)).toList();
      }
    } catch (e) {
      print('Error al cargar productos: $e');
    }

    isLoading = false;
    notifyListeners();
  }
}
