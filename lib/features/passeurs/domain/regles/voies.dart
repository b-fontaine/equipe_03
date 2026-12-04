// Les voies du comptoir et leur souffle de rang 1. Valeurs PROVISOIRES, à remplacer par celles de docs/monde.md.
import 'package:equatable/equatable.dart';

class Voie extends Equatable {
  const Voie({required this.nom, required this.souffleRangUn});

  /// Nom de la voie, tel qu'il est affiché et enregistré.
  final String nom;

  /// Souffle attribué à un passeur qui entre au rang 1 de cette voie.
  final int souffleRangUn;

  @override
  List<Object?> get props => [nom, souffleRangUn];
}

const voiesDuComptoir = [Voie(nom: 'Brume', souffleRangUn: 12)];

/// Renvoie la voie portant ce nom, ou nul si elle n'existe pas.
Voie? trouverVoie(String nom) {
  for (final voie in voiesDuComptoir) {
    if (voie.nom == nom) return voie;
  }
  return null;
}
