// Règles pures du jugement d'une traversée : le total et le passage. Sans écran, sans base, sans hasard.
import '../../../passeurs/domain/entities/passeur.dart';
import '../../../passeurs/domain/regles/voies.dart';
import '../entities/passage.dart';
import '../entities/route_de_traversee.dart';
import 'eclat_de_lune.dart';

int totalDeLaTraversee({
  required Passeur passeur,
  required RouteDeTraversee route,
  required int eclat,
}) =>
    eclat + passeur.rang + voieEnregistree(passeur.voie).aptitude(route.nature);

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
