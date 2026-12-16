import '../../../passeurs/domain/entities/passeur.dart';
import '../../../passeurs/domain/regles/rangs.dart';
import '../../../passeurs/domain/regles/voies.dart';
import '../../../routes/domain/entities/route_ouverte.dart';
import '../entities/jugement.dart';
import '../entities/passage.dart';
import 'renom_de_traversee.dart';

typedef ResultatTraversee = ({
  Jugement jugement,
  int souffle,
  int soufflePerdu,
  int renom,
  int renomGagne,
  int rangAvant,
  int rang,
});

/// Règles 4 à 6. La perte est calculée avant les éventuels gains de rang.
ResultatTraversee calculerProgression(
  Passeur passeur,
  RouteOuverte route,
  Jugement jugement,
) {
  final cout = switch (jugement.passage) {
    Passage.tenue || Passage.tenuePleineLune => 0,
    Passage.rompue => route.usure,
    Passage.rompueLuneNoire => 2 * route.usure,
  };
  final perte = cout.clamp(0, passeur.souffle);
  final souffleApresUsure = passeur.souffle - perte;
  final renomGagne = renomDeTraversee(jugement.passage, route.renomPromis);
  final renom = passeur.renom + renomGagne;
  final rang = rangApresGain(passeur.rang, renom);
  final voie = voieEnregistree(passeur.voie);
  final souffle = souffleApresUsure == 0
      ? 0
      : souffleApresUsure + (rang - passeur.rang) * voie.gainSouffleParRang;

  return (
    jugement: jugement,
    soufflePerdu: perte,
    souffle: souffle,
    renom: renom,
    renomGagne: renomGagne,
    rangAvant: passeur.rang,
    rang: rang,
  );
}
