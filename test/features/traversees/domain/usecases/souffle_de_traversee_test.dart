import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/data/passeurs_repository_drift.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/accorder_un_repos.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/route_ouverte.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/passage.dart';
import 'package:projet_fil_rouge/features/traversees/data/traversees_repository_drift.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_de_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_la_traversee_au_registre.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';

void main() {
  const route = RouteOuverte(
    nature: NatureDuPeril.bete,
    peril: 17,
    usure: 4,
    renomPromis: 0,
  );
  late BaseDeDonnees base;
  late PasseursRepositoryDrift passeurs;
  late UtilisateurCourantSimule utilisateur;
  late JugerUneTraversee juger;
  late JugerLaTraverseeAuRegistre jugerAuRegistre;
  late AccorderUnRepos accorderUnRepos;

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    passeurs = PasseursRepositoryDrift(base);
    utilisateur = UtilisateurCourantSimule(role: Role.greffier);
    juger = JugerUneTraversee(utilisateur);
    jugerAuRegistre = JugerLaTraverseeAuRegistre(
      passeurs,
      juger,
      TraverseesRepositoryDrift(base),
    );
    accorderUnRepos = AccorderUnRepos(passeurs, utilisateur);
  });
  tearDown(() => base.close());

  Future<int> inscrireAvecSouffle(int souffle) async {
    final inscrit = await passeurs.inscrire(
      Passeur(nom: 'Écho-des-Brumes', voie: 'Brume', souffle: souffle),
    );
    return inscrit.id!;
  }

  test('le cas d’usage de jugement refuse un passeur épuisé', () {
    expect(
      () => juger(
        passeur: const Passeur(
          nom: 'Écho-des-Brumes',
          voie: 'Brume',
          souffle: 0,
        ),
        route: const RouteDeTraversee(nature: NatureDuPeril.bete, peril: 17),
        eclat: 11,
      ),
      throwsA(isA<PasseurEpuise>()),
    );
  });

  test('préserve le souffle après une traversée tenue', () async {
    final id = await inscrireAvecSouffle(9);
    final resultat = await jugerAuRegistre(
      idPasseur: id,
      route: route,
      eclat: 11,
    );

    expect(resultat.jugement.passage, Passage.tenue);
    expect(resultat.souffle, 9);
    expect((await passeurs.lister()).single.souffle, 9);
  });

  test('applique le plancher à zéro après une traversée rompue', () async {
    final id = await inscrireAvecSouffle(2);
    final resultat = await jugerAuRegistre(
      idPasseur: id,
      route: route,
      eclat: 10,
    );

    expect(resultat.jugement.passage, Passage.rompue);
    expect(resultat.souffle, 0);
    await expectLater(
      jugerAuRegistre(idPasseur: id, route: route, eclat: 11),
      throwsA(isA<PasseurEpuise>()),
    );
    expect((await passeurs.lister()).single.souffle, 0);
  });

  test('le repos rétablit le souffle de départ et permet de rejuger', () async {
    final id = await inscrireAvecSouffle(0);

    expect(await accorderUnRepos(id), 12);
    expect((await passeurs.lister()).single.souffle, 12);
    final resultat = await jugerAuRegistre(
      idPasseur: id,
      route: route,
      eclat: 11,
    );
    expect(resultat.souffle, 12);
  });

  test('la pleine cendrelune évite l’usure et exige du souffle', () async {
    final id = await inscrireAvecSouffle(4);
    const routePerilleuse = RouteOuverte(
      nature: NatureDuPeril.bete,
      peril: 99,
      usure: 4,
      renomPromis: 0,
    );
    final resultat = await jugerAuRegistre(
      idPasseur: id,
      route: routePerilleuse,
      eclat: 20,
    );

    expect(resultat.jugement.passage, Passage.tenuePleineLune);
    expect(resultat.souffle, 4);
    final epuise = await inscrireAvecSouffle(0);
    await expectLater(
      jugerAuRegistre(idPasseur: epuise, route: routePerilleuse, eclat: 20),
      throwsA(isA<PasseurEpuise>()),
    );
  });

  test('un passeur encore valide ne reçoit pas de repos', () async {
    final id = await inscrireAvecSouffle(3);

    await expectLater(accorderUnRepos(id), throwsA(isA<PasseurNonEpuise>()));
    expect((await passeurs.lister()).single.souffle, 3);
  });

  test('le rôle passeur ne peut ni juger ni accorder un repos', () async {
    final valide = await inscrireAvecSouffle(3);
    final epuise = await inscrireAvecSouffle(0);
    utilisateur.role = Role.passeur;

    await expectLater(
      jugerAuRegistre(idPasseur: valide, route: route, eclat: 11),
      throwsA(isA<AccesRefuse>()),
    );
    await expectLater(accorderUnRepos(epuise), throwsA(isA<AccesRefuse>()));
    expect((await passeurs.lister()).map((passeur) => passeur.souffle), [3, 0]);
  });

  test('deux jugements concurrents cumulent bien leur usure', () async {
    final id = await inscrireAvecSouffle(9);

    await Future.wait([
      jugerAuRegistre(idPasseur: id, route: route, eclat: 10),
      jugerAuRegistre(idPasseur: id, route: route, eclat: 10),
    ]);

    expect((await passeurs.lister()).single.souffle, 1);
  });
}
