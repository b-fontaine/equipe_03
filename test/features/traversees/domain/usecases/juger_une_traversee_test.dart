// Test du cas d'usage JugerUneTraversee : garde du greffier, puis total et passage.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/jugement.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/passage.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_de_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';

void main() {
  const veneur = Passeur(nom: 'Ondine', voie: 'Veneur', souffle: 12, rang: 1);
  const bete17 = RouteDeTraversee(nature: NatureDuPeril.bete, peril: 17);

  test('le greffier juge la traversée : total 17 et passage tenu', () {
    final juger = JugerUneTraversee(
      UtilisateurCourantSimule(role: Role.greffier),
    );

    final jugement = juger(passeur: veneur, route: bete17, eclat: 11);

    expect(jugement, const Jugement(total: 17, passage: Passage.tenue));
  });

  test('refuse au passeur de juger une traversée', () {
    final juger = JugerUneTraversee(
      UtilisateurCourantSimule(role: Role.passeur),
    );

    expect(
      () => juger(passeur: veneur, route: bete17, eclat: 11),
      throwsA(isA<AccesRefuse>()),
    );
  });
}
