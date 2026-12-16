// Étape « le comptoir est prêt » : repart d'une base en mémoire et d'un scénario vierge.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';

import '../helpers/traversee_en_cours.dart';

/// Usage: le comptoir est prêt
Future<void> leComptoirEstPret(WidgetTester tester) async {
  await sl.reset();
  configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
  addTearDown(sl.reset);
  traverseeEnCours.reinitialiser();
}
