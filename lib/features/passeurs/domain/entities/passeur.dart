// Entité métier : un passeur inscrit au registre, indépendant de l'écran et de la base.
import 'package:equatable/equatable.dart';

class Passeur extends Equatable {
  const Passeur({
    this.id,
    this.proprietaire,
    required this.nom,
    required this.voie,
    required this.souffle,
    this.rang = 1,
    this.renom = 0,
  });

  /// Identifiant attribué par la base ; nul tant que le passeur n'est pas enregistré.
  final int? id;
  final String? proprietaire;

  /// Pseudonyme fictif du passeur.
  final String nom;

  /// Nom de la voie du passeur.
  final String voie;

  /// Souffle restant du passeur.
  final int souffle;

  bool get estEpuise => souffle == 0;

  /// Rang du passeur sur sa voie.
  final int rang;

  /// Renom cumulé au registre, y compris au rang maximum.
  final int renom;

  @override
  List<Object?> get props => [
    id,
    proprietaire,
    nom,
    voie,
    souffle,
    rang,
    renom,
  ];
}
