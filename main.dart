import 'package:flutter/material.dart';
import 'telas/splash_screen.dart';

// ==========================================
// INICIALIZAÇÃO DO ORÇAFÁCIL
// ==========================================

void main() {
  runApp(const OrcaFacilApp());
}

class OrcaFacilApp extends StatelessWidget {
  const OrcaFacilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OrçaFácil',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF167D54),
        ),
      ),

      // Primeira tela exibida ao abrir o aplicativo.
      home: const SplashScreen(),
    );
  }
}