import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/lexique.dart';
import '../../passeurs/domain/entities/fiche_du_passeur.dart';
import '../../passeurs/domain/regles/rangs.dart';
import '../../passeurs/domain/regles/voies.dart';
import '../../routes/domain/entities/route_ouverte.dart';
import 'traversees_cubit.dart';

typedef _Suivi = ({FicheDuPasseur? fiche, String? epuises, String? promotions});

/// La clé du parent change à chaque sélection, changement de rôle ou écriture.
class SuiviDuRegistre extends StatefulWidget {
  const SuiviDuRegistre({
    required this.id,
    required this.route,
    required this.greffier,
    super.key,
  });
  final int? id;
  final RouteOuverte? route;
  final bool greffier;
  @override
  State<SuiviDuRegistre> createState() => _SuiviDuRegistreState();
}

class _SuiviDuRegistreState extends State<SuiviDuRegistre> {
  late Future<_Suivi> _suivi = _lire();
  Future<_Suivi> _lire() async {
    final cubit = context.read<TraverseesCubit>();
    final id = widget.id;
    final greffier = widget.greffier;
    final route = widget.route;
    final fiche = id == null ? null : await cubit.fiche(id);
    final epuises = greffier
        ? (await cubit.epuises()).map((p) => p.nom).join(', ')
        : null;
    final promotions = greffier && route != null
        ? (await cubit.projections(route))
              .map(
                (p) => '${p.passeur.nom} (${p.rangActuel} → ${p.rangProjete})',
              )
              .join(', ')
        : null;
    return (fiche: fiche, epuises: epuises, promotions: promotions);
  }

  Future<void> _renommer(int id, String actuel) async {
    var nom = actuel;
    final valeur = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Renommer le passeur'),
        content: TextFormField(
          initialValue: actuel,
          autofocus: true,
          onChanged: (v) => nom = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, nom),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (mounted && valeur != null) {
      await context.read<TraverseesCubit>().renommer(id, valeur);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<_Suivi>(
    future: _suivi,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return TextButton(
          onPressed: () => setState(() => _suivi = _lire()),
          child: const Text('Recharger le suivi'),
        );
      }
      final suivi = snapshot.data;
      if (suivi == null) return const LinearProgressIndicator();
      final fiche = suivi.fiche;
      final p = fiche?.passeur;
      final maximum = p == null
          ? null
          : trouverVoie(p.voie)?.souffleMaximum(p.rang) ??
                (p.voie == 'Brume'
                    ? voieEnregistree(p.voie).souffleMaximum(p.rang)
                    : null);
      return Column(
        crossAxisAlignment: .start,
        children: [
          const Divider(height: 28),
          if (suivi.epuises case final noms?)
            Text('Épuisés · ${noms.isEmpty ? 'aucun' : noms}'),
          if (suivi.promotions case final noms?)
            Text(
              'En cas de réussite ordinaire · ${noms.isEmpty ? 'aucune promotion' : noms}',
            ),
          if (fiche != null && p != null) ...[
            const SizedBox(height: 12),
            Text(
              '${p.nom} · ${libelleVoie(p.voie)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              'Souffle ${p.souffle}/${maximum ?? '—'} · ${p.rang >= seuilsDeRenom.length ? 'Rang maximum' : 'Renom restant : ${seuilsDeRenom[p.rang] - p.renom} avant le rang ${p.rang + 1}'}',
            ),
            if (context.read<TraverseesCubit>().peutRenommer(p.id!))
              TextButton(
                onPressed: () => _renommer(p.id!, p.nom),
                child: const Text('Renommer'),
              ),
            Text(
              'Historique des traversées',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (fiche.historique.isEmpty)
              const Text('Aucune traversée enregistrée.'),
            for (final t in fiche.historique.reversed)
              ListTile(
                title: Text(
                  '${libellePassage(t.jugement.passage)} · ${libelleNatureDuPeril(t.route.nature)} ${t.routeId == null ? '' : '#${t.routeId}'}',
                ),
                subtitle: Text(
                  'Éclat ${t.eclat} · Total ${t.jugement.total} · Péril ${t.route.peril}\n'
                  'Souffle perdu ${t.soufflePerdu ?? 'inconnu'} · Restant ${t.souffleApres} · Renom +${t.renomGagne} · Rang ${t.rangAvant} → ${t.rangApres}',
                ),
              ),
          ],
        ],
      );
    },
  );
}
