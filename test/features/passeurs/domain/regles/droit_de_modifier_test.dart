// Règle de propriété : le greffier modifie toute fiche, le passeur seulement celle dont le nom est son identifiant.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/regles/droit_de_modifier.dart';

void main() {
  const fiche = Passeur(id: 1, nom: 'ondine', voie: 'Brume', souffle: 12);

  test('le greffier peut modifier toute fiche', () {
    final greffier = UtilisateurCourantSimule(
      identifiant: 'greffier-1',
      role: Role.greffier,
    );

    expect(peutModifierLaFiche(utilisateur: greffier, passeur: fiche), isTrue);
  });

  test(
    'le passeur peut modifier sa propre fiche (nom égal à son identifiant)',
    () {
      final passeur = UtilisateurCourantSimule(
        identifiant: 'ondine',
        role: Role.passeur,
      );

      expect(peutModifierLaFiche(utilisateur: passeur, passeur: fiche), isTrue);
    },
  );

  test('le passeur ne peut pas modifier la fiche d’un autre', () {
    final autre = UtilisateurCourantSimule(
      identifiant: 'ysolde',
      role: Role.passeur,
    );

    expect(peutModifierLaFiche(utilisateur: autre, passeur: fiche), isFalse);
  });
}
