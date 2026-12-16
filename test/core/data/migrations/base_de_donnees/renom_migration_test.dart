import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';

import 'generated/schema.dart';

void main() {
  test('la migration initialise le renom au seuil du rang existant', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final ancienneBase = await verifier.schemaAt(3);
    addTearDown(ancienneBase.close);
    ancienneBase.rawDatabase.execute(
      'INSERT INTO passeurs (id, nom, voie, souffle, rang) VALUES '
      "(7, 'Écho-des-Brumes', 'Brume', 4, 3), "
      "(8, 'Lueur-Cendre', 'Brume', 12, 1)",
    );

    final base = BaseDeDonnees(ancienneBase.newConnection());
    addTearDown(base.close);
    await verifier.migrateAndValidate(base, 4);
    final lignes = await base.select(base.passeurs).get();

    expect(
      lignes.map((ligne) => (ligne.id, ligne.rang, ligne.souffle, ligne.renom)),
      unorderedEquals([(7, 3, 4, 300), (8, 1, 12, 0)]),
    );
  });
}
