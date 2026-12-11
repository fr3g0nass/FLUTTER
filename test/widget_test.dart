// =============================================================================
// Pràctica RA2_1_Ac1 - Formularis i navegació en Flutter
// Autor: Joel Roca AKA fr3g0nas
// =============================================================================
//
// Proves de widget de l'aplicació.
// S'executen amb:  flutter test
// WidgetTester simula l'usuari: escriu text, prem botons, etc.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ra2_1_ac1/main.dart';

/// Omple tot el formulari amb dades vàlides (funció d'ajuda).
Future<void> rellenarFormulario(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('campoNombre')), 'Anna');
  await tester.enterText(
    find.byKey(const Key('campoEmail')),
    'anna@example.com',
  );

  // Obrim el desplegable i triem "Girona".
  await tester.tap(find.byKey(const Key('dropdownCiudad')));
  await tester.pumpAndSettle(); // espera que acabi l'animació
  await tester.tap(find.text('Girona').last);
  await tester.pumpAndSettle();

  // Marquem el checkbox.
  await tester.tap(find.byKey(const Key('checkboxTerminos')));
  await tester.pump();
}

void main() {
  testWidgets('La primera pantalla mostra tots els camps del formulari', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Nombre'), findsOneWidget);
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
  });

  testWidgets('Amb el formulari buit es mostren errors i no es navega', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pump();

    expect(find.text('Introduce tu nombre'), findsOneWidget);
    expect(find.text('Introduce tu correo electrónico'), findsOneWidget);
    expect(find.text('Elige una ciudad'), findsOneWidget);
    expect(
      find.text('Debes aceptar los términos y condiciones'),
      findsOneWidget,
    );
    // Continuem a la primera pantalla.
    expect(find.text('Resumen de datos'), findsNothing);
  });

  testWidgets('Un correu mal escrit dona error', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(const Key('campoEmail')), 'noesuncorreo');
    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pump();

    expect(find.text('El correo no es válido'), findsOneWidget);
  });

  testWidgets('Navega a la segona pantalla amb les dades i retorna un valor', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await rellenarFormulario(tester);

    // Enviem -> s'ha d'obrir la segona pantalla amb les dades.
    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pumpAndSettle();

    expect(find.text('Resumen de datos'), findsOneWidget);
    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('anna@example.com'), findsOneWidget);
    expect(find.text('Girona'), findsOneWidget);

    // Confirmem -> tornem a la primera pantalla amb el valor retornat.
    await tester.tap(find.byKey(const Key('botonConfirmar')));
    await tester.pumpAndSettle();

    expect(find.text('Formulario de registro'), findsOneWidget);
    expect(find.text('OK-GIRONA: Anna confirmado'), findsOneWidget);
  });

  testWidgets('El botó Cancelar retorna CANCELADO', (tester) async {
    await tester.pumpWidget(const MyApp());
    await rellenarFormulario(tester);

    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('botonCancelar')));
    await tester.pumpAndSettle();

    expect(find.text('CANCELADO'), findsOneWidget);
  });
}
