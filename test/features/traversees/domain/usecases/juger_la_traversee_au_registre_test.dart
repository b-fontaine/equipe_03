// Test du cas d'usage JugerLaTraverseeAuRegistre sur une base en mémoire : le souffle baisse de l'usure,
// la traversée rejoint l'historique, et un passeur épuisé n'est pas jugé.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/data/passeurs_repository_drift.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/route_ouverte.dart';
import 'package:projet_fil_rouge/features/traversees/data/traversees_repository_drift.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/jugement.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/passage.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_de_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee_jugee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_la_traversee_au_registre.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';

void main() {
  late BaseDeDonnees base;
  late PasseursRepositoryDrift passeurs;
  late TraverseesRepositoryDrift traversees;
  late JugerLaTraverseeAuRegistre juger;
  const route = RouteOuverte(
    nature: NatureDuPeril.bete,
    peril: 17,
    usure: 3,
    renomPromis: 1,
  );

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    passeurs = PasseursRepositoryDrift(base);
    traversees = TraverseesRepositoryDrift(base);
    juger = JugerLaTraverseeAuRegistre(
      passeurs,
      JugerUneTraversee(UtilisateurCourantSimule(role: Role.greffier)),
      traversees,
    );
  });
  tearDown(() => base.close());

  test('le souffle reste intact en réussite et la traversée rejoint l’historique du passeur', () async {
    final ondine = await passeurs.inscrire(
      const Passeur(nom: 'Ondine', voie: 'Veneur', souffle: 12, rang: 1),
    );

    final resultat = await juger(
      idPasseur: ondine.id!,
      route: route,
      eclat: 11,
    );

    expect(resultat.souffle, 12);
    expect(
      resultat.jugement,
      const Jugement(total: 17, passage: Passage.tenue),
    );
    expect(await traversees.historiquePour(ondine.id!), [
      TraverseeJugee(
        passeurId: ondine.id!,
        route: const RouteDeTraversee(nature: NatureDuPeril.bete, peril: 17),
        eclat: 11,
        jugement: const Jugement(total: 17, passage: Passage.tenue),
        souffleApres: 12,
        soufflePerdu: 0,
        renomGagne: 1,
        rangAvant: 1,
        rangApres: 1,
      ),
    ]);
  });

  test(
    'une traversée qui fait monter le renom fait aussi changer le rang',
    () async {
      final ondine = await passeurs.inscrire(
        const Passeur(nom: 'Ondine', voie: 'Veneur', souffle: 12, renom: 95),
      );

      final resultat = await juger(
        idPasseur: ondine.id!,
        route: const RouteOuverte(
          nature: NatureDuPeril.bete,
          peril: 17,
          usure: 0,
          renomPromis: 10,
        ),
        eclat: 11,
      );

      expect(resultat.rang, 2);
      final historique = await traversees.historiquePour(ondine.id!);
      expect(historique.single.renomGagne, 10);
      expect(historique.single.rangAvant, 1);
      expect(historique.single.rangApres, 2);
      expect(historique.single.changeDeRang, isTrue);
    },
  );

  test(
    'un passeur épuisé n’est pas jugé et son historique reste vide',
    () async {
      final ondine = await passeurs.inscrire(
        const Passeur(nom: 'Ondine', voie: 'Veneur', souffle: 0, rang: 1),
      );

      await expectLater(
        juger(idPasseur: ondine.id!, route: route, eclat: 11),
        throwsA(isA<PasseurEpuise>()),
      );
      expect(await traversees.historiquePour(ondine.id!), isEmpty);
    },
  );
}
