// Définition drift de la table `passeurs` : noms de table et de colonnes en ASCII snake_case.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

/// Une ligne de la table `passeurs` (nom distinct de l'entité `Passeur` du domaine).
@DataClassName('PasseurLigne')
class Passeurs extends Table {
  @override
  String get tableName => 'passeurs';

  IntColumn get id => integer().autoIncrement()();

  /// Pseudonyme fictif, colonne `nom`.
  TextColumn get nom => text()();

  /// Nom de la voie, colonne `voie`.
  TextColumn get voie => text()();

  /// Souffle restant, colonne `souffle`, jamais négatif.
  IntColumn get souffle => integer().check(souffle.isBiggerOrEqualValue(0))();

  /// Rang sur la voie, colonne `rang`, au moins 1.
  IntColumn get rang => integer()
      .withDefault(const Constant(1))
      .check(rang.isBiggerOrEqualValue(1))();

  /// Renom cumulé, initialisé à zéro lors de l'inscription.
  IntColumn get renom => integer()
      .withDefault(const Constant(0))
      .check(renom.isBiggerOrEqualValue(0))();
  TextColumn get proprietaire => text().nullable()();
}
