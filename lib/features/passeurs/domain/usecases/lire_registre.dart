// Cas d'usage : lire tout le registre, pour le greffier comme pour le passeur.
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/passeur.dart';
import '../repositories/passeurs_repository.dart';

class LireRegistre {
  LireRegistre(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier, Role.passeur});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Renvoie tout le registre. Lève [AccesRefuse] si le rôle n'y a pas accès.
  Future<List<Passeur>> call() async {
    garde.verifier(_utilisateur);
    return _repository.lireTous();
  }
}
