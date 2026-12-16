// Test du cas d'usage LireRegistre : le greffier et le passeur lisent tout le registre, le joueur non.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/lire_registre.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  const ondine = Passeur(id: 1, nom: 'ondine', voie: 'Brume', souffle: 12);
  late MockPasseursRepository repository;

  setUp(() {
    repository = MockPasseursRepository();
    when(() => repository.lireTous()).thenAnswer((_) async => [ondine]);
  });

  test('le greffier lit tout le registre', () async {
    final lire = LireRegistre(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    expect(await lire(), [ondine]);
  });

  test('le passeur lit aussi tout le registre', () async {
    final lire = LireRegistre(
      repository,
      UtilisateurCourantSimule(role: Role.passeur),
    );

    expect(await lire(), [ondine]);
  });

  test('un rôle sans accès au registre est refusé, sans rien lire', () async {
    final lire = LireRegistre(
      repository,
      UtilisateurCourantSimule(role: Role.joueur),
    );

    await expectLater(lire(), throwsA(isA<AccesRefuse>()));
    verifyNever(() => repository.lireTous());
  });
}
