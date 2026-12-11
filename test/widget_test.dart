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
Future<void> omplirFormulari(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('campNom')), 'Anna');
  await tester.enterText(
    find.byKey(const Key('campCorreu')),
    'anna@example.com',
  );

  // Obrim el desplegable i triem "Girona".
  await tester.tap(find.byKey(const Key('desplegableCiutat')));
  await tester.pumpAndSettle(); // espera que acabi l'animació
  await tester.tap(find.text('Girona').last);
  await tester.pumpAndSettle();

  // Marquem el checkbox.
  await tester.tap(find.byKey(const Key('checkboxTermes')));
  await tester.pump();
}

void main() {
  testWidgets('La primera pantalla mostra tots els camps del formulari', (
    tester,
  ) async {
    await tester.pumpWidget(const AppPrincipal());

    expect(find.text('Nom'), findsOneWidget);
    expect(find.text('Correu electronic'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
  });

  testWidgets('Amb el formulari buit es mostren errors i no es navega', (
    tester,
  ) async {
    await tester.pumpWidget(const AppPrincipal());

    await tester.tap(find.byKey(const Key('botoEnviar')));
    await tester.pump();

    expect(find.text('Introdueix el teu nom'), findsOneWidget);
    expect(find.text('Introdueix el teu correu electronic'), findsOneWidget);
    expect(find.text('Tria una ciutat'), findsOneWidget);
    expect(
      find.text('Has d\'acceptar els termes i condicions'),
      findsOneWidget,
    );
    // Continuem a la primera pantalla.
    expect(find.text('Resum de dades'), findsNothing);
  });

  testWidgets('Un correu mal escrit dona error', (tester) async {
    await tester.pumpWidget(const AppPrincipal());

    await tester.enterText(find.byKey(const Key('campCorreu')), 'noesuncorreo');
    await tester.tap(find.byKey(const Key('botoEnviar')));
    await tester.pump();

    expect(find.text('El correu no es valid'), findsOneWidget);
  });

  testWidgets('Navega a la segona pantalla amb les dades i retorna un valor', (
    tester,
  ) async {
    await tester.pumpWidget(const AppPrincipal());
    await omplirFormulari(tester);

    // Enviem -> s'ha d'obrir la segona pantalla amb les dades.
    await tester.tap(find.byKey(const Key('botoEnviar')));
    await tester.pumpAndSettle();

    expect(find.text('Resum de dades'), findsOneWidget);
    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('anna@example.com'), findsOneWidget);
    expect(find.text('Girona'), findsOneWidget);

    // Confirmem -> tornem a la primera pantalla amb el valor retornat.
    await tester.tap(find.byKey(const Key('botoConfirmar')));
    await tester.pumpAndSettle();

    expect(find.text('Formulari de registre'), findsOneWidget);
    expect(find.text('OK-GIRONA: Anna confirmat'), findsOneWidget);
  });

  testWidgets('El botó Cancel·lar retorna CANCEL·LAT', (tester) async {
    await tester.pumpWidget(const AppPrincipal());
    await omplirFormulari(tester);

    await tester.tap(find.byKey(const Key('botoEnviar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('botoCancellar')));
    await tester.pumpAndSettle();

    expect(find.text('CANCEL·LAT'), findsOneWidget);
  });
}
