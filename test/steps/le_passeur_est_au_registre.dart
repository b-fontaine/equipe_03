// Étape « le passeur {'nom'} est au registre » : vérifie qu'une ligne porte ce nom dans la base.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/passeurs_au_registre.dart';

/// Usage: le passeur {'Ondine'} est au registre
Future<void> lePasseurEstAuRegistre(WidgetTester tester, String param1) async {
  final passeurs = await passeursAuRegistre(tester);
  expect(passeurs.map((p) => p.nom), contains(param1));
}
