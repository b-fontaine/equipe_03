// Étape « la route est de nature {'nature'} de péril {n} » : prépare la route du jugement.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_de_traversee.dart';

import '../helpers/traversee_en_cours.dart';

/// Usage: la route est de nature {'faction'} de péril {10}
Future<void> laRouteEstDeNatureDePeril(
  WidgetTester tester,
  String param1,
  num param2,
) async {
  traverseeEnCours.route = RouteDeTraversee(
    nature: NatureDuPeril.values.byName(param1),
    peril: param2.toInt(),
  );
}
