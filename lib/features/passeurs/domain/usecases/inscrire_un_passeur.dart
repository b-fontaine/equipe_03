// Cas d'usage protégé : seul le greffier inscrit un passeur, au souffle du rang 1 de sa voie.
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../regles/voies.dart';
import '../repositories/passeurs_repository.dart';

/// Erreur levée quand la voie demandée n'existe pas dans le comptoir.
class VoieInconnue implements Exception {
  const VoieInconnue(this.nomVoie);

  final String nomVoie;

  @override
  String toString() => 'Voie inconnue : « $nomVoie ».';
}

class InscrireUnPasseur {
  InscrireUnPasseur(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Inscrit [nom] sur la voie [nomVoie] au souffle du rang 1 de cette voie.
  /// Lève [AccesRefuse] si le rôle n'est pas greffier, [VoieInconnue] si la voie n'existe pas.
  Future<Passeur> call({required String nom, required String nomVoie}) async {
    garde.verifier(_utilisateur);
    final voie = trouverVoie(nomVoie);
    if (voie == null) {
      throw VoieInconnue(nomVoie);
    }
    return _repository.inscrire(
      Passeur(nom: nom, voie: voie.nom, souffle: voie.souffleRangUn),
    );
  }
}
