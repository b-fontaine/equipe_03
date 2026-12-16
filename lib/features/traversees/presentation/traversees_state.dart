import 'package:equatable/equatable.dart';

import '../../passeurs/domain/entities/passeur.dart';
import '../../routes/domain/entities/route_ouverte.dart';

sealed class TraverseesState extends Equatable {
  const TraverseesState();
}

class TraverseesChargement extends TraverseesState {
  const TraverseesChargement();

  @override
  List<Object?> get props => [];
}

class TraverseesErreur extends TraverseesState {
  const TraverseesErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class TraverseesPret extends TraverseesState {
  TraverseesPret({
    required List<Passeur> passeurs,
    required List<RouteOuverte> routes,
    this.enCours = false,
    this.message,
    this.progression,
  }) : passeurs = List.unmodifiable(passeurs),
       routes = List.unmodifiable(routes);

  final List<Passeur> passeurs;
  final List<RouteOuverte> routes;
  final bool enCours;
  final String? message;
  final String? progression;

  @override
  List<Object?> get props => [passeurs, routes, enCours, message, progression];
}
