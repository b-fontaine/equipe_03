// Implémentation du contrat PasseursRepository avec la base drift.
import 'package:drift/drift.dart';

import '../../../core/data/base_de_donnees.dart';
import '../domain/entities/passeur.dart';
import '../domain/repositories/passeurs_repository.dart';

class PasseursRepositoryDrift implements PasseursRepository {
  PasseursRepositoryDrift(this._base);

  final BaseDeDonnees _base;

  @override
  Future<Passeur> inscrire(Passeur passeur) async {
    final ligne = await _base
        .into(_base.passeurs)
        .insertReturning(
          PasseursCompanion.insert(
            nom: passeur.nom,
            proprietaire: Value(passeur.proprietaire),
            voie: passeur.voie,
            souffle: passeur.souffle,
            rang: Value(passeur.rang),
            renom: Value(passeur.renom),
          ),
        );
    return _versEntite(ligne);
  }

  @override
  Future<List<Passeur>> lister() async {
    final lecture = _base.select(_base.passeurs)
      ..orderBy([(ligne) => OrderingTerm.asc(ligne.id)]);
    final lignes = await lecture.get();
    return lignes.map(_versEntite).toList();
  }

  @override
  Future<Passeur?> lireParId(int id) async {
    final ligne = await (_base.select(
      _base.passeurs,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return ligne == null ? null : _versEntite(ligne);
  }

  @override
  Future<void> modifier(Passeur passeur) async {
    final id = passeur.id;
    if (id == null) {
      throw ArgumentError(
        'Une fiche sans identifiant ne peut pas être modifiée.',
      );
    }
    await (_base.update(_base.passeurs)..where((t) => t.id.equals(id))).write(
      PasseursCompanion(
        nom: Value(passeur.nom),
        voie: Value(passeur.voie),
        souffle: Value(passeur.souffle),
        rang: Value(passeur.rang),
      ),
    );
  }

  @override
  Future<void> renommer(int id, String nom) async {
    final nombre = await (_base.update(
      _base.passeurs,
    )..where((p) => p.id.equals(id))).write(PasseursCompanion(nom: Value(nom)));
    if (nombre == 0) throw const PasseurIntrouvable();
  }

  @override
  Future<void> supprimer(int id) =>
      (_base.delete(_base.passeurs)..where((t) => t.id.equals(id))).go();

  @override
  Future<T> modifierProgression<T>(
    int id,
    ({int souffle, int renom, int rang, T resultat}) Function(Passeur)
    calculer, {
    Future<void> Function(T)? enregistrer,
  }) => _base.transaction(() async {
    final lecture = _base.select(_base.passeurs)
      ..where((ligne) => ligne.id.equals(id));
    final ligne = await lecture.getSingleOrNull();
    if (ligne == null) throw const PasseurIntrouvable();

    final (:souffle, :renom, :rang, :resultat) = calculer(_versEntite(ligne));
    if ((souffle, renom, rang) != (ligne.souffle, ligne.renom, ligne.rang)) {
      final ecriture = _base.update(_base.passeurs)
        ..where((passeur) => passeur.id.equals(id));
      await ecriture.write(
        PasseursCompanion(
          souffle: Value(souffle),
          renom: Value(renom),
          rang: Value(rang),
        ),
      );
    }
    if (enregistrer != null) await enregistrer(resultat);
    return resultat;
  });

  Passeur _versEntite(PasseurLigne ligne) => Passeur(
    id: ligne.id,
    proprietaire: ligne.proprietaire,
    nom: ligne.nom,
    voie: ligne.voie,
    souffle: ligne.souffle,
    rang: ligne.rang,
    renom: ligne.renom,
  );
}
