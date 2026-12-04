// Lit le registre des passeurs dans la base de test ; la requête s'exécute hors de la zone simulée de testWidgets.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';

Future<List<PasseurLigne>> passeursAuRegistre(WidgetTester tester) async {
  final base = sl<BaseDeDonnees>();
  return await tester.runAsync(() => base.select(base.passeurs).get()) ?? [];
}
