// Tests du InscriptionCubit avec blocTest : pour chaque issue de l'inscription, la suite d'états attendue.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/inscrire_un_passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/inscription_cubit.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/inscription_state.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  const passeurEnregistre = Passeur(
    id: 1,
    nom: 'Ondine',
    voie: 'veneur',
    souffle: 30,
  );
  late MockPasseursRepository repository;

  setUpAll(() => registerFallbackValue(passeurEnregistre));

  setUp(() {
    repository = MockPasseursRepository();
    when(() => repository.inscrire(any()))
        .thenAnswer((_) async => passeurEnregistre);
  });

  InscriptionCubit construire(Role role) => InscriptionCubit(
    inscrireUnPasseur: InscrireUnPasseur(
      repository,
      UtilisateurCourantSimule(role: role),
    ),
  );

  blocTest<InscriptionCubit, InscriptionState>(
    'le greffier inscrit : l’état affiche le passeur enregistré',
    build: () => construire(Role.greffier),
    act: (cubit) => cubit.inscrire(nom: 'Ondine', nomVoie: 'veneur'),
    expect: () => [const InscriptionReussie(passeurEnregistre)],
  );

  blocTest<InscriptionCubit, InscriptionState>(
    'le passeur est refusé : une explication s’affiche, rien n’est enregistré',
    build: () => construire(Role.passeur),
    act: (cubit) => cubit.inscrire(nom: 'Ondine', nomVoie: 'veneur'),
    expect: () => [
      isA<InscriptionRefusee>().having(
        (s) => s.message,
        'message',
        contains('Accès refusé'),
      ),
    ],
    verify: (_) => verifyNever(() => repository.inscrire(any())),
  );

  blocTest<InscriptionCubit, InscriptionState>(
    'une voie inconnue est refusée avec son motif',
    build: () => construire(Role.greffier),
    act: (cubit) => cubit.inscrire(nom: 'Ondine', nomVoie: 'Inconnue'),
    expect: () => [
      isA<InscriptionRefusee>().having(
        (s) => s.message,
        'message',
        contains('Voie inconnue'),
      ),
    ],
    verify: (_) => verifyNever(() => repository.inscrire(any())),
  );

  blocTest<InscriptionCubit, InscriptionState>(
    'une erreur de la base affiche un état d’erreur',
    setUp: () =>
        when(() => repository.inscrire(any()))
            .thenThrow(Exception('base indisponible')),
    build: () => construire(Role.greffier),
    act: (cubit) => cubit.inscrire(nom: 'Ondine', nomVoie: 'veneur'),
    expect: () => [isA<InscriptionErreur>()],
  );
}
