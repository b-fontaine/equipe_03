// Contrat d'accès au registre des passeurs : l'implémentation est dans la couche data.
import '../entities/passeur.dart';

abstract interface class PasseursRepository {
  /// Enregistre un passeur au registre et renvoie la version enregistrée (avec son identifiant).
  Future<Passeur> inscrire(Passeur passeur);
}
