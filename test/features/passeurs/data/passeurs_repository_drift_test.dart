// Test du repository drift des passeurs sur une base en mémoire : inscrire et attribuer un identifiant.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/passeurs/data/passeurs_repository_drift.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';

void main() {
  late BaseDeDonnees base;
  late PasseursRepositoryDrift repository;

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    repository = PasseursRepositoryDrift(base);
  });
  tearDown(() => base.close());

  test(
    'inscrit un passeur et renvoie sa version avec son identifiant',
    () async {
      final enregistre = await repository.inscrire(
        const Passeur(nom: 'Ondine', voie: 'Brume', souffle: 12),
      );

      expect(
        enregistre,
        const Passeur(
          id: 1,
          nom: 'Ondine',
          voie: 'Brume',
          souffle: 12,
          rang: 1,
        ),
      );
    },
  );

  test('donne un identifiant distinct à chaque passeur inscrit', () async {
    final premier = await repository.inscrire(
      const Passeur(nom: 'Ondine', voie: 'Brume', souffle: 12),
    );
    final second = await repository.inscrire(
      const Passeur(nom: 'Ysolde', voie: 'Brume', souffle: 12),
    );

    expect(premier.id, isNot(second.id));
  });
}
