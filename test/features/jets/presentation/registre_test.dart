import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/ouvrir_application.dart';

void main() {
  testWidgets('le registre reste accessible sur un écran étroit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await ouvrirApplication(tester);
    expect(find.text('L’Octroi de Cendrelune'), findsOneWidget);
    for (final titre in [
      'Inscrire un passeur',
      'Routes du comptoir',
      'Traversées',
    ]) {
      await tester.tap(find.text(titre));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });
}
