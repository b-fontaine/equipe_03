// Implémentation du contrat TraverseesRepository avec la base drift.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/jugement.dart';
import '../domain/entities/nature_du_peril.dart';
import '../domain/entities/passage.dart';
import '../domain/entities/route_de_traversee.dart';
import '../domain/entities/traversee_jugee.dart';
import '../domain/repositories/traversees_repository.dart';

class TraverseesRepositoryDrift implements TraverseesRepository {
  TraverseesRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<void> enregistrer(TraverseeJugee traversee) async {
    await _base
        .into(_base.traversees)
        .insert(
          TraverseesCompanion.insert(
            passeurId: traversee.passeurId,
            routeId: Value(traversee.routeId),
            soufflePerdu: Value(traversee.soufflePerdu),
            natureDuPeril: traversee.route.nature.name,
            peril: traversee.route.peril,
            eclat: traversee.eclat,
            total: traversee.jugement.total,
            passage: traversee.jugement.passage.code,
            souffleApres: traversee.souffleApres,
            renomGagne: traversee.renomGagne,
            rangAvant: traversee.rangAvant,
            rangApres: traversee.rangApres,
          ),
        );
  }

  @override
  Future<List<TraverseeJugee>> historiquePour(int passeurId) async {
    final lecture = _base.select(_base.traversees)
      ..where((t) => t.passeurId.equals(passeurId))
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    final lignes = await lecture.get();
    return lignes.map(_versEntite).toList();
  }

  TraverseeJugee _versEntite(TraverseeLigne ligne) => TraverseeJugee(
    passeurId: ligne.passeurId,
    routeId: ligne.routeId,
    soufflePerdu: ligne.soufflePerdu,
    route: RouteDeTraversee(
      nature: NatureDuPeril.values.byName(ligne.natureDuPeril),
      peril: ligne.peril,
    ),
    eclat: ligne.eclat,
    jugement: Jugement(
      total: ligne.total,
      passage: Passage.values.firstWhere((p) => p.code == ligne.passage),
    ),
    souffleApres: ligne.souffleApres,
    renomGagne: ligne.renomGagne,
    rangAvant: ligne.rangAvant,
    rangApres: ligne.rangApres,
  );
}
