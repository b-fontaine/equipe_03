// Étape « la voie {'nom'} a un souffle de rang 1 de {n} » : repart d'une base vide et vérifie le souffle de la voie.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/regles/voies.dart';

/// Usage: la voie {'Brume'} a un souffle de rang 1 de {12}
Future<void> laVoieAUnSouffleDeRang1De(
  WidgetTester tester,
  String param1,
  num param2,
) async {
  await sl.reset();
  configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
  addTearDown(sl.reset);
  expect(trouverVoie(param1)?.souffleRangUn, param2);
}
