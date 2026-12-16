import 'package:projet_fil_rouge/core/domain/roles/role.dart';
// Étape « je suis connecté en tant que {'rôle'} » : choisit le rôle simulé et affiche l'écran d'inscription.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/core/presentation/role_cubit.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/inscription_cubit.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/inscription_page.dart';

/// Usage: je suis connecté en tant que {'greffier'}
Future<void> jeSuisConnecteEnTantQue(WidgetTester tester, String param1) async {
  sl<UtilisateurCourantSimule>().role = Role.values.byName(param1);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<RoleCubit>()),
        BlocProvider(create: (_) => sl<InscriptionCubit>()),
      ],
      child: const MaterialApp(home: InscriptionPage()),
    ),
  );
  await tester.pumpAndSettle();
}
