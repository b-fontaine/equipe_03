import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/presentation/lexique.dart';
import '../../passeurs/domain/usecases/accorder_un_repos.dart';
import '../../passeurs/domain/usecases/lister_les_passeurs.dart';
import '../../routes/domain/entities/route_ouverte.dart';
import '../../routes/domain/usecases/lister_les_routes.dart';
import '../domain/usecases/juger_la_traversee_au_registre.dart';
import 'traversees_state.dart';

class TraverseesCubit extends Cubit<TraverseesState> {
  TraverseesCubit({
    required this._listerLesPasseurs,
    required this._listerLesRoutes,
    required this._juger,
    required this._accorderUnRepos,
  }) : super(const TraverseesChargement());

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
    return '${libellePassage(jugement.passage)} · Total ${jugement.total} · '
        'Souffle restant ${resultat.souffle}';
  });

  Future<void> accorderUnRepos(int idPasseur) => _executer(() async {
    final souffle = await _accorderUnRepos(idPasseur);
    return 'Repos accordé · Souffle rétabli à $souffle';
  });

  Future<void> _executer(Future<String> Function() action) async {
    final actuel = state;
    if (actuel is! TraverseesPret || actuel.enCours) return;
    emit(
      TraverseesPret(
        passeurs: actuel.passeurs,
        routes: actuel.routes,
        enCours: true,
      ),
    );

    String message;
    try {
      message = await action();
    } on Exception catch (erreur) {
      message = erreur.toString();
    }
    if (!isClosed) await _actualiser(message: message);
  }

  Future<void> _actualiser({String? message}) async {
    try {
      final passeurs = await _listerLesPasseurs();
      final routes = await _listerLesRoutes();
      if (!isClosed) {
        emit(
          TraverseesPret(passeurs: passeurs, routes: routes, message: message),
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
