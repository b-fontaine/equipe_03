// Cas d'usage protégé : le greffier voit les passeurs dont le rang changerait sur la route ouverte.
import 'dart:math';

import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../../../routes/domain/entities/route_ouverte.dart';
import '../../../traversees/domain/entities/passage.dart';
import '../../../traversees/domain/regles/renom_de_traversee.dart';
import '../entities/projection_de_rang.dart';
import '../regles/rangs.dart';
import '../repositories/passeurs_repository.dart';

class ListerLesPasseursQuiChangentDeRang {
  ListerLesPasseursQuiChangentDeRang(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  /// Renvoie les passeurs dont le rang changerait si la route ouverte était traversée en tenue ordinaire.
  /// Un passeur épuisé ne peut pas être jugé : il n'est pas compté.
  /// Lève [AccesRefuse] si le rôle n'est pas greffier.
  Future<List<ProjectionDeRang>> call(RouteOuverte route) async {
    garde.verifier(_utilisateur);
    final gainDeRenom = renomDeTraversee(Passage.tenue, route.renomPromis);
    final passeurs = await _repository.lister();
    final projections = <ProjectionDeRang>[];
    for (final passeur in passeurs.where((p) => !p.estEpuise)) {
      // Même règle que le registre : le rang ne recule jamais.
      final rangProjete = max(
        passeur.rang,
        rangPourRenom(passeur.renom + gainDeRenom),
      );
      if (rangProjete > passeur.rang) {
        projections.add(
          ProjectionDeRang(passeur: passeur, rangProjete: rangProjete),
        );
      }
    }
    return projections;
  }
}
