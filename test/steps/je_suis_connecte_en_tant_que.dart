// Étape « je suis connecté en tant que {'…'} » : fixe le rôle courant et ouvre l'écran des routes.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/core/presentation/role_cubit.dart';
import 'package:projet_fil_rouge/features/routes/presentation/routes_cubit.dart';
import 'package:projet_fil_rouge/features/routes/presentation/routes_page.dart';

/// Usage: Étant donné que je suis connecté en tant que {'greffier'}
Future<void> jeSuisConnecteEnTantQue(
  WidgetTester tester,
  String nomRole,
) async {
  sl<UtilisateurCourantSimule>().role = Role.values.byName(nomRole);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<RoleCubit>()),
        BlocProvider(create: (_) => sl<RoutesCubit>()..charger()),
      ],
      child: const MaterialApp(locale: Locale('fr', 'FR'), home: RoutesPage()),
    ),
  );
  await tester.pumpAndSettle();
}
