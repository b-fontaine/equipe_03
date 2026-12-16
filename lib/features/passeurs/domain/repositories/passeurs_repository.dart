// Contrat d'accès au registre des passeurs : l'implémentation est dans la couche data.
import '../entities/passeur.dart';

class PasseurIntrouvable implements Exception {
  const PasseurIntrouvable();

  @override
  String toString() => 'Ce passeur ne figure plus au registre.';
}

abstract interface class PasseursRepository {
  /// Enregistre un passeur au registre et renvoie la version enregistrée (avec son identifiant).
  Future<Passeur> inscrire(Passeur passeur);

  Future<List<Passeur>> lister();

  /// Lit et modifie le souffle dans la même transaction. Une erreur de
  /// [calculer] laisse le passeur tel quel.
  Future<T> modifierSouffle<T>(
    int id,
    ({int souffle, T resultat}) Function(Passeur) calculer,
  );
}
