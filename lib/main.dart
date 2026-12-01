import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // <-- IMPORT PARA ESPAÑOL
import 'viewmodels/login_viewmodel.dart';
import 'models/carrito.dart';
import 'viewmodels/producto_viewmodel.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => CarritoViewModel()),
        ChangeNotifierProvider(create: (_) => ProductoViewModel()),
      ],
      child: MaterialApp(
        title: 'VetAngel App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF329b80),
          scaffoldBackgroundColor: const Color(0xFFf7f8fc),
          useMaterial3: true,
        ),
        // 🌟 CONFIGURACIÓN PARA QUE TODO SALGA EN ESPAÑOL
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('es', 'ES'), // Español
        ],
        locale: const Locale('es', 'ES'), // Forzar español
        home: const LoginPage(),
      ),
    );
  }
}
