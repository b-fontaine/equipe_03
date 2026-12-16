// Tests du cas d'usage ListerLesRoutes : lecture des routes du comptoir.
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/nature_du_peril.dart';
import 'package:projet_fil_rouge/features/routes/domain/entities/route_ouverte.dart';
import 'package:projet_fil_rouge/features/routes/domain/usecases/lister_les_routes.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  test('renvoie la liste des routes fournie par le repository', () async {
    final repository = MockRoutesRepository();
    const routesAttendues = [
      RouteOuverte(
        id: 2,
        nature: NatureDuPeril.faction,
        peril: 10,
        usure: 1,
        renomPromis: 3,
      ),
      RouteOuverte(
        id: 1,
        nature: NatureDuPeril.bete,
        peril: 17,
        usure: 2,
        renomPromis: 5,
      ),
    ];
    when(repository.lister).thenAnswer((_) async => routesAttendues);

    final lister = ListerLesRoutes(repository);
    final routes = await lister();

    expect(routes, routesAttendues);
    verify(repository.lister).called(1);
  });
}
