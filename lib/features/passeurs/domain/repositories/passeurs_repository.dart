// Contrat d'accès au registre des passeurs : l'implémentation est dans la couche data.
import '../entities/passeur.dart';

abstract interface class PasseursRepository {
  /// Enregistre un passeur au registre et renvoie la version enregistrée (avec son identifiant).
  Future<Passeur> inscrire(Passeur passeur);

  /// Renvoie tout le registre, dans l'ordre d'inscription.
  Future<List<Passeur>> lireTous();

  /// Renvoie la fiche du passeur [id], ou nul si elle n'existe pas.
  Future<Passeur?> lireParId(int id);

  /// Remplace les valeurs de la fiche du passeur, désigné par son identifiant.
  Future<void> modifier(Passeur passeur);

  /// Retire le passeur [id] du registre.
  Future<void> supprimer(int id);
}
