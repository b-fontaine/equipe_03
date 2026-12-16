import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/roles/role.dart';
import '../../../core/presentation/lexique.dart';
import '../../../core/presentation/role_cubit.dart';
import '../../../core/presentation/registre.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../../routes/domain/entities/route_ouverte.dart';
import 'suivi_du_registre.dart';
import 'traversees_cubit.dart';
import 'traversees_state.dart';

class TraverseesPage extends StatelessWidget {
  const TraverseesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.nightlight_outlined),
            SizedBox(width: 10),
            Flexible(
              child: Text('Traversées', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      body: Feuillet(
        child: BlocBuilder<TraverseesCubit, TraverseesState>(
          builder: (context, state) => switch (state) {
            TraverseesChargement() => const Center(
              child: CircularProgressIndicator(),
            ),
            TraverseesErreur(:final message) => Center(
              child: Column(
                mainAxisSize: .min,
                children: [
                  Text(message),
                  TextButton(
                    onPressed: context.read<TraverseesCubit>().charger,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
            TraverseesPret() => _Formulaire(state),
          },
        ),
      ),
    );
  }
}

class _Formulaire extends StatefulWidget {
  const _Formulaire(this.state);

  final TraverseesPret state;

  @override
  State<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends State<_Formulaire> {
  int? _idPasseur;
  RouteOuverte? _route;
  final _lecture = TextEditingController();
  @override
  void dispose() {
    _lecture.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cubit = context.read<TraverseesCubit>();
    final greffier = context.watch<RoleCubit>().state == Role.greffier;
    final passeur = state.passeurs.where((p) => p.id == _idPasseur).firstOrNull;
    final idPasseur = passeur?.id;
    final route = state.routes.contains(_route) ? _route : null;
    final eclat = switch (int.tryParse(_lecture.text.trim(), radix: 10)) {
      final valeur? when valeur >= 1 && valeur <= 20 => valeur,
      _ => null,
    };
    final peutAgir = greffier && !state.enCours;

    return ListView(
      padding: const .all(16),
      children: [
        if (state.passeurs.isEmpty)
          const Text('Inscrivez un passeur pour commencer.')
        else
          DropdownButton<int>(
            key: const Key('passeur_traversee'),
            value: passeur?.id,
            isExpanded: true,
            hint: const Text('Choisir un passeur'),
            onChanged: state.enCours
                ? null
                : (id) => setState(() => _idPasseur = id),
            items: [
              for (final p in state.passeurs)
                DropdownMenuItem(
                  value: p.id,
                  child: Text(
                    '${p.nom} · ${libelleVoie(p.voie)}',
                    overflow: .ellipsis,
                  ),
                ),
            ],
          ),
        if (passeur != null) ...[
          Text(
            passeur.estEpuise
                ? 'Souffle 0 · Épuisé'
                : 'Souffle ${passeur.souffle}',
          ),
          Text('Rang ${passeur.rang} · Renom ${passeur.renom}'),
        ],
        if (greffier) ...[
          const SizedBox(height: 12),
          if (state.routes.isEmpty)
            const Text('Ouvrez une route pour juger une traversée.')
          else
            DropdownButton<RouteOuverte>(
              key: const Key('route_traversee'),
              value: route,
              isExpanded: true,
              hint: const Text('Choisir une route'),
              onChanged: state.enCours
                  ? null
                  : (choix) => setState(() => _route = choix),
              items: [
                for (final r in state.routes)
                  DropdownMenuItem(
                    value: r,
                    child: Text(
                      '#${r.id} · ${libelleNatureDuPeril(r.nature)} · '
                      'Péril ${r.peril} · Usure ${r.usure}',
                      overflow: .ellipsis,
                    ),
                  ),
              ],
            ),
          TextField(
            key: const Key('eclat_traversee'),
            controller: _lecture,
            enabled: peutAgir,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.nightlight_outlined),
              labelText: 'Éclat de la lune',
              helperText: 'Entier de 1 à 20',
              errorText: _lecture.text.isNotEmpty && eclat == null
                  ? 'Saisissez un entier de 1 à 20.'
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed:
                    peutAgir &&
                        idPasseur != null &&
                        passeur?.estEpuise == false &&
                        route != null &&
                        eclat != null
                    ? () => cubit.juger(
                        idPasseur: idPasseur,
                        route: route,
                        eclat: eclat,
                      )
                    : null,
                child: const Text('Juger la traversée'),
              ),
              OutlinedButton(
                onPressed:
                    peutAgir && idPasseur != null && passeur?.estEpuise == true
                    ? () => cubit.accorderUnRepos(idPasseur)
                    : null,
                child: const Text('Accorder un repos'),
              ),
            ],
          ),
        ],
        if (state.enCours) const LinearProgressIndicator(),
        if (state.message case final message?)
          Padding(
            padding: const .only(top: 12),
            child: Semantics(liveRegion: true, child: Text(message)),
          ),
        if (state.progression case final progression?)
          Semantics(liveRegion: true, child: Text(progression)),
        if (!state.enCours && (greffier || idPasseur != null))
          SuiviDuRegistre(
            key: ValueKey((state, idPasseur, route, greffier)),
            id: idPasseur,
            route: route,
            greffier: greffier,
          ),
      ],
    );
  }
}
