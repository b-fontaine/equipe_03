// Test du cas d'usage ListerLesPasseursQuiChangentDeRang : projection du rang sur la route ouverte.
// On suppose une tenue ordinaire ; un passeur épuisé ne peut pas être jugé, donc il n'est pas compté.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/projection_de_rang.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/lister_les_passeurs_qui_changent_de_rang.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/route_ouverte.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  const route = RouteOuverte(
    nature: NatureDuPeril.bete,
    peril: 17,
    usure: 0,
    renomPromis: 10,
  );
  late MockPasseursRepository repository;

  setUp(() => repository = MockPasseursRepository());

  ListerLesPasseursQuiChangentDeRang lister(Role role) =>
      ListerLesPasseursQuiChangentDeRang(
        repository,
        UtilisateurCourantSimule(role: role),
      );

  test(
    'le greffier voit ceux dont le renom projeté franchit un seuil de rang',
    () async {
      const ondine = Passeur(
        id: 1,
        nom: 'Ondine',
        voie: 'Brume',
        souffle: 12,
        renom: 95,
      );
      when(() => repository.lister()).thenAnswer(
        (_) async => [
          ondine,
          const Passeur(
            id: 2,
            nom: 'Corbeau',
            voie: 'Brume',
            souffle: 12,
            renom: 10,
          ),
        ],
      );

      final projections = await lister(Role.greffier)(route);

      expect(projections, [
        const ProjectionDeRang(passeur: ondine, rangProjete: 2),
      ]);
    },
  );

  test('le seuil est inclus : 90 plus 10 fait passer au rang 2', () async {
    const passeur = Passeur(
      id: 1,
      nom: 'Ondine',
      voie: 'Brume',
      souffle: 12,
      renom: 90,
    );
    when(() => repository.lister()).thenAnswer((_) async => [passeur]);

    final projections = await lister(Role.greffier)(route);

    expect(projections.single.rangProjete, 2);
    expect(projections.single.rangActuel, 1);
  });

  test('un passeur déjà au rang 2 qui reste sous le seuil suivant n’est pas compté', () async {
    when(() => repository.lister()).thenAnswer(
      (_) async => [
        const Passeur(
          id: 3,
          nom: 'Héraut',
          voie: 'Brume',
          souffle: 12,
          rang: 2,
          renom: 250,
        ),
      ],
    );

    final projections = await lister(Role.greffier)(route);

    expect(projections, isEmpty);
  });

  test('un passeur épuisé n’est pas compté, même si son renom franchirait un seuil', () async {
    when(() => repository.lister()).thenAnswer(
      (_) async => [
        const Passeur(id: 4, nom: 'Écho', voie: 'Brume', souffle: 0, renom: 95),
      ],
    );

    final projections = await lister(Role.greffier)(route);

    expect(projections, isEmpty);
  });

  test('le passeur ne voit pas la projection et rien n’est lu', () async {
    await expectLater(lister(Role.passeur)(route), throwsA(isA<AccesRefuse>()));
    verifyNever(() => repository.lister());
  });
}
