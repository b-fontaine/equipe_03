import 'package:equatable/equatable.dart';

import '../../../routes/domain/entities/nature_du_peril.dart';

class Voie extends Equatable {
  const Voie(
    this.nom,
    this.souffleRangUn,
    this.gainSouffleParRang, {
    required this.bete,
    required this.terrain,
    required this.mirage,
    required this.faction,
  });
  final String nom;
  final int souffleRangUn, gainSouffleParRang, bete, terrain, mirage, faction;
  int souffleMaximum(int rang) =>
      souffleRangUn + (rang - 1) * gainSouffleParRang;
  int aptitude(NatureDuPeril nature) => switch (nature) {
    NatureDuPeril.bete => bete,
    NatureDuPeril.terrain => terrain,
    NatureDuPeril.mirage => mirage,
    NatureDuPeril.faction => faction,
  };
  @override
  List<Object?> get props => [
    nom,
    souffleRangUn,
    gainSouffleParRang,
    bete,
    terrain,
    mirage,
    faction,
  ];
}

const voiesDuComptoir = [
  Voie('veneur', 30, 10, bete: 5, terrain: 1, mirage: 0, faction: 0),
  Voie('pisteur', 22, 8, bete: 1, terrain: 5, mirage: 0, faction: 0),
  Voie('lanternier', 16, 6, bete: 0, terrain: 1, mirage: 5, faction: 1),
  Voie('heraut', 24, 8, bete: 1, terrain: 0, mirage: 1, faction: 5),
];

Voie? trouverVoie(String nom) {
  final code = nom.trim().toLowerCase().replaceAll('é', 'e');
  return voiesDuComptoir.where((v) => v.nom == code).firstOrNull;
}

// Lecture des fiches de démonstration v5 uniquement. Aucun nouvel inscrit sur cette voie.
Voie voieEnregistree(String code) {
  if (code == 'Brume') {
    return const Voie(
      'Brume',
      12,
      6,
      bete: 5,
      terrain: 1,
      mirage: 0,
      faction: 0,
    );
  }
  final voie = trouverVoie(code);
  if (voie == null) throw VoieInconnue(code);
  return voie;
}

class VoieInconnue implements Exception {
  const VoieInconnue(this.nom);
  final String nom;
  @override
  String toString() => 'Voie inconnue : « $nom ».';
}
