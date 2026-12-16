// Règles pures du jugement d'une traversée : le total et le passage. Sans écran, sans base, sans hasard.
import '../../../passeurs/domain/entities/passeur.dart';
import '../entities/passage.dart';
import '../entities/route_de_traversee.dart';
import 'eclat_de_lune.dart';

/// Bonus fixe ajouté à chaque traversée. Valeur PROVISOIRE, déduite des exemples de PROJET.md : à confirmer dans docs/monde.md.
const bonusDeBase = 5;

/// Total d'une traversée : l'éclat de la lune, plus le rang du passeur, plus le bonus fixe.
/// La route ne pèse pas encore sur le total : sa nature n'entre dans le calcul qu'avec une règle ultérieure.
int totalDeLaTraversee({
  required Passeur passeur,
  required RouteDeTraversee route,
  required int eclat,
}) => eclat + passeur.rang + bonusDeBase;

/// Passage tenu si le total atteint le péril de la route, rompu sinon.
Passage passageDe({required int total, required int peril}) =>
    total >= peril ? Passage.tenue : Passage.rompue;

/// Passage d'une traversée : une pleine lune (éclat 20) fait toujours passer, une lune noire
/// (éclat 1) fait toujours rompre, quel que soit le total ; sinon le total et le péril décident.
Passage passageDeLaTraversee({
  required int total,
  required int peril,
  required int eclat,
}) {
  if (eclat == eclatPleineLune) return Passage.tenuePleineLune;
  if (eclat == eclatLuneNoire) return Passage.rompueLuneNoire;
  return passageDe(total: total, peril: peril);
}
