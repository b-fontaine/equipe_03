import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/data/passeurs_repository_drift.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/accorder_un_repos.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/route_ouverte.dart';
import 'package:projet_fil_rouge/features/traversees/data/traversees_repository_drift.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_la_traversee_au_registre.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';

void main() {
  late BaseDeDonnees base;
  late PasseursRepositoryDrift passeurs;
  late JugerLaTraverseeAuRegistre juger;
  late AccorderUnRepos accorderUnRepos;

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    passeurs = PasseursRepositoryDrift(base);
    final greffier = UtilisateurCourantSimule(role: Role.greffier);
    juger = JugerLaTraverseeAuRegistre(
      passeurs,
      JugerUneTraversee(greffier),
      TraverseesRepositoryDrift(base),
    );
    accorderUnRepos = AccorderUnRepos(passeurs, greffier);
  });
  tearDown(() => base.close());

  Future<int> inscrire({int renom = 0, int rang = 1, int souffle = 12}) async {
    final passeur = await passeurs.inscrire(
      Passeur(
        nom: 'Écho-des-Brumes',
        voie: 'Brume',
        souffle: souffle,
        renom: renom,
        rang: rang,
      ),
    );
    return passeur.id!;
  }

  RouteOuverte route(int renomPromis, {int usure = 0}) => RouteOuverte(
    nature: NatureDuPeril.bete,
    peril: 17,
    usure: usure,
    renomPromis: renomPromis,
  );

  for (final (eclat, gain) in [(11, 101), (20, 151), (10, 25), (1, 25)]) {
    test('un éclat de $eclat rapporte $gain points pour 101 promis', () async {
      final id = await inscrire();
      final jugement = await juger(
        idPasseur: id,
        route: route(101),
        eclat: eclat,
      );

      expect(jugement.renomGagne, gain);
      expect((await passeurs.lireParId(id))?.renom, gain);
    });
  }

  test('atteint le rang supérieur exactement au seuil de 100', () async {
    final id = await inscrire(renom: 98);

    await juger(idPasseur: id, route: route(1), eclat: 11);
    final avant = await passeurs.lireParId(id);
    expect((avant?.renom, avant?.rang, avant?.souffle), (99, 1, 12));

    final resultat = await juger(idPasseur: id, route: route(1), eclat: 11);
    final apres = await passeurs.lireParId(id);
    expect((resultat.rangAvant, resultat.rang), (1, 2));
    expect((apres?.renom, apres?.rang, apres?.souffle), (100, 2, 18));
  });

  test('franchit plusieurs seuils et cumule le renom au rang 5', () async {
    final id = await inscrire(renom: 50);
    await juger(idPasseur: id, route: route(550), eclat: 11);
    final apresTroisRangs = await passeurs.lireParId(id);
    expect(
      (apresTroisRangs?.renom, apresTroisRangs?.rang, apresTroisRangs?.souffle),
      (600, 4, 30),
    );

    await juger(idPasseur: id, route: route(800), eclat: 11);
    await juger(idPasseur: id, route: route(25), eclat: 11);
    final auPlafond = await passeurs.lireParId(id);
    expect(
      (auPlafond?.renom, auPlafond?.rang, auPlafond?.souffle),
      (1425, 5, 36),
    );
  });

  test(
    'un rang gagné à bout de souffle augmente le maximum au repos',
    () async {
      final id = await inscrire(souffle: 4);
      await juger(idPasseur: id, route: route(400, usure: 4), eclat: 10);
      final apres = await passeurs.lireParId(id);
      expect((apres?.renom, apres?.rang, apres?.souffle), (100, 2, 0));
      await expectLater(
        juger(idPasseur: id, route: route(100), eclat: 11),
        throwsA(isA<PasseurEpuise>()),
      );
      expect(await accorderUnRepos(id), 18);
      expect((await passeurs.lireParId(id))?.renom, 100);
    },
  );

  test('cumule les gains de deux jugements en cours simultanément', () async {
    final id = await inscrire();
    await Future.wait([
      juger(idPasseur: id, route: route(60), eclat: 11),
      juger(idPasseur: id, route: route(60), eclat: 11),
    ]);

    final passeur = await passeurs.lireParId(id);
    expect((passeur?.renom, passeur?.rang, passeur?.souffle), (120, 2, 18));
  });
}
