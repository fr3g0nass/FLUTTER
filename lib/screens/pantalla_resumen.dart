// PANTALLA 2: Resumen.
// Requisitos que cubre:
//  - Es la segunda pantalla a la que se navega desde el formulario.
//  - Recibe los datos por el constructor.
//  - Devuelve un valor (un texto con un código) a la primera pantalla
//    al cerrarse, usando Navigator.pop(context, valor).
import 'package:flutter/material.dart';

/// StatelessWidget: solo muestra los datos recibidos, no cambia nada.
class PantallaResumen extends StatelessWidget {
  const PantallaResumen({
    super.key,
    required this.nombre,
    required this.email,
    required this.ciudad,
  });

  // Datos que llegan desde la primera pantalla. 'final' porque no cambian.
  final String nombre;
  final String email;
  final String ciudad;

  /// Cierra esta pantalla y devuelve [valor] a quien hizo Navigator.push.
  void _volver(BuildContext context, String valor) {
    Navigator.pop(context, valor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Resumen de datos'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mostramos los datos recibidos en una tarjeta.
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('Nombre'),
                    subtitle: Text(nombre),
                  ),
                  ListTile(
                    leading: const Icon(Icons.email),
                    title: const Text('Correo electrónico'),
                    subtitle: Text(email),
                  ),
                  ListTile(
                    leading: const Icon(Icons.location_city),
                    title: const Text('Ciudad'),
                    subtitle: Text(ciudad),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Botón CONFIRMAR: devuelve un texto con un código "OK-...".
            FilledButton.icon(
              key: const Key('botonConfirmar'),
              onPressed: () => _volver(
                  context, 'OK-${ciudad.toUpperCase()}: $nombre confirmado'),
              icon: const Icon(Icons.check),
              label: const Text('Confirmar'),
            ),
            const SizedBox(height: 12),

            // Botón CANCELAR: devuelve un código distinto.
            OutlinedButton.icon(
              key: const Key('botonCancelar'),
              onPressed: () => _volver(context, 'CANCELADO'),
              icon: const Icon(Icons.close),
              label: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
