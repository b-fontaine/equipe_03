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

  Passeur _versEntite(PasseurLigne ligne) => Passeur(
    id: ligne.id,
    nom: ligne.nom,
    voie: ligne.voie,
    souffle: ligne.souffle,
    rang: ligne.rang,
  );
}
