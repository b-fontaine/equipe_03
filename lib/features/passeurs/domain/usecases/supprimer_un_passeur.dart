// Cas d'usage protégé : seul le greffier retire une fiche du registre.
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../repositories/passeurs_repository.dart';

class SupprimerUnPasseur {
  SupprimerUnPasseur(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Retire le passeur [id] du registre. Lève [AccesRefuse] si le rôle n'est pas greffier.
  Future<void> call(int id) async {
    garde.verifier(_utilisateur);
    await _repository.supprimer(id);
  }
}
