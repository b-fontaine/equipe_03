// Issue d'une traversée. Le domaine n'enregistre que le code ; le libellé affiché est dans lexique.dart.
enum Passage {
  tenue('tenue'),
  rompue('rompue'),
  // Lunes franches (règle 2) : décidées par l'éclat, quel que soit le total.
  tenuePleineLune('tenue_pleine_lune'),
  rompueLuneNoire('rompue_lune_noire');

  const Passage(this.code);

  /// Code du passage, tel qu'il est enregistré et comparé (ex. : 'tenue').
  final String code;
}
