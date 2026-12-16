// Rôles. Meneur et joueur servent à la fonctionnalité jets ;
// greffier et passeur sont ceux du thème du comptoir.

enum Role {
  meneur('Meneur'),
  joueur('Joueur'),
  greffier('Greffier'),
  passeur('Passeur');

  const Role(this.libelle);

  /// Nom affiché à l'écran.
  final String libelle;
}
