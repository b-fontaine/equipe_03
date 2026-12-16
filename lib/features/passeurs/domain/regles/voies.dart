// Les voies du comptoir et leur souffle de rang 1. Valeurs PROVISOIRES, à remplacer par celles de docs/monde.md.
import 'package:equatable/equatable.dart';

class Voie extends Equatable {
  const Voie({
    required this.nom,
    required this.souffleRangUn,
    required this.gainSouffleParRang,
  });

  /// Nom de la voie, tel qu'il est affiché et enregistré.
  final String nom;

  /// Souffle attribué à un passeur qui entre au rang 1 de cette voie.
  final int souffleRangUn;

  final int gainSouffleParRang;

  int souffleMaximum(int rang) =>
      souffleRangUn + (rang - 1) * gainSouffleParRang;

  @override
  List<Object?> get props => [nom, souffleRangUn, gainSouffleParRang];
}

const voieDeBrume = Voie(
  nom: 'Brume',
  souffleRangUn: 12,
  gainSouffleParRang: 6,
);
const voiesDuComptoir = [voieDeBrume];

/// Renvoie la voie portant ce nom, ou nul si elle n'existe pas.
Voie? trouverVoie(String nom) {
  for (final voie in voiesDuComptoir) {
    if (voie.nom == nom) return voie;
  }
  return null;
}
