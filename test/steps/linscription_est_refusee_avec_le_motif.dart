// Étape « l'inscription est refusée avec le motif {'…'} » : le motif s'affiche à l'écran.
import 'package:flutter_test/flutter_test.dart';

/// Usage: l'inscription est refusée avec le motif {'Voie inconnue'}
Future<void> linscriptionEstRefuseeAvecLeMotif(
  WidgetTester tester,
  String param1,
) async {
  expect(find.textContaining(param1), findsOneWidget);
}
