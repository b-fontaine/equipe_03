// Tests des règles du jugement : le total (exemples de PROJET.md) et le passage tenu ou rompu.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/passage.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/route_de_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/regles/juger_la_traversee.dart';

void main() {
  const veneur = Passeur(nom: 'Ondine', voie: 'Veneur', souffle: 12, rang: 1);
  const heraut = Passeur(nom: 'Ondine', voie: 'Héraut', souffle: 12, rang: 1);
  const bete17 = RouteDeTraversee(nature: NatureDuPeril.bete, peril: 17);
  const faction10 = RouteDeTraversee(nature: NatureDuPeril.faction, peril: 10);

  group('totalDeLaTraversee', () {
    test('un veneur de rang 1 sur une bête de péril 17 avec un éclat de 11 totalise 17', () {
      expect(totalDeLaTraversee(passeur: veneur, route: bete17, eclat: 11), 17);
    });

    test('le même veneur avec un éclat de 10 totalise 16', () {
      expect(totalDeLaTraversee(passeur: veneur, route: bete17, eclat: 10), 16);
    });

    test('un héraut de rang 1 sur une route de faction de péril 10 avec un éclat de 10 totalise 16', () {
      expect(
        totalDeLaTraversee(passeur: heraut, route: faction10, eclat: 10),
        16,
      );
    });
  });

  group('passageDe', () {
    test('un total égal au péril fait passer la traversée', () {
      expect(passageDe(total: 17, peril: 17), Passage.tenue);
    });

    test('un total inférieur au péril rompt la traversée', () {
      expect(passageDe(total: 16, peril: 17), Passage.rompue);
    });
  });
}
