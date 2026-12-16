// Cas d'usage protégé : seul le greffier peut ouvrir une nouvelle route au comptoir.
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../entities/nature_du_peril.dart';
import '../entities/route_ouverte.dart';
import '../repositories/routes_repository.dart';

/// Erreur levée lorsque les caractéristiques d'une route ne respectent pas les règles du comptoir.
class RouteInvalide implements Exception {
  const RouteInvalide(this.message);

  final String message;

  @override
  String toString() => message;
}

class OuvrirUneRoute {
  OuvrirUneRoute(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final RoutesRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Ouvre et enregistre une route, ou lève [AccesRefuse] / [RouteInvalide].
  Future<RouteOuverte> call({
    required NatureDuPeril nature,
    required int peril,
    required int usure,
    required int renomPromis,
  }) async {
    garde.verifier(_utilisateur);
    if (peril < 1) {
      throw const RouteInvalide('Le péril doit être supérieur ou égal à 1.');
    }
    if (usure < 0) {
      throw const RouteInvalide('L’usure ne peut pas être négative.');
    }
    if (renomPromis < 0) {
      throw const RouteInvalide('Le renom promis ne peut pas être négatif.');
    }
    return _repository.ouvrir(
      RouteOuverte(
        nature: nature,
        peril: peril,
        usure: usure,
        renomPromis: renomPromis,
      ),
    );
  }
}
