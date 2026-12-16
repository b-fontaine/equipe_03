// Étape « le passage est {'tenue'} » : vérifie le code du passage du dernier jugement.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/traversee_en_cours.dart';

/// Usage: le passage est {'tenue'}
Future<void> lePassageEst(WidgetTester tester, String param1) async {
  expect(traverseeEnCours.jugement?.passage.code, param1);
}
