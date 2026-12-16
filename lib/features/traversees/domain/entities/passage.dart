// Issue d'une traversée. Le domaine n'enregistre que le code ; le libellé affiché est dans lexique.dart.
enum Passage {
  tenue('tenue'),
  rompue('rompue');

  const Passage(this.code);

  /// Code du passage, tel qu'il est enregistré et comparé (ex. : 'tenue').
  final String code;
}
