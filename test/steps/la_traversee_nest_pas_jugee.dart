// Étape « la traversée n'est pas jugée » : aucun jugement n'a été produit, et le refus d'accès est là.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';

import '../helpers/traversee_en_cours.dart';

/// Usage: la traversée n'est pas jugée
Future<void> laTraverseeNestPasJugee(WidgetTester tester) async {
  expect(traverseeEnCours.jugement, isNull);
  expect(traverseeEnCours.refus, isA<AccesRefuse>());
}
