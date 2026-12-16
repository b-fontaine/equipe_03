// Étape « j'ouvre la route de nature {'…'}, de péril {n}, d'usure {n} et de renom promis {n} ».
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Usage: Quand j'ouvre la route de nature {'Bête'}, de péril {17}, d'usure {2} et de renom promis {5}
Future<void> jouvreLaRouteDeNatureDePerilDusureEtDeRenomPromis(
  WidgetTester tester,
  String libelleNature,
  num peril,
  num usure,
  num renomPromis,
) async {
  await tester.tap(find.text(libelleNature));
  await tester.enterText(
    find.byKey(const Key('champ_peril')),
    '${peril.toInt()}',
  );
  await tester.enterText(
    find.byKey(const Key('champ_usure')),
    '${usure.toInt()}',
  );
  await tester.enterText(
    find.byKey(const Key('champ_renom_promis')),
    '${renomPromis.toInt()}',
  );
  await tester.tap(find.byKey(const Key('bouton_ouvrir_route')));
  await tester.pumpAndSettle();
}
