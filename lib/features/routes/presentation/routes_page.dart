// Écran des routes du comptoir : ouvrir une route (greffier) et consulter les routes ouvertes.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/lexique.dart';
import '../../../core/presentation/registre.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../domain/entities/nature_du_peril.dart';
import 'routes_cubit.dart';
import 'routes_state.dart';

class RoutesPage extends StatelessWidget {
  const RoutesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.map_outlined),
            SizedBox(width: 10),
            Flexible(
              child: Text(
                'Routes du comptoir',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      body: Feuillet(
        child: BlocConsumer<RoutesCubit, RoutesState>(
          listenWhen: (avant, apres) =>
              apres is RoutesPret && apres.alerte != null,
          listener: (context, state) {
            if (state case RoutesPret(alerte: final message?)) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(message)));
            }
          },
          builder: (context, state) => switch (state) {
            RoutesChargement() => const Center(
              child: CircularProgressIndicator(),
            ),
            RoutesErreur(:final message) => Center(child: Text(message)),
            RoutesPret() => _Contenu(state),
          },
        ),
      ),
    );
  }
}

class _Contenu extends StatefulWidget {
  const _Contenu(this.state);

  final RoutesPret state;

  @override
  State<_Contenu> createState() => _ContenuState();
}

class _ContenuState extends State<_Contenu> {
  NatureDuPeril _nature = NatureDuPeril.bete;
  final _peril = TextEditingController();
  final _usure = TextEditingController();
  final _renomPromis = TextEditingController();

  @override
  void dispose() {
    _peril.dispose();
    _usure.dispose();
    _renomPromis.dispose();
    super.dispose();
  }

  void _soumettre() {
    final cubit = context.read<RoutesCubit>();
    final peril = int.tryParse(_peril.text.trim(), radix: 10);
    final usure = int.tryParse(_usure.text.trim(), radix: 10);
    final renomPromis = int.tryParse(_renomPromis.text.trim(), radix: 10);
    if (peril == null || usure == null || renomPromis == null) {
      cubit.signalerSaisieInvalide(
        'Veuillez saisir des nombres entiers pour le péril, l’usure et le renom promis.',
      );
      return;
    }
    cubit.ouvrir(
      nature: _nature,
      peril: peril,
      usure: usure,
      renomPromis: renomPromis,
    );
  }

  @override
  Widget build(BuildContext context) {
    final routes = widget.state.routes;
    return Padding(
      padding: const .all(16),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          if (MediaQuery.sizeOf(context).width < 600)
            DropdownButton<NatureDuPeril>(
              key: const Key('nature_du_peril'),
              isExpanded: true,
              value: _nature,
              items: [
                for (final n in NatureDuPeril.values)
                  DropdownMenuItem(
                    value: n,
                    child: Text(libelleNatureDuPeril(n)),
                  ),
              ],
              onChanged: (n) {
                if (n != null) setState(() => _nature = n);
              },
            )
          else
            SegmentedButton<NatureDuPeril>(
              key: const Key('nature_du_peril'),
              segments: [
                for (final nature in NatureDuPeril.values)
                  ButtonSegment(
                    value: nature,
                    label: Text(libelleNatureDuPeril(nature)),
                  ),
              ],
              selected: {_nature},
              onSelectionChanged: (choix) =>
                  setState(() => _nature = choix.single),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('champ_peril'),
                  controller: _peril,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Péril'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const Key('champ_usure'),
                  controller: _usure,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Usure'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const Key('champ_renom_promis'),
                  controller: _renomPromis,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Renom promis'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('bouton_ouvrir_route'),
            onPressed: _soumettre,
            child: const Text('Ouvrir la route'),
          ),
          const SizedBox(height: 16),
          Text(
            'Routes ouvertes',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Expanded(
            child: routes.isEmpty
                ? const Text('Aucune route ouverte.')
                : ListView(
                    children: [
                      for (final route in routes)
                        ListTile(
                          leading: const Icon(Icons.alt_route),
                          title: Text(
                            '${libelleNatureDuPeril(route.nature)} · Péril ${route.peril}',
                          ),
                          subtitle: Text(
                            'Usure ${route.usure} · Renom promis ${route.renomPromis}',
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
