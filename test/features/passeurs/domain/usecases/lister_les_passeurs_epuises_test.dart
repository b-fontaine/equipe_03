// Test du cas d'usage ListerLesPasseursEpuises : seul le greffier voit les passeurs à souffle nul.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/lister_les_passeurs_epuises.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  late MockPasseursRepository repository;

  setUp(() {
    repository = MockPasseursRepository();
    when(() => repository.lister()).thenAnswer(
      (_) async => [
        const Passeur(id: 1, nom: 'Ondine', voie: 'Brume', souffle: 0),
        const Passeur(id: 2, nom: 'Corbeau', voie: 'Brume', souffle: 4),
      ],
    );
  });

  test('le greffier voit seulement les passeurs à souffle nul', () async {
    final lister = ListerLesPasseursEpuises(
      repository,
      UtilisateurCourantSimule(role: Role.greffier),
    );

    final epuises = await lister();

    expect(epuises.map((p) => p.nom), ['Ondine']);
  });

  test('le passeur ne voit pas la liste des épuisés', () async {
    final lister = ListerLesPasseursEpuises(
      repository,
      UtilisateurCourantSimule(role: Role.passeur),
    );

    await expectLater(lister(), throwsA(isA<AccesRefuse>()));
    verifyNever(() => repository.lister());
  });
}
