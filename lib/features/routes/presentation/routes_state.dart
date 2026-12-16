// États de l'écran des routes : ce que la page doit afficher à chaque instant.
import 'package:equatable/equatable.dart';

import '../domain/entities/route_ouverte.dart';

sealed class RoutesState extends Equatable {
  const RoutesState();

  @override
  List<Object?> get props => [];
}

/// La liste des routes est en cours de chargement.
final class RoutesChargement extends RoutesState {
  const RoutesChargement();
}

/// L'écran est prêt : routes ouvertes, dernière route créée et éventuelle alerte.
final class RoutesPret extends RoutesState {
  const RoutesPret({required this.routes, this.derniereRoute, this.alerte});

  final List<RouteOuverte> routes;
  final RouteOuverte? derniereRoute;
  final String? alerte;

  @override
  List<Object?> get props => [routes, derniereRoute, alerte];
}

/// Une erreur inattendue empêche d'afficher l'écran.
final class RoutesErreur extends RoutesState {
  const RoutesErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
