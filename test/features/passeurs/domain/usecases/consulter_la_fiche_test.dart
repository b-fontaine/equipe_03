// Test du cas d'usage ConsulterLaFiche : la fiche d'un passeur avec son historique, ou une erreur s'il n'existe pas.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/fiche_du_passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/repositories/passeurs_repository.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/consulter_la_fiche.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/jugement.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/passage.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_de_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee_jugee.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  late MockPasseursRepository passeurs;
  late MockTraverseesRepository traversees;

  setUp(() {
    passeurs = MockPasseursRepository();
    traversees = MockTraverseesRepository();
  });

  test('renvoie la fiche du passeur avec son historique', () async {
    const ondine = Passeur(id: 1, nom: 'Ondine', voie: 'Brume', souffle: 9);
    const traversee = TraverseeJugee(
      passeurId: 1,
      route: RouteDeTraversee(nature: NatureDuPeril.bete, peril: 17),
      eclat: 11,
      jugement: Jugement(total: 17, passage: Passage.tenue),
      souffleApres: 9,
      renomGagne: 0,
      rangAvant: 1,
      rangApres: 1,
    );
    when(() => passeurs.lireParId(1)).thenAnswer((_) async => ondine);
    when(() => traversees.historiquePour(1))
        .thenAnswer((_) async => [traversee]);

    final fiche = await ConsulterLaFiche(passeurs, traversees)(1);

    expect(
      fiche,
      const FicheDuPasseur(passeur: ondine, historique: [traversee]),
    );
  });

  test('lève PasseurIntrouvable si le passeur n’existe pas', () async {
    when(() => passeurs.lireParId(99)).thenAnswer((_) async => null);

    await expectLater(
      ConsulterLaFiche(passeurs, traversees)(99),
      throwsA(isA<PasseurIntrouvable>()),
    );
    verifyNever(() => traversees.historiquePour(any()));
  });
}
