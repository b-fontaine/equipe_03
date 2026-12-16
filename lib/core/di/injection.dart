// Annuaire get_it : seul endroit où l'on enregistre les pièces de l'application.
import 'package:get_it/get_it.dart';

import '../../features/passeurs/domain/usecases/renommer_un_passeur.dart';

import '../../features/jets/data/jets_repository_drift.dart';
import '../../features/jets/data/source_de_hasard_aleatoire.dart';
import '../../features/jets/domain/repositories/jets_repository.dart';
import '../../features/jets/domain/services/source_de_hasard.dart';
import '../../features/jets/domain/usecases/lancer_un_de.dart';
import '../../features/jets/domain/usecases/lire_historique.dart';
import '../../features/jets/domain/usecases/vider_historique.dart';
import '../../features/jets/presentation/jets_cubit.dart';
import '../../features/passeurs/data/passeurs_repository_drift.dart';
import '../../features/passeurs/domain/repositories/passeurs_repository.dart';
import '../../features/passeurs/domain/usecases/accorder_un_repos.dart';
import '../../features/passeurs/domain/usecases/consulter_la_fiche.dart';
import '../../features/passeurs/domain/usecases/inscrire_un_passeur.dart';
import '../../features/passeurs/domain/usecases/lister_les_passeurs.dart';
import '../../features/passeurs/domain/usecases/lister_les_passeurs_epuises.dart';
import '../../features/passeurs/domain/usecases/lister_les_passeurs_qui_changent_de_rang.dart';
import '../../features/passeurs/domain/usecases/modifier_un_passeur.dart';
import '../../features/passeurs/domain/usecases/supprimer_un_passeur.dart';
import '../../features/passeurs/presentation/inscription_cubit.dart';
import '../../features/routes/data/routes_repository_drift.dart';
import '../../features/routes/domain/repositories/routes_repository.dart';
import '../../features/routes/domain/usecases/lister_les_routes.dart';
import '../../features/routes/domain/usecases/ouvrir_une_route.dart';
import '../../features/routes/presentation/routes_cubit.dart';
import '../../features/traversees/data/traversees_repository_drift.dart';
import '../../features/traversees/domain/repositories/traversees_repository.dart';
import '../../features/traversees/domain/usecases/juger_la_traversee_au_registre.dart';
import '../../features/traversees/domain/usecases/juger_une_traversee.dart';
import '../../features/traversees/presentation/traversees_cubit.dart';
import '../data/base_de_donnees.dart';
import '../data/horloge_systeme.dart';
import '../domain/roles/utilisateur_courant.dart';
import '../domain/services/horloge.dart';
import '../presentation/role_cubit.dart';

final sl = GetIt.instance;

/// Enregistre toutes les pièces. Les tests peuvent fournir leur base et leur hasard.
void configurerDependances({BaseDeDonnees? base, SourceDeHasard? hasard}) {
  // Commun : base de données, horloge et utilisateur courant simulé.
  sl.registerLazySingleton<BaseDeDonnees>(
    () => base ?? BaseDeDonnees(),
    dispose: (b) => b.close(),
  );
  sl.registerLazySingleton<Horloge>(HorlogeSysteme.new);
  sl.registerLazySingleton<UtilisateurCourantSimule>(
    UtilisateurCourantSimule.new,
  );
  // Le même objet, vu sous son contrat : le domaine ne connaît que UtilisateurCourant.
  sl.registerLazySingleton<UtilisateurCourant>(
    sl.get<UtilisateurCourantSimule>,
  );
  sl.registerFactory<RoleCubit>(() => RoleCubit(sl()));

  // Feature jets : data, puis domain, puis presentation.
  sl.registerLazySingleton<SourceDeHasard>(
    () => hasard ?? SourceDeHasardAleatoire(),
  );
  sl.registerLazySingleton<JetsRepository>(() => JetsRepositoryDrift(sl()));
  sl.registerFactory<LancerUnDe>(() => LancerUnDe(sl(), sl(), sl()));
  sl.registerFactory<LireHistorique>(() => LireHistorique(sl()));
  sl.registerFactory<ViderHistorique>(() => ViderHistorique(sl(), sl()));
  sl.registerFactory<JetsCubit>(
    () => JetsCubit(
      lancerUnDe: sl(),
      lireHistorique: sl(),
      viderHistorique: sl(),
    ),
  );

  // Feature passeurs : data, puis domain, puis presentation.
  sl.registerLazySingleton<PasseursRepository>(
    () => PasseursRepositoryDrift(sl()),
  );
  sl.registerFactory<InscrireUnPasseur>(() => InscrireUnPasseur(sl(), sl()));
  sl.registerFactory<ListerLesPasseurs>(() => ListerLesPasseurs(sl()));
  sl.registerFactory<ListerLesPasseursEpuises>(
    () => ListerLesPasseursEpuises(sl(), sl()),
  );
  sl.registerFactory<ListerLesPasseursQuiChangentDeRang>(
    () => ListerLesPasseursQuiChangentDeRang(sl(), sl()),
  );
  sl.registerFactory<ConsulterLaFiche>(() => ConsulterLaFiche(sl(), sl()));
  sl.registerFactory<AccorderUnRepos>(() => AccorderUnRepos(sl(), sl()));
  sl.registerFactory<RenommerUnPasseur>(() => RenommerUnPasseur(sl(), sl()));
  sl.registerFactory<ModifierUnPasseur>(() => ModifierUnPasseur(sl(), sl()));
  sl.registerFactory<SupprimerUnPasseur>(() => SupprimerUnPasseur(sl(), sl()));
  sl.registerFactory<InscriptionCubit>(
    () => InscriptionCubit(inscrireUnPasseur: sl()),
  );

  // Feature routes : data, puis domain, puis presentation.
  sl.registerLazySingleton<RoutesRepository>(() => RoutesRepositoryDrift(sl()));
  sl.registerFactory<OuvrirUneRoute>(() => OuvrirUneRoute(sl(), sl()));
  sl.registerFactory<ListerLesRoutes>(() => ListerLesRoutes(sl()));
  sl.registerFactory<RoutesCubit>(
    () => RoutesCubit(ouvrirUneRoute: sl(), listerLesRoutes: sl()),
  );

  // Feature traversees : historique, jugement et progression du passeur au registre.
  sl.registerLazySingleton<TraverseesRepository>(
    () => TraverseesRepositoryDrift(sl()),
  );
  sl.registerFactory<JugerUneTraversee>(() => JugerUneTraversee(sl()));
  sl.registerFactory<JugerLaTraverseeAuRegistre>(
    () => JugerLaTraverseeAuRegistre(sl(), sl(), sl()),
  );
  sl.registerFactory<TraverseesCubit>(
    () => TraverseesCubit(
      listerLesPasseurs: sl(),
      fiche: sl(),
      epuises: sl(),
      projections: sl(),
      renommer: sl(),
      listerLesRoutes: sl(),
      juger: sl(),
      accorderUnRepos: sl(),
    ),
  );
}
