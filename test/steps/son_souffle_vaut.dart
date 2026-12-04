// Étape « son souffle vaut {n} » : vérifie le souffle du passeur inscrit.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/passeurs_au_registre.dart';

/// Usage: son souffle vaut {12}
Future<void> sonSouffleVaut(WidgetTester tester, num param1) async {
  final passeurs = await passeursAuRegistre(tester);
  expect(passeurs.single.souffle, param1);
}
