import '../../../../core/domain/roles/require_role.dart';
import '../../../../core/domain/roles/role.dart';
import '../../../../core/domain/roles/utilisateur_courant.dart';
import '../regles/voies.dart';
import '../repositories/passeurs_repository.dart';
import 'inscrire_un_passeur.dart';

class PasseurNonEpuise implements Exception {
  const PasseurNonEpuise();

  @override
  String toString() => 'Le repos est réservé aux passeurs épuisés.';
}

class AccorderUnRepos {
  AccorderUnRepos(this._repository, this._utilisateur);

  static const garde = RequireRole({Role.greffier});

  final PasseursRepository _repository;
  final UtilisateurCourant _utilisateur;

  Future<int> call(int idPasseur) async {
    garde.verifier(_utilisateur);
    return _repository.modifierProgression<int>(idPasseur, (passeur) {
      if (!passeur.estEpuise) throw const PasseurNonEpuise();
      final voie = trouverVoie(passeur.voie);
      if (voie == null) throw VoieInconnue(passeur.voie);

      final souffle = voie.souffleMaximum(passeur.rang);
      return (
        souffle: souffle,
        renom: passeur.renom,
        rang: passeur.rang,
        resultat: souffle,
      );
    });
  }
}
