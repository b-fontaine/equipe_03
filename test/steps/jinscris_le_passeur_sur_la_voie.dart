// Étape « j'inscris le passeur {'nom'} sur la voie {'voie'} » : remplit le formulaire et appuie sur Inscrire.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: j'inscris le passeur {'Ondine'} sur la voie {'Brume'}
Future<void> jinscrisLePasseurSurLaVoie(
  WidgetTester tester,
  String param1,
  String param2,
) async {
  await tester.enterText(find.byKey(const Key('nom_passeur')), param1);
  await tester.enterText(find.byKey(const Key('voie_passeur')), param2);
  await tester.tap(find.text('Inscrire'));
  await tester.pumpAndSettle();
}
