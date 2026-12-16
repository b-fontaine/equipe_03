// Cas d'usage protégé : le greffier modifie toute fiche, le passeur seulement la sienne, sans en changer le nom.
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../regles/droit_de_modifier.dart';
import '../repositories/passeurs_repository.dart';

class ModifierUnPasseur {
  ModifierUnPasseur(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier, Role.passeur});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Remplace la fiche par les valeurs de [passeur].
  /// Lève [AccesRefuse] si le rôle ne peut pas modifier cette fiche, [PasseurIntrouvable] si elle n'existe pas.
  Future<void> call(Passeur passeur) async {
    garde.verifier(_utilisateur);
    final id = passeur.id;
    if (id == null) {
      throw ArgumentError(
        'Une fiche sans identifiant ne peut pas être modifiée.',
      );
    }
    final fiche = await _repository.lireParId(id);
    if (fiche == null) {
      throw const PasseurIntrouvable();
    }
    // La propriété se vérifie sur la fiche enregistrée et sur la version demandée :
    // un passeur ne peut donc pas changer le nom de sa fiche.
    final autorise =
        peutModifierLaFiche(utilisateur: _utilisateur, passeur: fiche) &&
        peutModifierLaFiche(utilisateur: _utilisateur, passeur: passeur);
    if (!autorise) {
      throw AccesRefuse(_utilisateur.role, {Role.greffier});
    }
    await _repository.modifier(passeur);
  }
}
