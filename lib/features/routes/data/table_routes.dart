// Définition drift de la table `routes` : noms de table et de colonnes en ASCII snake_case.
// Une contrainte CHECK cite sa propre colonne : c'est l'écriture prévue par drift.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

/// Une ligne de la table `routes` (nom distinct de l'entité `RouteOuverte` du domaine).
@DataClassName('RouteLigne')
class Routes extends Table {
  @override
  String get tableName => 'routes';

  IntColumn get id => integer().autoIncrement()();

  /// Code de la nature du péril (`bete` ou `faction`), colonne `nature_du_peril`.
  TextColumn get natureDuPeril => text().check(
    natureDuPeril.isIn(['bete', 'terrain', 'mirage', 'faction']),
  )();

  /// Péril de la route, colonne `peril`, au moins 1.
  IntColumn get peril => integer().check(peril.isBiggerOrEqualValue(1))();

  /// Usure infligée par la traversée, colonne `usure`, au moins 0.
  IntColumn get usure => integer().check(usure.isBiggerOrEqualValue(0))();

  /// Renom promis en cas de succès, colonne `renom_promis`, au moins 0.
  IntColumn get renomPromis =>
      integer().check(renomPromis.isBiggerOrEqualValue(0))();
}
