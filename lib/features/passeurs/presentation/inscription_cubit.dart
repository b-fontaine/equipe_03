// Cubit de l'écran d'inscription : reçoit l'action du greffier et produit les états.
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/roles/require_role.dart';
import '../domain/usecases/inscrire_un_passeur.dart';
import 'inscription_state.dart';

class InscriptionCubit extends Cubit<InscriptionState> {
  InscriptionCubit({required this._inscrireUnPasseur})
    : super(const InscriptionAttendue());

  final InscrireUnPasseur _inscrireUnPasseur;

  Future<void> inscrire({
    required String nom,
    required String nomVoie,
    String? proprietaire,
  }) async {
    try {
      final passeur = await _inscrireUnPasseur(
        nom: nom,
        nomVoie: nomVoie,
        proprietaire: proprietaire,
      );
      emit(InscriptionReussie(passeur));
    } on FormatException catch (e) {
      emit(InscriptionRefusee(e.message));
    } on AccesRefuse catch (refus) {
      emit(InscriptionRefusee(refus.toString()));
    } on VoieInconnue catch (inconnue) {
      emit(InscriptionRefusee(inconnue.toString()));
    } on Exception catch (e) {
      emit(InscriptionErreur('Inscription impossible : $e'));
    }
  }
}
