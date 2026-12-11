// Pruebas de widget de la aplicación.
// Se ejecutan con:  flutter test
// WidgetTester simula al usuario: escribe texto, pulsa botones, etc.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ra2_1_ac1/main.dart';

/// Rellena el formulario entero con datos válidos (función de ayuda).
Future<void> rellenarFormulario(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('campoNombre')), 'Anna');
  await tester.enterText(
      find.byKey(const Key('campoEmail')), 'anna@example.com');

  // Abrimos el desplegable y elegimos "Girona".
  await tester.tap(find.byKey(const Key('dropdownCiudad')));
  await tester.pumpAndSettle(); // espera a que termine la animación
  await tester.tap(find.text('Girona').last);
  await tester.pumpAndSettle();

  // Marcamos el checkbox.
  await tester.tap(find.byKey(const Key('checkboxTerminos')));
  await tester.pump();
}

void main() {
  testWidgets('La primera pantalla muestra todos los campos del formulario',
      (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Nombre'), findsOneWidget);
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
  });

  testWidgets('Con el formulario vacío se muestran errores y no se navega',
      (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pump();

    expect(find.text('Introduce tu nombre'), findsOneWidget);
    expect(find.text('Introduce tu correo electrónico'), findsOneWidget);
    expect(find.text('Elige una ciudad'), findsOneWidget);
    expect(
        find.text('Debes aceptar los términos y condiciones'), findsOneWidget);
    // Seguimos en la primera pantalla.
    expect(find.text('Resumen de datos'), findsNothing);
  });

  testWidgets('Un correo mal escrito da error', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(const Key('campoEmail')), 'noesuncorreo');
    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pump();

    expect(find.text('El correo no es válido'), findsOneWidget);
  });

  testWidgets('Navega a la segunda pantalla con los datos y devuelve un valor',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await rellenarFormulario(tester);

    // Enviamos -> debe abrirse la segunda pantalla con los datos.
    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pumpAndSettle();

    expect(find.text('Resumen de datos'), findsOneWidget);
    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('anna@example.com'), findsOneWidget);
    expect(find.text('Girona'), findsOneWidget);

    // Confirmamos -> volvemos a la primera pantalla con el valor devuelto.
    await tester.tap(find.byKey(const Key('botonConfirmar')));
    await tester.pumpAndSettle();

    expect(find.text('Formulario de registro'), findsOneWidget);
    expect(find.text('OK-GIRONA: Anna confirmado'), findsOneWidget);
  });

  testWidgets('El botón Cancelar devuelve CANCELADO', (tester) async {
    await tester.pumpWidget(const MyApp());
    await rellenarFormulario(tester);

    await tester.tap(find.byKey(const Key('botonEnviar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('botonCancelar')));
    await tester.pumpAndSettle();

    expect(find.text('CANCELADO'), findsOneWidget);
  });
}
