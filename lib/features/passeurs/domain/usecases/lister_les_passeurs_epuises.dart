// Cas d'usage protégé : seul le greffier voit les passeurs épuisés (souffle à 0).
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../repositories/passeurs_repository.dart';

class ListerLesPasseursEpuises {
  ListerLesPasseursEpuises(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Renvoie les passeurs dont le souffle est épuisé.
  /// Lève [AccesRefuse] si le rôle n'est pas greffier.
  Future<List<Passeur>> call() async {
    garde.verifier(_utilisateur);
    final passeurs = await _repository.lister();
    return passeurs.where((passeur) => passeur.estEpuise).toList();
  }
}
