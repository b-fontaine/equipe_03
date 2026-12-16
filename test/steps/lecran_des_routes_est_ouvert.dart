// Étape « l'écran des routes est ouvert » : affiche l'écran des routes et attend la fin du chargement.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/presentation/role_cubit.dart';
import 'package:projet_fil_rouge/features/routes/presentation/routes_cubit.dart';
import 'package:projet_fil_rouge/features/routes/presentation/routes_page.dart';

/// Usage: Et l'écran des routes est ouvert
Future<void> lecranDesRoutesEstOuvert(WidgetTester tester) async {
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
