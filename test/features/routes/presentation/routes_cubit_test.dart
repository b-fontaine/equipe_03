// Tests du RoutesCubit : chargement, ouverture de route, refus et erreurs de validation.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/route_ouverte.dart';
import 'package:projet_fil_rouge/features/routes/domain/usecases/lister_les_routes.dart';
import 'package:projet_fil_rouge/features/routes/domain/usecases/ouvrir_une_route.dart';
import 'package:projet_fil_rouge/features/routes/presentation/routes_cubit.dart';
import 'package:projet_fil_rouge/features/routes/presentation/routes_state.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  late MockRoutesRepository repository;
  late UtilisateurCourantSimule utilisateur;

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
    utilisateur = UtilisateurCourantSimule(role: Role.greffier);
  });

  RoutesCubit creerCubit() => RoutesCubit(
    ouvrirUneRoute: OuvrirUneRoute(repository, utilisateur),
    listerLesRoutes: ListerLesRoutes(repository),
  );

  const routeExistante = RouteOuverte(
    id: 1,
    nature: NatureDuPeril.bete,
    peril: 17,
    usure: 2,
    renomPromis: 5,
  );

  blocTest<RoutesCubit, RoutesState>(
    'charger émet Chargement puis Pret avec la liste des routes',
    build: () {
      when(() => repository.lister()).thenAnswer((_) async => [routeExistante]);
      return creerCubit();
    },
    act: (cubit) => cubit.charger(),
    expect: () => [
      const RoutesChargement(),
      const RoutesPret(routes: [routeExistante]),
    ],
  );

  blocTest<RoutesCubit, RoutesState>(
    'ouvrir en tant que greffier recharge les routes et expose la dernière ouverte',
    build: () {
      when(() => repository.ouvrir(any()))
          .thenAnswer((_) async => routeExistante);
      when(() => repository.lister()).thenAnswer((_) async => [routeExistante]);
      return creerCubit();
    },
    act: (cubit) => cubit.ouvrir(
      nature: NatureDuPeril.bete,
      peril: 17,
      usure: 2,
      renomPromis: 5,
    ),
    expect: () => [
      const RoutesPret(routes: [routeExistante], derniereRoute: routeExistante),
    ],
  );

  blocTest<RoutesCubit, RoutesState>(
    'ouvrir en tant que passeur émet une alerte de refus tout en gardant les routes',
    build: () {
      utilisateur.role = Role.passeur;
      when(() => repository.lister()).thenAnswer((_) async => [routeExistante]);
      return creerCubit();
    },
    act: (cubit) async {
      await cubit.charger();
      await cubit.ouvrir(
        nature: NatureDuPeril.faction,
        peril: 10,
        usure: 1,
        renomPromis: 3,
      );
    },
    expect: () => [
      const RoutesChargement(),
      const RoutesPret(routes: [routeExistante]),
      const RoutesPret(
        routes: [routeExistante],
        alerte: 'Accès refusé : action réservée au rôle Greffier.',
      ),
    ],
  );

  blocTest<RoutesCubit, RoutesState>(
    'ouvrir avec un péril invalide émet une alerte avec le motif métier',
    build: () {
      when(() => repository.lister()).thenAnswer((_) async => []);
      return creerCubit();
    },
    act: (cubit) async {
      await cubit.charger();
      await cubit.ouvrir(
        nature: NatureDuPeril.bete,
        peril: 0,
        usure: 1,
        renomPromis: 2,
      );
    },
    expect: () => [
      const RoutesChargement(),
      const RoutesPret(routes: []),
      const RoutesPret(
        routes: [],
        alerte: 'Le péril doit être supérieur ou égal à 1.',
      ),
    ],
  );
}
