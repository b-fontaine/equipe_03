// Cubit de l'écran des routes : reçoit les actions et produit les états sans logique métier.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/roles/require_role.dart';
import '../domain/entities/nature_du_peril.dart';
import '../domain/usecases/lister_les_routes.dart';
import '../domain/usecases/ouvrir_une_route.dart';
import 'routes_state.dart';

class RoutesCubit extends Cubit<RoutesState> {
  RoutesCubit({required this._ouvrirUneRoute, required this._listerLesRoutes})
    : super(const RoutesChargement());

  final OuvrirUneRoute _ouvrirUneRoute;
  final ListerLesRoutes _listerLesRoutes;

  Future<void> charger() async {
    emit(const RoutesChargement());
    try {
      emit(RoutesPret(routes: await _listerLesRoutes()));
    } on Exception catch (e) {
      emit(RoutesErreur('Lecture des routes impossible : $e'));
    }
  }

  Future<void> ouvrir({
    required NatureDuPeril nature,
    required int peril,
    required int usure,
    required int renomPromis,
  }) async {
    try {
      final route = await _ouvrirUneRoute(
        nature: nature,
        peril: peril,
        usure: usure,
        renomPromis: renomPromis,
      );
      emit(RoutesPret(routes: await _listerLesRoutes(), derniereRoute: route));
    } on AccesRefuse catch (refus) {
      _emettreAlerte(refus.toString());
    } on RouteInvalide catch (invalide) {
      _emettreAlerte(invalide.toString());
    } on Exception catch (e) {
      emit(RoutesErreur('Ouverture de la route impossible : $e'));
    }
  }

  void signalerSaisieInvalide(String message) {
    _emettreAlerte(message);
  }

  void _emettreAlerte(String message) {
    final actuel = state;
    final sansAlerte = RoutesPret(
      routes: actuel is RoutesPret ? actuel.routes : const [],
      derniereRoute: actuel is RoutesPret ? actuel.derniereRoute : null,
    );
    // Un état égal au précédent est ignoré : on efface d'abord l'alerte
    // pour qu'une seconde erreur identique s'affiche de nouveau.
    emit(sansAlerte);
    emit(
      RoutesPret(
        routes: sansAlerte.routes,
        derniereRoute: sansAlerte.derniereRoute,
        alerte: message,
      ),
    );
  }
}
