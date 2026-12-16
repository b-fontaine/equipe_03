import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../repositories/passeurs_repository.dart';

/// Ne reçoit aucun champ de progression et ne modifie jamais le propriétaire.
class RenommerUnPasseur {
  RenommerUnPasseur(this._repo, this._utilisateur);
  final PasseursRepository _repo;
  final UtilisateurCourant _utilisateur;
  static const garde = RequireRole({Role.greffier, Role.passeur});
  bool autorise(Passeur fiche) =>
      _utilisateur.role == Role.greffier ||
      (_utilisateur.role == Role.passeur &&
          fiche.proprietaire == _utilisateur.identifiant);
  Future<void> call(int id, String nom) async {
    garde.verifier(_utilisateur);
    final fiche = await _repo.lireParId(id);
    if (fiche == null) throw const PasseurIntrouvable();
    if (!autorise(fiche)) throw AccesRefuse(_utilisateur.role, {Role.greffier});
    if (nom.trim().isEmpty) {
      throw const FormatException('Le nom est obligatoire.');
    }
    await _repo.renommer(id, nom.trim());
  }
}
