// Test du repository drift de l'historique des traversées, sur une base en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/passeurs/data/passeurs_repository_drift.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/traversees/data/traversees_repository_drift.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/jugement.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/passage.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_de_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee_jugee.dart';

void main() {
  late BaseDeDonnees base;
  late PasseursRepositoryDrift passeurs;
  late TraverseesRepositoryDrift traversees;

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    passeurs = PasseursRepositoryDrift(base);
    traversees = TraverseesRepositoryDrift(base);
  });
  tearDown(() => base.close());

  TraverseeJugee traversee({
    required int passeurId,
    required int eclat,
    required int souffleApres,
    int renomGagne = 0,
    int rangAvant = 1,
    int rangApres = 1,
  }) => TraverseeJugee(
    passeurId: passeurId,
    route: const RouteDeTraversee(nature: NatureDuPeril.bete, peril: 17),
    eclat: eclat,
    jugement: const Jugement(total: 17, passage: Passage.tenue),
    souffleApres: souffleApres,
    renomGagne: renomGagne,
    rangAvant: rangAvant,
    rangApres: rangApres,
  );

  test(
    'une traversée enregistrée figure dans l’historique de son passeur',
    () async {
      final ondine = await passeurs.inscrire(
        const Passeur(nom: 'Ondine', voie: 'Brume', souffle: 12),
      );
      final enregistree = traversee(
        passeurId: ondine.id!,
        eclat: 11,
        souffleApres: 9,
      );

      await traversees.enregistrer(enregistree);

      expect(await traversees.historiquePour(ondine.id!), [enregistree]);
    },
  );

  test(
    'l’historique ne mêle pas les passeurs et suit l’ordre des jugements',
    () async {
      final ondine = await passeurs.inscrire(
        const Passeur(nom: 'Ondine', voie: 'Brume', souffle: 12),
      );
      final corbeau = await passeurs.inscrire(
        const Passeur(nom: 'Corbeau', voie: 'Brume', souffle: 12),
      );
      await traversees.enregistrer(
        traversee(passeurId: ondine.id!, eclat: 11, souffleApres: 9),
      );
      await traversees.enregistrer(
        traversee(passeurId: corbeau.id!, eclat: 10, souffleApres: 8),
      );
      await traversees.enregistrer(
        traversee(passeurId: ondine.id!, eclat: 7, souffleApres: 7),
      );

      final historique = await traversees.historiquePour(ondine.id!);

      expect(historique.map((t) => t.eclat), [11, 7]);
      expect(historique.map((t) => t.souffleApres), [9, 7]);
    },
  );

  test(
    'le renom gagné et le changement de rang sont conservés dans l’historique',
    () async {
      final ondine = await passeurs.inscrire(
        const Passeur(nom: 'Ondine', voie: 'Brume', souffle: 12),
      );
      await traversees.enregistrer(
        traversee(
          passeurId: ondine.id!,
          eclat: 11,
          souffleApres: 9,
          renomGagne: 10,
          rangAvant: 1,
          rangApres: 2,
        ),
      );

      final historique = await traversees.historiquePour(ondine.id!);

      expect(historique.single.renomGagne, 10);
      expect(historique.single.rangAvant, 1);
      expect(historique.single.rangApres, 2);
      expect(historique.single.changeDeRang, isTrue);
    },
  );

  test('supprimer un passeur supprime aussi son historique', () async {
    final ondine = await passeurs.inscrire(
      const Passeur(nom: 'Ondine', voie: 'Brume', souffle: 12),
    );
    await traversees.enregistrer(
      traversee(passeurId: ondine.id!, eclat: 11, souffleApres: 9),
    );

    await passeurs.supprimer(ondine.id!);

    expect(await traversees.historiquePour(ondine.id!), isEmpty);
  });
}
