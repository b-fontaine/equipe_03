// Étape « je juge la traversée avec un éclat de {n} » : appelle le cas d'usage, garde le jugement ou le refus.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/features/traversees/domain/regles/eclat_de_lune.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';

import '../helpers/traversee_en_cours.dart';

/// Usage: je juge la traversée avec un éclat de {10}
Future<void> jeJugeLaTraverseeAvecUnEclatDe(
  WidgetTester tester,
  num param1,
) async {
  final etat = traverseeEnCours;
  final passeur = etat.passeur;
  final route = etat.route;
  if (passeur == null || route == null) {
    fail('Il faut un passeur et une route avant de juger la traversée.');
  }
  etat.jugement = null;
  etat.refus = null;
  // Seuls le refus d'accès et l'éclat hors bornes sont attendus ici : toute autre erreur doit faire échouer le test.
  try {
    etat.jugement = sl<JugerUneTraversee>()(
      passeur: passeur,
      route: route,
      eclat: param1.toInt(),
    );
  } on AccesRefuse catch (refus) {
    etat.refus = refus;
  } on EclatHorsBornes catch (refus) {
    etat.refus = refus;
  }
}
