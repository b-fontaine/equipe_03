// Tests de la règle de l'éclat de lune : un entier de 1 à 20, refusé hors de ces bornes.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/regles/eclat_de_lune.dart';

void main() {
  test('accepte tous les éclats de 1 à 20, bornes comprises', () {
    for (var eclat = 1; eclat <= 20; eclat++) {
      expect(() => verifierEclat(eclat), returnsNormally);
    }
  });

  test('refuse un éclat de 0', () {
    expect(() => verifierEclat(0), throwsA(isA<EclatHorsBornes>()));
  });

  test('refuse un éclat de 21', () {
    expect(() => verifierEclat(21), throwsA(isA<EclatHorsBornes>()));
  });
}
