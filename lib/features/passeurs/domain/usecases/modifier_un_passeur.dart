// Cas d'usage protégé : seul le greffier corrige une fiche. Le passeur lit le registre mais ne le modifie pas.
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../repositories/passeurs_repository.dart';

class ModifierUnPasseur {
  ModifierUnPasseur(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Remplace la fiche par les valeurs de [passeur].
  /// Lève [AccesRefuse] si le rôle n'est pas greffier, [PasseurIntrouvable] si la fiche n'existe pas.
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
    await _repository.modifier(passeur);
  }
}
