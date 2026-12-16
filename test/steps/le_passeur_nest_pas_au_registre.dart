// Étape « le passeur {'nom'} n'est pas au registre » : vérifie qu'aucune ligne ne porte ce nom.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/passeurs_au_registre.dart';

/// Usage: le passeur {'Ondine'} n'est pas au registre
Future<void> lePasseurNestPasAuRegistre(
  WidgetTester tester,
  String param1,
) async {
  final passeurs = await passeursAuRegistre(tester);
  expect(passeurs.map((p) => p.nom), isNot(contains(param1)));
}
