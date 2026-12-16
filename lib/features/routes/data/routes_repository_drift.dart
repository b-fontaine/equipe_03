// Implémentation du contrat RoutesRepository avec la base drift.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/nature_du_peril.dart';
import '../domain/entities/route_ouverte.dart';
import '../domain/repositories/routes_repository.dart';

class RoutesRepositoryDrift implements RoutesRepository {
  RoutesRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<RouteOuverte> ouvrir(RouteOuverte route) async {
    final ligne = await _base
        .into(_base.routes)
        .insertReturning(
          RoutesCompanion.insert(
            natureDuPeril: route.nature.name,
            peril: route.peril,
            usure: route.usure,
            renomPromis: route.renomPromis,
          ),
        );
    return _versEntite(ligne);
  }

  @override
  Future<List<RouteOuverte>> lister() async {
    final requete = _base.select(_base.routes)
      ..orderBy([(t) => OrderingTerm.desc(t.id)]);
    final lignes = await requete.get();
    return lignes.map(_versEntite).toList();
  }

  RouteOuverte _versEntite(RouteLigne ligne) => RouteOuverte(
    id: ligne.id,
    nature: NatureDuPeril.values.byName(ligne.natureDuPeril),
    peril: ligne.peril,
    usure: ligne.usure,
    renomPromis: ligne.renomPromis,
  );
}
