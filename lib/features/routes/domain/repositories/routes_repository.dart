// Contrat de persistance des routes : le domaine dépend de cette interface, pas de drift.
import '../entities/route_ouverte.dart';

abstract interface class RoutesRepository {
  /// Enregistre une nouvelle route ouverte et la renvoie avec son identifiant.
  Future<RouteOuverte> ouvrir(RouteOuverte route);

  /// Renvoie les routes ouvertes, de la plus récente à la plus ancienne.
  Future<List<RouteOuverte>> lister();
}
