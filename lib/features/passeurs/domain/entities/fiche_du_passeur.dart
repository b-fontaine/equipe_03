// Entité métier : la fiche d'un passeur et l'historique de ses traversées.
import 'package:equatable/equatable.dart';

import '../../../traversees/domain/entities/traversee_jugee.dart';
import 'passeur.dart';

class FicheDuPasseur extends Equatable {
  const FicheDuPasseur({required this.passeur, required this.historique});

  /// Le passeur, tel qu'il est au registre.
  final Passeur passeur;

  /// Ses traversées, de la plus ancienne à la plus récente.
  final List<TraverseeJugee> historique;

  @override
  List<Object?> get props => [passeur, historique];
}
