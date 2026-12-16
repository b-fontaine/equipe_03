// Entité métier : une traversée jugée, telle qu'elle figure dans l'historique de son passeur.
import 'package:equatable/equatable.dart';

import 'jugement.dart';
import 'route_de_traversee.dart';

class TraverseeJugee extends Equatable {
  const TraverseeJugee({
    required this.passeurId,
    this.routeId,
    this.soufflePerdu,
    required this.route,
    required this.eclat,
    required this.jugement,
    required this.souffleApres,
    required this.renomGagne,
    required this.rangAvant,
    required this.rangApres,
  });

  /// Identifiant du passeur qui a traversé.
  final int passeurId;
  final int? routeId;
  final int? soufflePerdu;

  /// Route traversée : nature du péril et péril.
  final RouteDeTraversee route;

  /// Éclat de la lune utilisé pour le jugement (de 1 à 20).
  final int eclat;

  /// Total et passage obtenus.
  final Jugement jugement;

  /// Souffle qui reste au passeur après cette traversée.
  final int souffleApres;

  /// Renom gagné par cette traversée (selon le passage et le renom promis de la route).
  final int renomGagne;

  /// Rang du passeur avant la traversée.
  final int rangAvant;

  /// Rang du passeur après la traversée ; différent de [rangAvant] si le passeur a changé de rang.
  final int rangApres;

  /// Vrai si cette traversée a fait changer le passeur de rang.
  bool get changeDeRang => rangApres != rangAvant;

  @override
  List<Object?> get props => [
    passeurId,
    routeId,
    soufflePerdu,
    route,
    eclat,
    jugement,
    souffleApres,
    renomGagne,
    rangAvant,
    rangApres,
  ];
}
