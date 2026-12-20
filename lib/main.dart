import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const ConstruNetApp());
}

class ConstruNetApp extends StatelessWidget {
  const ConstruNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1B365D);
    const accentAmber = Color(0xFFE67E22);

    return MaterialApp(
      title: 'ConstruNet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          primary: primaryBlue,
          secondary: accentAmber,
          surface: const Color(0xFFF4F6F9),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      // Ruta raíz: Pantalla de Autenticación
      home: const LoginScreen(),
    );
  }
}
