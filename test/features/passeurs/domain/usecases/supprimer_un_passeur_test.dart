// Test du cas d'usage SupprimerUnPasseur : seul le greffier retire une fiche du registre.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/supprimer_un_passeur.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  late MockPasseursRepository repository;

  setUp(() {
    repository = MockPasseursRepository();
    when(() => repository.supprimer(any())).thenAnswer((_) async {});
  });

  test('le greffier supprime une fiche du registre', () async {
    final supprimer = SupprimerUnPasseur(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    await supprimer(1);

    verify(() => repository.supprimer(1)).called(1);
  });

  test('le passeur ne peut pas supprimer une fiche, même la sienne', () async {
    final supprimer = SupprimerUnPasseur(
      repository,
      UtilisateurCourantSimule(identifiant: 'ondine', role: Role.passeur),
    );

    await expectLater(supprimer(1), throwsA(isA<AccesRefuse>()));
    verifyNever(() => repository.supprimer(any()));
  });
}
