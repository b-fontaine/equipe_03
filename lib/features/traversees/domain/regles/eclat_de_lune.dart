// Règle de l'éclat de lune : un entier de 1 à 20, refusé hors de ces bornes.

/// Éclat de la pleine lune (cendrelune) : fait toujours passer la traversée.
const eclatPleineLune = 20;

/// Éclat de la lune noire : fait toujours rompre la traversée.
const eclatLuneNoire = 1;

/// Erreur levée quand l'éclat n'est pas un entier de 1 à 20.
class EclatHorsBornes implements Exception {
  const EclatHorsBornes(this.eclat);

  final int eclat;
  String get code => 'eclat_invalide';

  @override
  String toString() => 'Éclat de lune hors de 1 à 20 : $eclat.';
}

/// Lève [EclatHorsBornes] si [eclat] n'est pas compris entre 1 et 20, bornes comprises.
void verifierEclat(int eclat) {
  if (eclat < eclatLuneNoire || eclat > eclatPleineLune) {
    throw EclatHorsBornes(eclat);
  }
}
