// Règle de propriété d'une fiche passeur : le greffier modifie toute fiche, le passeur seulement la sienne.
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';

/// Vrai si [utilisateur] peut modifier la fiche [passeur].
/// La fiche appartient au passeur dont le nom est l'identifiant de l'utilisateur courant.
bool peutModifierLaFiche({
  required UtilisateurCourant utilisateur,
  required Passeur passeur,
}) {
  if (utilisateur.role == Role.greffier) return true;
  return utilisateur.role == Role.passeur &&
      passeur.nom == utilisateur.identifiant;
}
