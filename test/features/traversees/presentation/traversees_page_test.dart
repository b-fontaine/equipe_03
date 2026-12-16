import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/repositories/passeurs_repository.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/route_ouverte.dart';
import 'package:projet_fil_rouge/features/routes/domain/repositories/routes_repository.dart';

import '../../../helpers/ouvrir_application.dart';

void main() {
  testWidgets('depuis l’accueil le greffier juge et accorde un repos', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await sl<PasseursRepository>().inscrire(
      const Passeur(nom: 'Écho-des-Brumes', voie: 'Brume', souffle: 2),
    );
    await sl<RoutesRepository>().ouvrir(
      const RouteOuverte(
        nature: NatureDuPeril.bete,
        peril: 17,
        usure: 4,
        renomPromis: 0,
      ),
    );

    await tester.tap(find.text('Greffier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Traversées'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('passeur_traversee')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Écho-des-Brumes · Brume').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('route_traversee')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Péril 17 · Usure 4').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('eclat_traversee')), '10');
    await tester.pumpAndSettle();

    final boutonJuger = find.widgetWithText(FilledButton, 'Juger la traversée');
    await tester.tap(boutonJuger);
    await tester.pumpAndSettle();
    expect(find.text('Passage rompu · Total 16 · Souffle restant 0'), findsOne);
    expect(find.text('Souffle 0 · Épuisé'), findsOne);
    expect(tester.widget<FilledButton>(boutonJuger).onPressed, isNull);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Accorder un repos'));
    await tester.pumpAndSettle();
    expect(find.text('Repos accordé · Souffle rétabli à 12'), findsOne);
    expect(find.text('Souffle 12'), findsOne);
    expect(tester.widget<FilledButton>(boutonJuger).onPressed, isNotNull);
  });

  testWidgets('le jugement affiche le gain et le seuil du nouveau rang', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await sl<PasseursRepository>().inscrire(
      const Passeur(
        nom: 'Écho-des-Brumes',
        voie: 'Brume',
        souffle: 12,
        renom: 99,
      ),
    );
    await sl<RoutesRepository>().ouvrir(
      const RouteOuverte(
        nature: NatureDuPeril.bete,
        peril: 17,
        usure: 0,
        renomPromis: 1,
      ),
    );

    await tester.tap(find.text('Greffier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Traversées'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('passeur_traversee')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Écho-des-Brumes · Brume').last);
    await tester.pumpAndSettle();
    expect(find.text('Rang 1 · Renom 99'), findsOne);

    await tester.tap(find.byKey(const Key('route_traversee')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Péril 17 · Usure 0').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('eclat_traversee')), '11');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Juger la traversée'));
    await tester.pumpAndSettle();
    expect(find.text('Rang 2 · Renom 100'), findsOne);
    expect(
      find.text('Renom +1 · Cumul 100 · Rang 1 → 2 (seuil 100)'),
      findsOne,
    );
  });
}
