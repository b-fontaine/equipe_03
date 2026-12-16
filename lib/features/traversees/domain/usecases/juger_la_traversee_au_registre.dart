import '../../../passeurs/domain/repositories/passeurs_repository.dart';
import '../../../routes/domain/entities/route_ouverte.dart';
import '../entities/route_de_traversee.dart';
import '../entities/traversee_jugee.dart';
import '../regles/progression.dart';
import '../repositories/traversees_repository.dart';
import 'juger_une_traversee.dart';

export '../regles/progression.dart' show ResultatTraversee;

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
        final bilan = calculerProgression(passeur, route, jugement);
        return (
          souffle: bilan.souffle,
          renom: bilan.renom,
          rang: bilan.rang,
          resultat: bilan,
        );
      },
      enregistrer: (resultat) => _traversees.enregistrer(
        TraverseeJugee(
          passeurId: idPasseur,
          routeId: route.id,
          soufflePerdu: resultat.soufflePerdu,
          route: RouteDeTraversee(nature: route.nature, peril: route.peril),
          eclat: eclat,
          jugement: resultat.jugement,
          souffleApres: resultat.souffle,
          renomGagne: resultat.renomGagne,
          rangAvant: resultat.rangAvant,
          rangApres: resultat.rang,
        ),
      ),
    );
    return resultat;
  }
}
