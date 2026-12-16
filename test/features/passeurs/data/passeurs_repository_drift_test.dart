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

  test(
    'lire tous renvoie chaque passeur inscrit, dans l’ordre d’inscription',
    () async {
      await repository.inscrire(
        const Passeur(nom: 'Ondine', voie: 'Brume', souffle: 12),
      );
      await repository.inscrire(
        const Passeur(nom: 'Ysolde', voie: 'Brume', souffle: 12),
      );

      final registre = await repository.lireTous();

      expect(registre.map((p) => p.nom), ['Ondine', 'Ysolde']);
    },
  );

  test('lire par identifiant renvoie null si la fiche n’existe pas', () async {
    expect(await repository.lireParId(42), isNull);
  });

  test('modifier remplace les valeurs de la fiche', () async {
    final inscrit = await repository.inscrire(
      const Passeur(nom: 'Ondine', voie: 'Brume', souffle: 12),
    );

    await repository.modifier(
      Passeur(
        id: inscrit.id,
        nom: 'Ondine',
        voie: 'Brume',
        souffle: 9,
        rang: 2,
      ),
    );

    expect(
      await repository.lireParId(inscrit.id!),
      Passeur(
        id: inscrit.id,
        nom: 'Ondine',
        voie: 'Brume',
        souffle: 9,
        rang: 2,
      ),
    );
  });

  test('supprimer retire la fiche du registre', () async {
    final inscrit = await repository.inscrire(
      const Passeur(nom: 'Ondine', voie: 'Brume', souffle: 12),
    );

    await repository.supprimer(inscrit.id!);

    expect(await repository.lireTous(), isEmpty);
  });
}
