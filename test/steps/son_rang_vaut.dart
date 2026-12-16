// Étape « son rang vaut {n} » : vérifie le rang du passeur inscrit.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/passeurs_au_registre.dart';

/// Usage: son rang vaut {1}
Future<void> sonRangVaut(WidgetTester tester, num param1) async {
  final passeurs = await passeursAuRegistre(tester);
  expect(passeurs.single.rang, param1);
}
