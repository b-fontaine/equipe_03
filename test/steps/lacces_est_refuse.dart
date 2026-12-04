// Étape « l'accès est refusé » : le message de refus s'affiche à l'écran.
import 'package:flutter_test/flutter_test.dart';

/// Usage: l'accès est refusé
Future<void> laccesEstRefuse(WidgetTester tester) async {
  expect(find.textContaining('Accès refusé'), findsOneWidget);
}
