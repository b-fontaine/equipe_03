// Entité métier : un passeur dont le rang changerait si la route ouverte était traversée en tenue ordinaire.
import 'package:equatable/equatable.dart';

import 'passeur.dart';

class ProjectionDeRang extends Equatable {
  const ProjectionDeRang({required this.passeur, required this.rangProjete});

  /// Le passeur, tel qu'il est au registre aujourd'hui.
  final Passeur passeur;

  /// Rang que le passeur aurait après cette traversée supposée réussie ; plus haut que son rang actuel.
  final int rangProjete;

  /// Rang actuel du passeur, avant la traversée.
  int get rangActuel => passeur.rang;

  @override
  List<Object?> get props => [passeur, rangProjete];
}
