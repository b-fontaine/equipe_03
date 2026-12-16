// Écran d'inscription d'un passeur : saisir le nom et la voie, puis lire le résultat.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/selecteur_de_role.dart';
import 'inscription_cubit.dart';
import 'inscription_state.dart';

class InscriptionPage extends StatefulWidget {
  const InscriptionPage({super.key});

  @override
  State<InscriptionPage> createState() => _InscriptionPageState();
}

class _InscriptionPageState extends State<InscriptionPage> {
  final _nom = TextEditingController();
  final _voie = TextEditingController();

  @override
  void dispose() {
    _nom.dispose();
    _voie.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InscriptionCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inscrire un passeur'),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      body: Padding(
        padding: const .all(16),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            TextField(
              key: const Key('nom_passeur'),
              controller: _nom,
              decoration: const InputDecoration(labelText: 'Nom du passeur'),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('voie_passeur'),
              controller: _voie,
              decoration: const InputDecoration(labelText: 'Voie'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  cubit.inscrire(nom: _nom.text, nomVoie: _voie.text),
              child: const Text('Inscrire'),
            ),
            const SizedBox(height: 16),
            BlocBuilder<InscriptionCubit, InscriptionState>(
              builder: (context, state) => switch (state) {
                InscriptionAttendue() => const SizedBox.shrink(),
                InscriptionReussie(:final passeur) => Text(
                  'Passeur inscrit : ${passeur.nom}, souffle ${passeur.souffle}, rang ${passeur.rang}.',
                  key: const Key('resultat'),
                ),
                InscriptionRefusee(:final message) ||
                InscriptionErreur(
                  :final message,
                ) => Text(message, key: const Key('resultat')),
              },
            ),
          ],
        ),
      ),
    );
  }
}
