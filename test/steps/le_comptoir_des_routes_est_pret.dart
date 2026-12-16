// Étape « le comptoir des routes est prêt » : prépare une base en mémoire et l'écran des routes.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';

import '../helpers/fausses_pieces.dart';

/// Usage: Étant donné que le comptoir des routes est prêt
Future<void> leComptoirDesRoutesEstPret(WidgetTester tester) async {
  await sl.reset();
  configurerDependances(
    base: BaseDeDonnees(NativeDatabase.memory()),
    hasard: FausseSourceDeHasard(10),
  );
  addTearDown(sl.reset);
}
