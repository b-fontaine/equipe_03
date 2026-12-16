// Tests du cas d'usage OuvrirUneRoute : garde RequireRole et validation métier.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/route_ouverte.dart';
import 'package:projet_fil_rouge/features/routes/domain/usecases/ouvrir_une_route.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  late MockRoutesRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const RouteOuverte(
        nature: NatureDuPeril.bete,
        peril: 10,
        usure: 1,
        renomPromis: 2,
      ),
    );
  });

  setUp(() {
    repository = MockRoutesRepository();
    when(() => repository.ouvrir(any())).thenAnswer((invocation) async {
      final route = invocation.positionalArguments.first as RouteOuverte;
      return RouteOuverte(
        id: 1,
        nature: route.nature,
        peril: route.peril,
        usure: route.usure,
        renomPromis: route.renomPromis,
      );
    });
  });

  test('refuse au passeur d’ouvrir une route, sans rien enregistrer', () async {
    final ouvrir = OuvrirUneRoute(
      repository,
      UtilisateurCourantSimule(role: Role.passeur),
    );

    await expectLater(
      ouvrir(nature: NatureDuPeril.bete, peril: 17, usure: 2, renomPromis: 5),
      throwsA(isA<AccesRefuse>()),
    );
    verifyNever(() => repository.ouvrir(any()));
  });

  test('permet au greffier d’ouvrir une route valide', () async {
    final ouvrir = OuvrirUneRoute(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    final route = await ouvrir(
      nature: NatureDuPeril.faction,
      peril: 10,
      usure: 1,
      renomPromis: 3,
    );

    expect(
      route,
      const RouteOuverte(
        id: 1,
        nature: NatureDuPeril.faction,
        peril: 10,
        usure: 1,
        renomPromis: 3,
      ),
    );
    verify(
      () => repository.ouvrir(
        const RouteOuverte(
          nature: NatureDuPeril.faction,
          peril: 10,
          usure: 1,
          renomPromis: 3,
        ),
      ),
    ).called(1);
  });

  test('refuse un péril inférieur à 1', () async {
    final ouvrir = OuvrirUneRoute(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    await expectLater(
      ouvrir(nature: NatureDuPeril.bete, peril: 0, usure: 1, renomPromis: 2),
      throwsA(isA<RouteInvalide>()),
    );
    verifyNever(() => repository.ouvrir(any()));
  });

  test('refuse une usure négative', () async {
    final ouvrir = OuvrirUneRoute(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    await expectLater(
      ouvrir(nature: NatureDuPeril.bete, peril: 12, usure: -1, renomPromis: 2),
      throwsA(isA<RouteInvalide>()),
    );
    verifyNever(() => repository.ouvrir(any()));
  });

  test('refuse un renom promis négatif', () async {
    final ouvrir = OuvrirUneRoute(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    await expectLater(
      ouvrir(nature: NatureDuPeril.bete, peril: 12, usure: 1, renomPromis: -1),
      throwsA(isA<RouteInvalide>()),
    );
    verifyNever(() => repository.ouvrir(any()));
  });
}
