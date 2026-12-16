/// Seuils inclusifs des rangs 1 à 5 dans l'énoncé de Cendrelune.
const seuilsDeRenom = [0, 100, 300, 600, 1000];

int rangPourRenom(int renom) =>
    seuilsDeRenom.lastIndexWhere((seuil) => renom >= seuil) + 1;

int rangApresGain(int actuel, int renom) {
  final cible = rangPourRenom(renom);
  return cible > actuel ? cible : actuel;
}
