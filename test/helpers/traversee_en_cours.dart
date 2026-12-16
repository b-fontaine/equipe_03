// État partagé par les étapes d'un scénario de jugement : rempli pas à pas, relu par les étapes « Alors ».
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/jugement.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_de_traversee.dart';

/// Ce que le scénario en cours a préparé (passeur, route) et obtenu (jugement ou refus).
class TraverseeEnCours {
  Passeur? passeur;
  RouteDeTraversee? route;
  Jugement? jugement;
  Object? refus;

  /// Repart d'un scénario vierge.
  void reinitialiser() {
    passeur = null;
    route = null;
    jugement = null;
    refus = null;
  }
}

/// Une seule instance pour le scénario en cours, remise à zéro par l'étape « le comptoir est prêt ».
final traverseeEnCours = TraverseeEnCours();
