// Contrat d'accès à l'historique des traversées : l'implémentation est dans la couche data.
import '../entities/traversee_jugee.dart';

abstract interface class TraverseesRepository {
  /// Ajoute une traversée jugée à l'historique de son passeur.
  Future<void> enregistrer(TraverseeJugee traversee);

  /// Renvoie l'historique du passeur [passeurId], de la plus ancienne à la plus récente.
  Future<List<TraverseeJugee>> historiquePour(int passeurId);
}
