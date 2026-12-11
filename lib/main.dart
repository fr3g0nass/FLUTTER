// Punto de entrada de la aplicación.
// Solo crea el MaterialApp y define cuál es la primera pantalla (el formulario).
import 'package:flutter/material.dart';

import 'screens/pantalla_formulario.dart';

void main() {
  // runApp "infla" el widget raíz y lo dibuja en pantalla.
  runApp(const MyApp());
}

/// Widget raíz. Es StatelessWidget porque no guarda ningún estado propio.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Formulario Flutter',
      debugShowCheckedModeBanner: false, // Oculta la etiqueta "DEBUG"
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      // 'home' es la primera ruta de la pila del Navigator.
      home: const PantallaFormulario(),
    );
  }
}
