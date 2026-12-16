// Entité métier : une route ouverte au comptoir, indépendante de l'écran et de la base.
import 'package:equatable/equatable.dart';

import 'nature_du_peril.dart';

class RouteOuverte extends Equatable {
  const RouteOuverte({
    this.id,
    required this.nature,
    required this.peril,
    required this.usure,
    required this.renomPromis,
  });

  /// Identifiant attribué par la base ; nul tant que la route n'est pas enregistrée.
  final int? id;

  /// Nature du péril sur la route (`bete` ou `faction`).
  final NatureDuPeril nature;

  /// Péril à atteindre lors du jugement d'une traversée (au moins 1).
  final int peril;

  /// Usure de souffle infligée par la traversée (au moins 0).
  final int usure;

  /// Renom promis en cas de passage tenu (au moins 0).
  final int renomPromis;

  @override
  List<Object?> get props => [id, nature, peril, usure, renomPromis];
}
