// =============================================================================
// Pràctica RA2_1_Ac1 - Formularis i navegació en Flutter
// Autor: Joel Roca AKA fr3g0nas
// =============================================================================
//
// Punt d'entrada de l'aplicació.
// Només crea el MaterialApp i indica quina és la primera pantalla (el formulari).
import 'package:flutter/material.dart';

import 'screens/pantalla_formulario.dart';

void main() {
  // runApp "infla" el widget arrel i el dibuixa a la pantalla.
  runApp(const MyApp());
}

/// Widget arrel. És StatelessWidget perquè no guarda cap estat propi.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Formulario Flutter',
      debugShowCheckedModeBanner: false, // Amaga l'etiqueta "DEBUG"
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      // 'home' és la primera ruta de la pila del Navigator.
      home: const PantallaFormulario(),
    );
  }
}
