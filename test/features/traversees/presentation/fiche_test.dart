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
  testWidgets('US7 • état du comptoir puis historique en lecture seule', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    final repo = sl<PasseursRepository>();
    await repo.inscrire(
      const Passeur(nom: 'Aube', voie: 'veneur', souffle: 30),
    );
    await repo.inscrire(
      const Passeur(nom: 'Quartz', voie: 'pisteur', souffle: 0),
    );
    await sl<RoutesRepository>().ouvrir(
      const RouteOuverte(
        nature: NatureDuPeril.bete,
        peril: 17,
        usure: 6,
        renomPromis: 100,
      ),
    );
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Greffier'));
    await tap(find.text('Traversées'));
    await tap(find.byKey(const Key('passeur_traversee')));
    await tap(find.textContaining('Aube ·').last);
    await tap(find.byKey(const Key('route_traversee')));
    await tap(find.textContaining('Péril 17').last);
    expect(find.textContaining('Épuisés · Quartz'), findsOneWidget);
    expect(find.textContaining('Aube (1 → 2)'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('eclat_traversee')), '11');
    await tester.pumpAndSettle();
    await tap(find.text('Juger la traversée'));
    await tap(find.text('Passeur'));
    expect(find.textContaining('Épuisés · Quartz'), findsNothing);
    expect(find.text('Juger la traversée'), findsNothing);
    expect(find.textContaining('Souffle perdu 0'), findsOneWidget);
    expect(find.textContaining('200 avant le rang 3'), findsOneWidget);
  });
}
