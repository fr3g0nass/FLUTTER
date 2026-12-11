// =============================================================================
// Pràctica RA2_1_Ac1 - Formularis i navegació en Flutter
// Autor: Joel Roca AKA fr3g0nas
// =============================================================================
//
// Punt d'entrada de l'aplicació.
// Només crea el MaterialApp i indica quina és la primera pantalla (el formulari).
import 'package:flutter/material.dart';

import 'pantalles/pantalla_formulari.dart';

void main() {
  // runApp "infla" el widget arrel i el dibuixa a la pantalla.
  runApp(const AppPrincipal());
}

/// Widget arrel. És StatelessWidget perquè no guarda cap estat propi.
class AppPrincipal extends StatelessWidget {
  const AppPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Formulari Flutter',
      debugShowCheckedModeBanner: false, // Amaga l'etiqueta "DEBUG"
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      // 'home' és la primera ruta de la pila del Navigator.
      home: const PantallaFormulari(),
    );
  }
}
