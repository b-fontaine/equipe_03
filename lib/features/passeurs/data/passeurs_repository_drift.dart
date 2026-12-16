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
            voie: passeur.voie,
            souffle: passeur.souffle,
            rang: Value(passeur.rang),
          ),
        );
    return _versEntite(ligne);
  }

  @override
  Future<List<Passeur>> lireTous() async {
    final lignes = await (_base.select(
      _base.passeurs,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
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
  Future<void> supprimer(int id) =>
      (_base.delete(_base.passeurs)..where((t) => t.id.equals(id))).go();

  Passeur _versEntite(PasseurLigne ligne) => Passeur(
    id: ligne.id,
    nom: ligne.nom,
    voie: ligne.voie,
    souffle: ligne.souffle,
    rang: ligne.rang,
  );
}
