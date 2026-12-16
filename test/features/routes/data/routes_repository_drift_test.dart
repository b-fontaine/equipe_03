// Tests d'intégration du repository Drift RoutesRepositoryDrift sur SQLite en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/routes/data/routes_repository_drift.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/route_ouverte.dart';

void main() {
  late BaseDeDonnees base;
  late RoutesRepositoryDrift repository;

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    repository = RoutesRepositoryDrift(base);
  });

  tearDown(() => base.close());

  test('enregistre une route et attribue un identifiant', () async {
    final enregistree = await repository.ouvrir(
      const RouteOuverte(
        nature: NatureDuPeril.bete,
        peril: 17,
        usure: 2,
        renomPromis: 5,
      ),
    );

    expect(
      enregistree,
      const RouteOuverte(
        id: 1,
        nature: NatureDuPeril.bete,
        peril: 17,
        usure: 2,
        renomPromis: 5,
      ),
    );
  });

  test('liste les routes de la plus récente à la plus ancienne', () async {
    await repository.ouvrir(
      const RouteOuverte(
        nature: NatureDuPeril.bete,
        peril: 17,
        usure: 2,
        renomPromis: 5,
      ),
    );
    await repository.ouvrir(
      const RouteOuverte(
        nature: NatureDuPeril.faction,
        peril: 10,
        usure: 1,
        renomPromis: 3,
      ),
    );

    final routes = await repository.lister();

    expect(routes, const [
      RouteOuverte(
        id: 2,
        nature: NatureDuPeril.faction,
        peril: 10,
        usure: 1,
        renomPromis: 3,
      ),
      RouteOuverte(
        id: 1,
        nature: NatureDuPeril.bete,
        peril: 17,
        usure: 2,
        renomPromis: 5,
      ),
    ]);
  });
}
