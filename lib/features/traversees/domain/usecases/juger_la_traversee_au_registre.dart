import 'dart:math';

import '../../../passeurs/domain/regles/rangs.dart';
import '../../../passeurs/domain/regles/voies.dart';
import '../../../passeurs/domain/repositories/passeurs_repository.dart';
import '../../../routes/domain/entities/route_ouverte.dart';
import '../entities/jugement.dart';
import '../entities/route_de_traversee.dart';
import '../entities/traversee_jugee.dart';
import '../regles/renom_de_traversee.dart';
import '../repositories/traversees_repository.dart';
import 'juger_une_traversee.dart';

typedef ResultatTraversee = ({
  Jugement jugement,
  int souffle,
  int renom,
  int renomGagne,
  int rangAvant,
  int rang,
});

class JugerLaTraverseeAuRegistre {
  JugerLaTraverseeAuRegistre(this._passeurs, this._juger, this._traversees);

  final PasseursRepository _passeurs;
  final JugerUneTraversee _juger;
  final TraverseesRepository _traversees;

  /// Juge la traversée, applique la progression du passeur (souffle, renom, rang), puis
  /// ajoute la traversée à son historique. Un jugement refusé ne touche ni au passeur ni à l'historique.
  Future<ResultatTraversee> call({
    required int idPasseur,
    required RouteOuverte route,
    required int eclat,
  }) async {
    final resultat = await _passeurs.modifierProgression<ResultatTraversee>(
      idPasseur,
      (passeur) {
        final jugement = _juger(
          passeur: passeur,
          route: RouteDeTraversee(nature: route.nature, peril: route.peril),
          eclat: eclat,
        );
        final souffleApresUsure = max(0, passeur.souffle - route.usure);
        final renomGagne = renomDeTraversee(
          jugement.passage,
          route.renomPromis,
        );
        final renom = passeur.renom + renomGagne;
        final rang = max(passeur.rang, rangPourRenom(renom));
        final voie = trouverVoie(passeur.voie) ?? voieDeBrume;
        final souffle = souffleApresUsure == 0
            ? 0
            : souffleApresUsure +
                  (rang - passeur.rang) * voie.gainSouffleParRang;
        return (
          souffle: souffle,
          renom: renom,
          rang: rang,
          resultat: (
            jugement: jugement,
            souffle: souffle,
            renom: renom,
            renomGagne: renomGagne,
            rangAvant: passeur.rang,
            rang: rang,
          ),
        );
      },
    );
    await _traversees.enregistrer(
      TraverseeJugee(
        passeurId: idPasseur,
        route: RouteDeTraversee(nature: route.nature, peril: route.peril),
        eclat: eclat,
        jugement: resultat.jugement,
        souffleApres: resultat.souffle,
        renomGagne: resultat.renomGagne,
        rangAvant: resultat.rangAvant,
        rangApres: resultat.rang,
      ),
    );
    return resultat;
  }
}
