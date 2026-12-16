// Cas d'usage protégé : seul le greffier juge une traversée, au total et au passage.
import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../../../passeurs/domain/entities/passeur.dart';
import '../entities/jugement.dart';
import '../entities/route_de_traversee.dart';
import '../regles/eclat_de_lune.dart';
import '../regles/juger_la_traversee.dart';

class JugerUneTraversee {
  JugerUneTraversee(this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final UtilisateurCourant _utilisateur;

  /// Juge la traversée de [passeur] sur [route] avec l'éclat de lune [eclat].
  /// Lève [AccesRefuse] si le rôle n'est pas greffier, [EclatHorsBornes] si l'éclat n'est pas de 1 à 20.
  Jugement call({
    required Passeur passeur,
    required RouteDeTraversee route,
    required int eclat,
  }) {
    garde.verifier(_utilisateur);
    verifierEclat(eclat);
    final total = totalDeLaTraversee(
      passeur: passeur,
      route: route,
      eclat: eclat,
    );
    return Jugement(
      total: total,
      passage: passageDeLaTraversee(
        total: total,
        peril: route.peril,
        eclat: eclat,
      ),
    );
  }
}
