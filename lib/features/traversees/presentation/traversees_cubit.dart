import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/presentation/lexique.dart';
import '../../passeurs/domain/usecases/consulter_la_fiche.dart';
import '../../passeurs/domain/usecases/lister_les_passeurs_epuises.dart';
import '../../passeurs/domain/usecases/lister_les_passeurs_qui_changent_de_rang.dart';
import '../../passeurs/domain/usecases/renommer_un_passeur.dart';
import '../../passeurs/domain/regles/rangs.dart';
import '../../passeurs/domain/usecases/accorder_un_repos.dart';
import '../../passeurs/domain/usecases/lister_les_passeurs.dart';
import '../../routes/domain/entities/route_ouverte.dart';
import '../../routes/domain/usecases/lister_les_routes.dart';
import '../domain/usecases/juger_la_traversee_au_registre.dart';
import 'traversees_state.dart';

typedef _RetourAction = ({String message, String? progression});

class TraverseesCubit extends Cubit<TraverseesState> {
  TraverseesCubit({
    required this._listerLesPasseurs,
    required this._listerLesRoutes,
    required this.fiche,
    required this.epuises,
    required this.projections,
    required this._renommer,
    required this._juger,
    required this._accorderUnRepos,
  }) : super(const TraverseesChargement());

  final ConsulterLaFiche fiche;
  final ListerLesPasseursEpuises epuises;
  final ListerLesPasseursQuiChangentDeRang projections;
  final RenommerUnPasseur _renommer;
  bool peutRenommer(int id) {
    final actuel = state;
    return actuel is TraverseesPret &&
        actuel.passeurs.any((p) => p.id == id && _renommer.autorise(p));
  }

  Future<void> renommer(int id, String nom) => _executer(() async {
    await _renommer(id, nom);
    return (message: 'Nom mis à jour.', progression: null);
  });
  final ListerLesPasseurs _listerLesPasseurs;
  final ListerLesRoutes _listerLesRoutes;
  final JugerLaTraverseeAuRegistre _juger;
  final AccorderUnRepos _accorderUnRepos;

  Future<void> charger() async {
    emit(const TraverseesChargement());
    await _actualiser();
  }

  Future<void> juger({
    required int idPasseur,
    required RouteOuverte route,
    required int eclat,
  }) => _executer(() async {
    final resultat = await _juger(
      idPasseur: idPasseur,
      route: route,
      eclat: eclat,
    );
    final jugement = resultat.jugement;
    final promotion = resultat.rang > resultat.rangAvant
        ? ' · Rang ${resultat.rangAvant} → ${resultat.rang}'
              ' (seuil ${seuilsDeRenom[resultat.rang - 1]})'
        : '';
    return (
      message:
          '${libellePassage(jugement.passage)} · Total ${jugement.total} · '
          'Souffle restant ${resultat.souffle}',
      progression:
          'Renom +${resultat.renomGagne} · Cumul ${resultat.renom}$promotion',
    );
  });

  Future<void> accorderUnRepos(int idPasseur) => _executer(() async {
    final souffle = await _accorderUnRepos(idPasseur);
    return (
      message: 'Repos accordé · Souffle rétabli à $souffle',
      progression: null,
    );
  });

  Future<void> _executer(Future<_RetourAction> Function() action) async {
    final actuel = state;
    if (actuel is! TraverseesPret || actuel.enCours) return;
    emit(
      TraverseesPret(
        passeurs: actuel.passeurs,
        routes: actuel.routes,
        enCours: true,
      ),
    );

    _RetourAction retour;
    try {
      retour = await action();
    } on Exception catch (erreur) {
      retour = (message: erreur.toString(), progression: null);
    }
    if (!isClosed) {
      await _actualiser(
        message: retour.message,
        progression: retour.progression,
      );
    }
  }

  Future<void> _actualiser({String? message, String? progression}) async {
    try {
      final passeurs = await _listerLesPasseurs();
      final routes = await _listerLesRoutes();
      if (!isClosed) {
        emit(
          TraverseesPret(
            passeurs: passeurs,
            routes: routes,
            message: message,
            progression: progression,
          ),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(
          TraverseesErreur(
            message == null
                ? 'Impossible de lire le registre.'
                : '$message\nImpossible de relire le registre.',
          ),
        );
      }
    }
  }
}
