// Cas d'usage : la fiche d'un passeur avec son historique. Tout le monde lit tout (S2).
import '../../../traversees/domain/repositories/traversees_repository.dart';
import '../entities/fiche_du_passeur.dart';
import '../repositories/passeurs_repository.dart';

class ConsulterLaFiche {
  ConsulterLaFiche(this._passeurs, this._traversees);

  final PasseursRepository _passeurs;
  final TraverseesRepository _traversees;

  /// Renvoie la fiche du passeur [idPasseur] avec son historique.
  /// Lève [PasseurIntrouvable] si le passeur n'existe pas au registre.
  Future<FicheDuPasseur> call(int idPasseur) async {
    final passeur = await _passeurs.lireParId(idPasseur);
    if (passeur == null) throw const PasseurIntrouvable();
    final historique = await _traversees.historiquePour(idPasseur);
    return FicheDuPasseur(passeur: passeur, historique: historique);
  }
}
