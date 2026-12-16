// Définition drift de la table `traversees` : l'historique des traversées jugées.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import '../../routes/data/table_routes.dart';
import '../../passeurs/data/table_passeurs.dart';

/// Une ligne de la table `traversees` (nom distinct de l'entité `TraverseeJugee` du domaine).
@DataClassName('TraverseeLigne')
class Traversees extends Table {
  @override
  String get tableName => 'traversees';

  IntColumn get id => integer().autoIncrement()();

  /// Passeur qui a traversé, colonne `passeur_id`. Supprimer le passeur supprime son historique.
  IntColumn get passeurId =>
      integer().references(Passeurs, #id, onDelete: KeyAction.cascade)();

  /// Code de la nature du péril (`bete` ou `faction`), colonne `nature_du_peril`.
  TextColumn get natureDuPeril => text().check(
    natureDuPeril.isIn(['bete', 'terrain', 'mirage', 'faction']),
  )();

  /// Péril de la route, colonne `peril`, au moins 1.
  IntColumn get peril => integer().check(peril.isBiggerOrEqualValue(1))();

  /// Éclat de la lune, colonne `eclat`, de 1 à 20.
  IntColumn get eclat => integer().check(eclat.isBetweenValues(1, 20))();

  /// Total de la traversée, colonne `total`.
  IntColumn get total => integer()();

  /// Code du passage, colonne `passage`.
  TextColumn get passage => text().check(
    passage.isIn(['tenue', 'rompue', 'tenue_pleine_lune', 'rompue_lune_noire']),
  )();

  /// Souffle restant après la traversée, colonne `souffle_apres`, au moins 0.
  IntColumn get souffleApres =>
      integer().check(souffleApres.isBiggerOrEqualValue(0))();

  /// Renom gagné par la traversée, colonne `renom_gagne`, au moins 0.
  IntColumn get renomGagne =>
      integer().check(renomGagne.isBiggerOrEqualValue(0))();

  /// Rang avant la traversée, colonne `rang_avant`, au moins 1.
  IntColumn get rangAvant =>
      integer().check(rangAvant.isBiggerOrEqualValue(1))();

  /// Rang après la traversée, colonne `rang_apres`, au moins 1.
  IntColumn get rangApres =>
      integer().check(rangApres.isBiggerOrEqualValue(1))();
  // Les anciennes traversées ne permettent pas de reconstituer ces deux valeurs.
  IntColumn get routeId => integer().nullable().references(Routes, #id)();
  IntColumn get soufflePerdu =>
      integer().nullable().check(soufflePerdu.isBiggerOrEqualValue(0))();
}
