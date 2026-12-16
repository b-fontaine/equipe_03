// Cas d'usage : consulter la liste des routes ouvertes au comptoir.
import '../entities/route_ouverte.dart';
import '../repositories/routes_repository.dart';

class ListerLesRoutes {
  ListerLesRoutes(this._repository);

  final RoutesRepository _repository;

  Future<List<RouteOuverte>> call() => _repository.lister();
}
