import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

class LoginViewModel extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;
  String? rolActual;
  String? nombreUsuario;

   Future<bool> hacerLogin(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      errorMessage = 'Por favor, llena todos los campos';
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final usuario = await AuthService.login(email, password);

    if (usuario != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', usuario.token);
      await prefs.setString('rol', usuario.rol);
      await prefs.setString('nombre', usuario.nombre);

       rolActual = usuario.rol; // <-- AGREGA ESTA LÍNEA AQUÍ
       nombreUsuario = usuario.nombre; // <-- AGREGA ESTA LÍNEA
      
      isLoading = false;
      // NO llamamos a notifyListeners aquí para evitar que la UI parpadee antes de cambiar de pantalla
      return true;
    } else {
      errorMessage = 'Usuario o contraseña inválidos';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
  // Función para obtener el rol (la usaremos al abrir la app o al redirigir)
  Future<String?> obtenerRol() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('rol');
  }

  // Función para cerrar sesión (Requisito US02)
  Future<void> cerrarSesion() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs
        .clear(); // Borra el token, el rol y el nombre (Limpieza profunda)
  }
  
}
