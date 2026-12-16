// Étape « le total vaut {n} » : vérifie le total du dernier jugement.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/traversee_en_cours.dart';

/// Usage: le total vaut {16}
Future<void> leTotalVaut(WidgetTester tester, num param1) async {
  expect(traverseeEnCours.jugement?.total, param1);
}
