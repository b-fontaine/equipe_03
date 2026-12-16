// Étape « le passeur {'nom'} est de rang {n} sur la voie {'voie'} » : prépare le passeur du jugement.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';

import '../helpers/traversee_en_cours.dart';

/// Usage: le passeur {'Ondine'} est de rang {1} sur la voie {'Veneur'}
Future<void> lePasseurEstDeRangSurLaVoie(
  WidgetTester tester,
  String param1,
  num param2,
  String param3,
) async {
  traverseeEnCours.passeur = Passeur(
    nom: param1,
    voie: param3,
    // Sans effet sur le jugement : la story 3 ne touche ni au souffle ni au renom.
    souffle: 12,
    rang: param2.toInt(),
  );
}
