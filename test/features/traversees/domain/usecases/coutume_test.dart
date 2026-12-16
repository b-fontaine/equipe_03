import 'package:drift/native.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/renommer_un_passeur.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/repositories/passeurs_repository.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/inscrire_un_passeur.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/routes/domain/usecases/ouvrir_une_route.dart';
import 'package:projet_fil_rouge/features/traversees/domain/repositories/traversees_repository.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_la_traversee_au_registre.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';

void main() {
  late BaseDeDonnees base;
  setUp(() async {
    await sl.reset();
    base = BaseDeDonnees(NativeDatabase.memory());
    configurerDependances(base: base);
    sl<UtilisateurCourantSimule>().role = Role.greffier;
  });
  tearDown(sl.reset);
  test(
    'US7 • le propriétaire renomme sa fiche sans toucher à son homonyme',
    () async {
      final u = sl<UtilisateurCourantSimule>();
      final inscrire = sl<InscrireUnPasseur>();
      final a = await inscrire(
        nom: 'Aube',
        nomVoie: 'veneur',
        proprietaire: u.identifiant,
      );
      final b = await inscrire(
        nom: 'Aube',
        nomVoie: 'pisteur',
        proprietaire: 'autre',
      );
      u.role = Role.passeur;
      final renommer = sl<RenommerUnPasseur>();
      await renommer(a.id!, 'Prime');
      await expectLater(renommer(b.id!, 'Prime'), throwsA(isA<AccesRefuse>()));
      final repo = sl<PasseursRepository>();
      final fiche = (await repo.lireParId(a.id!))!;
      expect(
        (fiche.nom, fiche.souffle, fiche.renom, fiche.rang),
        ('Prime', 30, 0, 1),
      );
      expect(await repo.lireParId(b.id!), b);
    },
  );
  for (final (voie, maximum) in [
    ('veneur', 30),
    ('pisteur', 22),
    ('lanternier', 16),
    ('heraut', 24),
  ]) {
    test('US1 • $voie commence au rang 1', () async {
      final p = await sl<InscrireUnPasseur>()(nom: ' Aube ', nomVoie: voie);
      expect(
        (p.nom, p.voie, p.rang, p.souffle, p.renom),
        ('Aube', voie, 1, maximum, 0),
      );
    });
  }
  test('US1 • refuse le nom vide', () async {
    await expectLater(
      sl<InscrireUnPasseur>()(nom: '  ', nomVoie: 'veneur'),
      throwsA(isA<Exception>()),
    );
    expect(await sl<PasseursRepository>().lister(), isEmpty);
  });
  // Les sept exemples chiffrés du thème A. Chaque cas repart d'une base vide.
  for (final (
        numero,
        voie,
        rang,
        renom,
        souffle,
        nature,
        peril,
        usure,
        promis,
        eclat,
        attendu,
      )
      in [
        (
          1,
          'veneur',
          1,
          0,
          30,
          'bete',
          17,
          6,
          100,
          11,
          (17, 'tenue', 0, 100, 2, 40),
        ),
        (
          2,
          'veneur',
          1,
          0,
          30,
          'bete',
          17,
          6,
          100,
          10,
          (16, 'rompue', 6, 25, 1, 24),
        ),
        (
          3,
          'veneur',
          5,
          1000,
          70,
          'bete',
          5,
          6,
          100,
          1,
          (11, 'rompue_lune_noire', 12, 1025, 5, 58),
        ),
        (
          4,
          'lanternier',
          1,
          0,
          16,
          'bete',
          40,
          8,
          100,
          20,
          (21, 'tenue_pleine_lune', 0, 150, 2, 22),
        ),
        (
          5,
          'pisteur',
          1,
          0,
          5,
          'terrain',
          10,
          6,
          100,
          3,
          (9, 'rompue', 5, 25, 1, 0),
        ),
        (6, 'pisteur', 1, 25, 0, 'terrain', 10, 6, 100, 12, null),
        (
          7,
          'heraut',
          1,
          50,
          24,
          'faction',
          10,
          4,
          400,
          10,
          (16, 'tenue', 0, 450, 3, 40),
        ),
      ]) {
    test('US2 à US7 • cas officiel $numero', () async {
      final repo = sl<PasseursRepository>();
      final p = await repo.inscrire(
        Passeur(
          nom: 'Aube',
          voie: voie,
          rang: rang,
          renom: renom,
          souffle: souffle,
        ),
      );
      final route = await sl<OuvrirUneRoute>()(
        nature: NatureDuPeril.values.byName(nature),
        peril: peril,
        usure: usure,
        renomPromis: promis,
      );
      final id = p.id!;
      final action = sl<JugerLaTraverseeAuRegistre>()(
        idPasseur: id,
        route: route,
        eclat: eclat,
      );
      final historique = sl<TraverseesRepository>();
      if (attendu == null) {
        await expectLater(action, throwsA(isA<PasseurEpuise>()));
        expect(await repo.lireParId(id), p);
        expect(await historique.historiquePour(id), isEmpty);
        return;
      }
      await action;
      final fiche = (await repo.lireParId(id))!;
      final trace = (await historique.historiquePour(id)).single;
      expect((
        trace.jugement.total,
        trace.jugement.passage.code,
        trace.soufflePerdu,
        fiche.renom,
        fiche.rang,
        fiche.souffle,
      ), attendu);
      expect(trace.routeId, route.id);
      expect(trace.souffleApres, fiche.souffle);
    });
  }
  test('US7 • une erreur de journalisation annule la progression', () async {
    final repo = sl<PasseursRepository>();
    final p = await repo.inscrire(
      const Passeur(nom: 'Aube', voie: 'veneur', souffle: 30),
    );
    final route = await sl<OuvrirUneRoute>()(
      nature: NatureDuPeril.bete,
      peril: 17,
      usure: 6,
      renomPromis: 100,
    );
    await base.customStatement(
      "CREATE TRIGGER refus BEFORE INSERT ON traversees BEGIN SELECT RAISE(ABORT, 'refus'); END",
    );
    await expectLater(
      sl<JugerLaTraverseeAuRegistre>()(
        idPasseur: p.id!,
        route: route,
        eclat: 11,
      ),
      throwsA(isA<Exception>()),
    );
    expect(await repo.lireParId(p.id!), p);
  });
}
