// Test du cas d'usage InscrireUnPasseur : garde du greffier, souffle du rang 1 de la voie, voie inconnue.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/inscrire_un_passeur.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  late MockPasseursRepository repository;

  setUpAll(() {
    registerFallbackValue(const Passeur(nom: '', voie: '', souffle: 0));
  });

  setUp(() {
    repository = MockPasseursRepository();
    when(() => repository.inscrire(any())).thenAnswer(
      (invocation) async => invocation.positionalArguments.first as Passeur,
    );
  });

  test(
    'le greffier inscrit un passeur avec le souffle du rang 1 de la voie',
    () async {
      final inscrire = InscrireUnPasseur(
        repository,
        UtilisateurCourantSimule(role: Role.greffier),
      );

      final passeur = await inscrire(nom: 'Ondine', nomVoie: 'veneur');

      expect(passeur.nom, 'Ondine');
      expect(passeur.voie, 'veneur');
      expect(passeur.souffle, 30);
      expect(passeur.rang, 1);
      verify(() => repository.inscrire(passeur)).called(1);
    },
  );

  test('refuse au passeur d’inscrire, sans rien enregistrer', () async {
    final inscrire = InscrireUnPasseur(
      repository,
      UtilisateurCourantSimule(role: Role.passeur),
    );

    await expectLater(
      inscrire(nom: 'Ondine', nomVoie: 'veneur'),
      throwsA(isA<AccesRefuse>()),
    );
    verifyNever(() => repository.inscrire(any()));
  });

  test('refuse une voie inconnue, sans rien enregistrer', () async {
    final inscrire = InscrireUnPasseur(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    await expectLater(
      inscrire(nom: 'Ondine', nomVoie: 'Inconnue'),
      throwsA(isA<VoieInconnue>()),
    );
    verifyNever(() => repository.inscrire(any()));
  });
}
