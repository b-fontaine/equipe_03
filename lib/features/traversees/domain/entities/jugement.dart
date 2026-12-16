// Entité métier : le résultat du jugement d'une traversée, total de la lune et issue qu'il donne.
import 'package:equatable/equatable.dart';

import 'passage.dart';

class Jugement extends Equatable {
  const Jugement({required this.total, required this.passage});

  /// Total de la traversée, calculé par la règle de jugement.
  final int total;

  /// Issue de la traversée : tenue ou rompue.
  final Passage passage;

  @override
  List<Object?> get props => [total, passage];
}
