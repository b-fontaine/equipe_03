// Tests de l'écran des routes : ouverture par le greffier, refus du passeur, accessibilité.
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/core/presentation/role_cubit.dart';
import 'package:projet_fil_rouge/features/routes/presentation/routes_cubit.dart';
import 'package:projet_fil_rouge/features/routes/presentation/routes_page.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  Future<void> ouvrirEcranRoutes(
    WidgetTester tester, {
    Role role = Role.greffier,
  }) async {
    await sl.reset();
    configurerDependances(
      base: BaseDeDonnees(NativeDatabase.memory()),
      hasard: FausseSourceDeHasard(10),
    );
    sl<UtilisateurCourantSimule>().role = role;
    addTearDown(sl.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<RoleCubit>()),
          BlocProvider(create: (_) => sl<RoutesCubit>()..charger()),
        ],
        child: const MaterialApp(
          locale: Locale('fr', 'FR'),
          home: RoutesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> verifierLesReglesDAccessibilite(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  testWidgets('le greffier peut ouvrir une route et la voir dans la liste', (
    tester,
  ) async {
    await ouvrirEcranRoutes(tester, role: Role.greffier);

    await tester.tap(find.text('Faction'));
    await tester.enterText(find.byKey(const Key('champ_peril')), '14');
    await tester.enterText(find.byKey(const Key('champ_usure')), '2');
    await tester.enterText(find.byKey(const Key('champ_renom_promis')), '4');
    await tester.tap(find.byKey(const Key('bouton_ouvrir_route')));
    await tester.pumpAndSettle();

    expect(find.text('Faction · Péril 14'), findsOneWidget);
    expect(find.text('Usure 2 · Renom promis 4'), findsOneWidget);
  });

  testWidgets(
    'le passeur voit le refus à chaque tentative d’ouvrir une route',
    (tester) async {
      const messageDeRefus = 'Accès refusé : action réservée au rôle Greffier.';
      await ouvrirEcranRoutes(tester, role: Role.passeur);

      await tester.enterText(find.byKey(const Key('champ_peril')), '12');
      await tester.enterText(find.byKey(const Key('champ_usure')), '1');
      await tester.enterText(find.byKey(const Key('champ_renom_promis')), '3');

      await tester.tap(find.byKey(const Key('bouton_ouvrir_route')));
      await tester.pumpAndSettle();
      expect(find.text(messageDeRefus), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text(messageDeRefus), findsNothing);

      await tester.tap(find.byKey(const Key('bouton_ouvrir_route')));
      await tester.pumpAndSettle();
      expect(find.text(messageDeRefus), findsOneWidget);
    },
  );

  testWidgets('l’écran des routes respecte les règles d’accessibilité', (
    tester,
  ) async {
    await ouvrirEcranRoutes(tester, role: Role.greffier);
    await verifierLesReglesDAccessibilite(tester);

    await tester.enterText(find.byKey(const Key('champ_peril')), '17');
    await tester.enterText(find.byKey(const Key('champ_usure')), '2');
    await tester.enterText(find.byKey(const Key('champ_renom_promis')), '5');
    await tester.tap(find.byKey(const Key('bouton_ouvrir_route')));
    await tester.pumpAndSettle();

    await verifierLesReglesDAccessibilite(tester);
  });
}
