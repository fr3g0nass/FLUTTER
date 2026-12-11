// =============================================================================
// Pràctica RA2_1_Ac1 - Formularis i navegació en Flutter
// Autor: Joel Roca AKA fr3g0nas
// =============================================================================
//
// PANTALLA 2: Resum.
// Requisits que compleix:
//  - És la segona pantalla, a la qual es navega des del formulari.
//  - Rep les dades pel constructor.
//  - Retorna un valor (un text amb un codi) a la primera pantalla
//    quan es tanca, amb Navigator.pop(context, valor).
import 'package:flutter/material.dart';

/// StatelessWidget: només mostra les dades rebudes, no canvia res.
class PantallaResumen extends StatelessWidget {
  const PantallaResumen({
    super.key,
    required this.nombre,
    required this.email,
    required this.ciudad,
  });

  // Dades que arriben des de la primera pantalla. 'final' perquè no canvien.
  final String nombre;
  final String email;
  final String ciudad;

  /// Tanca aquesta pantalla i retorna [valor] a qui va fer Navigator.push.
  void _volver(BuildContext context, String valor) {
    Navigator.pop(context, valor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Resum de dades'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mostrem les dades rebudes dins d'una targeta.
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('Nom'),
                    subtitle: Text(nombre),
                  ),
                  ListTile(
                    leading: const Icon(Icons.email),
                    title: const Text('Correu electronic'),
                    subtitle: Text(email),
                  ),
                  ListTile(
                    leading: const Icon(Icons.location_city),
                    title: const Text('Ciutat'),
                    subtitle: Text(ciudad),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Botó CONFIRMAR: retorna un text amb un codi "OK-...".
            FilledButton.icon(
              key: const Key('botonConfirmar'),
              onPressed: () => _volver(
                context,
                'OK-${ciudad.toUpperCase()}: $nombre confirmat',
              ),
              icon: const Icon(Icons.check),
              label: const Text('Confirmar'),
            ),
            const SizedBox(height: 12),

            // Botó CANCEL·LAR: retorna un codi diferent.
            OutlinedButton.icon(
              key: const Key('botonCancelar'),
              onPressed: () => _volver(context, 'CANCEL·LAT'),
              icon: const Icon(Icons.close),
              label: const Text('Cancel·lar'),
            ),
          ],
        ),
      ),
    );
  }
}
