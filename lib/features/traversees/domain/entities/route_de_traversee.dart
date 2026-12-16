// Entité métier : une route que les passeurs franchissent, avec son péril. Indépendante de l'écran et de la base.
import 'package:equatable/equatable.dart';

import 'nature_du_peril.dart';

class RouteDeTraversee extends Equatable {
  const RouteDeTraversee({required this.nature, required this.peril});

  /// Nature du péril de la route : une bête ou une faction.
  final NatureDuPeril nature;

  /// Péril de la route : le total à atteindre pour que la traversée passe.
  final int peril;

  @override
  List<Object?> get props => [nature, peril];
}
