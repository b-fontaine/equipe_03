// Base SQLite de l'application (drift) : liste des tables, version du schéma et migrations.
import 'package:drift/drift.dart';

import '../../features/jets/data/table_jets.dart';
import '../../features/passeurs/data/table_passeurs.dart';
import '../../features/routes/data/table_routes.dart';
import '../../features/traversees/data/table_traversees.dart';
import 'base_de_donnees.steps.dart';
import 'connexion.dart';

part 'base_de_donnees.g.dart';

@DriftDatabase(tables: [Jets, Passeurs, Routes, Traversees])
class BaseDeDonnees extends _$BaseDeDonnees {
  /// Ouvre la base persistante de l'application, ou celle fournie (base en mémoire des tests).
  BaseDeDonnees([QueryExecutor? executor])
    : super(executor ?? ouvrirConnexion());

  /// À augmenter de 1 à chaque changement du schéma (voir docs/ARCHITECTURE.md, section 7).
  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        // La table des passeurs apparaît en version 2 ; les jets restent en place.
        await m.createTable(schema.passeurs);
      },
      from2To3: (m, schema) async {
        // La table des routes apparaît en version 3 ; jets et passeurs restent en place.
        await m.createTable(schema.routes);
      },
      from3To4: (m, schema) async {
        await m.addColumn(schema.passeurs, schema.passeurs.renom);
        // Le barème de la v4 initialise le renom au seuil du rang existant.
        await customStatement('''
          UPDATE passeurs
          SET renom = CASE
            WHEN rang >= 5 THEN 1000
            WHEN rang = 4 THEN 600
            WHEN rang = 3 THEN 300
            WHEN rang = 2 THEN 100
            ELSE 0
          END
          WHERE rang > 1
        ''');
      },
      from4To5: (m, schema) async {
        // L'historique des traversées apparaît en version 5 ; les passeurs et leur renom restent en place.
        await m.createTable(schema.traversees);
      },
      from5To6: (m, schema) async {
        await transaction(() async {
          await m.addColumn(schema.passeurs, schema.passeurs.proprietaire);
          // Reconstruire les deux CHECK sur la nature sans perdre les lignes v5.
          await m.alterTable(TableMigration(schema.routes));
          await m.alterTable(
            TableMigration(
              schema.traversees,
              newColumns: [
                schema.traversees.routeId,
                schema.traversees.soufflePerdu,
              ],
            ),
          );
        });
      },
    ),
    beforeOpen: (details) async {
      // SQLite n'applique les clés étrangères que si on le lui demande, à chaque ouverture.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
