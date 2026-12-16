import 'dart:math';

import '../../../passeurs/domain/repositories/passeurs_repository.dart';
import '../../../routes/domain/entities/route_ouverte.dart';
import '../entities/jugement.dart';
import '../entities/route_de_traversee.dart';
import 'juger_une_traversee.dart';

typedef ResultatTraversee = ({Jugement jugement, int souffle});

class JugerLaTraverseeAuRegistre {
  JugerLaTraverseeAuRegistre(this._passeurs, this._juger);

  final PasseursRepository _passeurs;
  final JugerUneTraversee _juger;

  Future<ResultatTraversee> call({
    required int idPasseur,
    required RouteOuverte route,
    required int eclat,
  }) => _passeurs.modifierSouffle<ResultatTraversee>(idPasseur, (passeur) {
    final jugement = _juger(
      passeur: passeur,
      route: RouteDeTraversee(nature: route.nature, peril: route.peril),
      eclat: eclat,
    );
    final souffle = max(0, passeur.souffle - route.usure);
    return (souffle: souffle, resultat: (jugement: jugement, souffle: souffle));
  });
}
