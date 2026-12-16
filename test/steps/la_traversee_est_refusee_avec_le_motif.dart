// Étape « la traversée est refusée avec le motif {'…'} » : le refus gardé contient ce motif.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/traversee_en_cours.dart';

/// Usage: la traversée est refusée avec le motif {'de 1 à 20'}
Future<void> laTraverseeEstRefuseeAvecLeMotif(
  WidgetTester tester,
  String param1,
) async {
  expect(traverseeEnCours.jugement, isNull);
  expect(traverseeEnCours.refus.toString(), contains(param1));
}
