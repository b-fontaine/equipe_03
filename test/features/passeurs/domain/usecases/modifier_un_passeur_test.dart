// Test du cas d'usage ModifierUnPasseur : le greffier modifie tout, le passeur sa seule fiche, sans changer son nom.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/repositories/passeurs_repository.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/modifier_un_passeur.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  const ondine = Passeur(id: 1, nom: 'ondine', voie: 'Brume', souffle: 12);
  const ondineUsee = Passeur(id: 1, nom: 'ondine', voie: 'Brume', souffle: 9);
  late MockPasseursRepository repository;

  setUpAll(() => registerFallbackValue(ondine));

  setUp(() {
    repository = MockPasseursRepository();
    when(() => repository.lireParId(1)).thenAnswer((_) async => ondine);
    when(() => repository.modifier(any())).thenAnswer((_) async {});
  });

  test('le greffier modifie n’importe quelle fiche', () async {
    final modifier = ModifierUnPasseur(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    await modifier(ondineUsee);

    verify(() => repository.modifier(ondineUsee)).called(1);
  });

  test('le passeur modifie sa propre fiche', () async {
    final modifier = ModifierUnPasseur(
      repository,
      UtilisateurCourantSimule(identifiant: 'ondine', role: Role.passeur),
    );

    await modifier(ondineUsee);

    verify(() => repository.modifier(ondineUsee)).called(1);
  });

  test(
    'le passeur ne modifie pas la fiche d’un autre, rien n’est écrit',
    () async {
      final modifier = ModifierUnPasseur(
        repository,
        UtilisateurCourantSimule(identifiant: 'ysolde', role: Role.passeur),
      );

      await expectLater(modifier(ondineUsee), throwsA(isA<AccesRefuse>()));
      verifyNever(() => repository.modifier(any()));
    },
  );

  test('le passeur ne peut pas changer le nom de sa fiche', () async {
    final modifier = ModifierUnPasseur(
      repository,
      UtilisateurCourantSimule(identifiant: 'ondine', role: Role.passeur),
    );

    await expectLater(
      modifier(const Passeur(id: 1, nom: 'ysolde', voie: 'Brume', souffle: 12)),
      throwsA(isA<AccesRefuse>()),
    );
    verifyNever(() => repository.modifier(any()));
  });

  test('modifier une fiche inconnue lève PasseurIntrouvable', () async {
    when(() => repository.lireParId(99)).thenAnswer((_) async => null);
    final modifier = ModifierUnPasseur(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    await expectLater(
      modifier(const Passeur(id: 99, nom: 'x', voie: 'Brume', souffle: 1)),
      throwsA(isA<PasseurIntrouvable>()),
    );
    verifyNever(() => repository.modifier(any()));
  });
}
