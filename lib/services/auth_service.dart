import 'dart:convert';
import 'package:flutter/foundation.dart'; // <-- IMPORTANTE para detectar la web
import 'package:http/http.dart' as http;
import '../models/usuario.dart';

class AuthService {
  // Esta línea detecta si estás en Chrome o en un celular/emulador
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api/auth'; // Para Chrome
    } else {
      return 'http://10.0.2.2:3000/api/auth'; // Para Android/Emulador
    }
  }

  static Future<Usuario?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Usuario.fromJson(data);
      } else {
        return null; // Credenciales incorrectas
      }
    } catch (e) {
      print('Error de red: $e');
      return null; // Error de conexión
    }
  }
}
