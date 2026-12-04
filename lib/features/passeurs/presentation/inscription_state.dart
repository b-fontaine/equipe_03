// États de l'écran d'inscription : ce que la page doit afficher à chaque instant.
import 'package:equatable/equatable.dart';

import '../domain/entities/passeur.dart';

sealed class InscriptionState extends Equatable {
  const InscriptionState();

  @override
  List<Object?> get props => [];
}

/// Le formulaire est prêt, aucune inscription n'a été demandée.
final class InscriptionAttendue extends InscriptionState {
  const InscriptionAttendue();
}

/// Le passeur est inscrit au registre.
final class InscriptionReussie extends InscriptionState {
  const InscriptionReussie(this.passeur);

  final Passeur passeur;

  @override
  List<Object?> get props => [passeur];
}

/// L'inscription est refusée par une règle (rôle ou voie) ; le message explique pourquoi.
final class InscriptionRefusee extends InscriptionState {
  const InscriptionRefusee(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Une erreur inattendue empêche l'inscription.
final class InscriptionErreur extends InscriptionState {
  const InscriptionErreur(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
