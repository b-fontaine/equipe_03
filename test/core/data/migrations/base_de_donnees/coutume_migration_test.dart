import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';

import 'generated/schema.dart';

void main() {
  test(
    'v5 vers v6 conserve routes et traces sans inventer une perte',
    () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final avant = await verifier.schemaAt(5);
      addTearDown(avant.close);
      avant.rawDatabase.execute("""
 INSERT INTO passeurs (id,nom,voie,souffle,rang,renom) VALUES(1,'Aube','Brume',10,1,25);
 INSERT INTO routes VALUES(2,'bete',17,6,100);
 INSERT INTO traversees VALUES(3,1,'bete',17,10,16,'rompue',10,25,1,1);
 """);
      final base = BaseDeDonnees(avant.newConnection());
      addTearDown(base.close);
      await verifier.migrateAndValidate(base, 6);
      final trace = await base.select(base.traversees).getSingle();
      expect(
        (trace.id, trace.souffleApres, trace.soufflePerdu, trace.routeId),
        (3, 10, null, null),
      );
      expect((await base.select(base.routes).getSingle()).id, 2);
      expect((await base.select(base.passeurs).getSingle()).renom, 25);
      expect(
        await base.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    },
  );
}
