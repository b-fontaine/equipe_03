// Écran des jets : lancer un dé, voir réussite ou échec, consulter et vider l'historique.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection.dart';
import '../../../core/presentation/registre.dart';
import '../../../core/presentation/selecteur_de_role.dart';
import '../../passeurs/presentation/inscription_cubit.dart';
import '../../passeurs/presentation/inscription_page.dart';
import '../../routes/presentation/routes_cubit.dart';
import '../../routes/presentation/routes_page.dart';
import '../../traversees/presentation/traversees_cubit.dart';
import '../../traversees/presentation/traversees_page.dart';
import '../domain/entities/jet.dart';
import 'jets_cubit.dart';
import 'jets_state.dart';

class JetsPage extends StatelessWidget {
  const JetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.shield_moon_outlined),
        title: const Text('Le comptoir'),
        actions: const [
          Padding(padding: .symmetric(horizontal: 8), child: SelecteurDeRole()),
        ],
      ),
      body: BlocConsumer<JetsCubit, JetsState>(
        // Effet ponctuel : listenWhen choisit les états à écouter (ceux qui portent une
        // alerte) ; le motif du listener refait le test pour lire le message sans « ! ».
        listenWhen: (avant, apres) => apres is JetsPret && apres.alerte != null,
        listener: (context, state) {
          if (state case JetsPret(alerte: final message?)) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) => switch (state) {
          JetsChargement() => const Center(child: CircularProgressIndicator()),
          JetsErreur(:final message) => Center(child: Text(message)),
          JetsPret() => _Contenu(state),
        },
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu(this.state);

  final JetsPret state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JetsCubit>();
    final dernier = state.dernierJet;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            LayoutBuilder(
              builder: (context, box) {
                final compact = box.maxWidth < 640;
                return Column(
                  children: [
                    Container(
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(18)),
                        gradient: LinearGradient(
                          colors: [Color(0xff203d40), Color(0xff366060)],
                        ),
                      ),
                      child: CustomPaint(
                        painter: const Remparts(),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xff183539),
                                const Color(0x00183539),
                              ],
                              stops: compact ? [0.22, 0.94] : [0.48, 0.8],
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              compact ? 18 : 32,
                              24,
                              compact ? 100 : 195,
                              24,
                            ),
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                const Text(
                                  'REGISTRE DES MARCHES',
                                  style: TextStyle(
                                    color: or,
                                    letterSpacing: 2,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'L’Octroi de Cendrelune',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: compact ? 24 : 36,
                                    height: 1.12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children:
                          [
                                _Acces(
                                  icone: Icons.person_add_alt,
                                  key: const Key('ouvrir_inscription'),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => BlocProvider(
                                        create: (_) => sl<InscriptionCubit>(),
                                        child: const InscriptionPage(),
                                      ),
                                    ),
                                  ),
                                  child: const Text('Inscrire un passeur'),
                                ),
                                _Acces(
                                  icone: Icons.map_outlined,
                                  key: const Key('ouvrir_routes'),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => BlocProvider(
                                        create: (_) =>
                                            sl<RoutesCubit>()..charger(),
                                        child: const RoutesPage(),
                                      ),
                                    ),
                                  ),
                                  child: const Text('Routes du comptoir'),
                                ),
                                _Acces(
                                  icone: Icons.nightlight_outlined,
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => BlocProvider(
                                        create: (_) =>
                                            sl<TraverseesCubit>()..charger(),
                                        child: const TraverseesPage(),
                                      ),
                                    ),
                                  ),
                                  child: const Text('Traversées'),
                                ),
                              ]
                              .map(
                                (item) => SizedBox(
                                  width: compact
                                      ? box.maxWidth
                                      : (box.maxWidth - 24) / 3,
                                  child: item,
                                ),
                              )
                              .toList(),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Container(
              decoration: panneau,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Wrap(
                    spacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Jets de dé',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Text(
                        'Degré de difficulté : ${JetsCubit.ddDemonstration}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: cubit.lancer,
                        icon: const Icon(Icons.casino_outlined),
                        label: const Text('Lancer le dé'),
                      ),
                      OutlinedButton(
                        onPressed: cubit.vider,
                        child: const Text('Vider l’historique'),
                      ),
                    ],
                  ),
                  if (dernier != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'Dernier jet : ${dernier.valeur} · ${_verdict(dernier)}',
                        key: const Key('dernier_jet'),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: or),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('Historique', style: Theme.of(context).textTheme.titleMedium),
            const Divider(color: filet),
            if (state.historique.isEmpty) const Text('Aucun jet enregistré.'),
            for (final jet in state.historique)
              ListTile(
                leading: Icon(
                  jet.reussi
                      ? Icons.check_circle_outline
                      : Icons.cancel_outlined,
                  color: jet.reussi
                      ? const Color(0xff94d7bc)
                      : const Color(0xffffad96),
                ),
                title: Text('${jet.valeur} contre ${jet.dd}'),
                trailing: Text(_verdict(jet)),
              ),
          ],
        ),
      ),
    );
  }

  String _verdict(Jet jet) => jet.reussi ? 'Réussite' : 'Échec';
}

class _Acces extends StatelessWidget {
  const _Acces({
    required this.icone,
    required this.onPressed,
    required this.child,
    super.key,
  });
  final IconData icone;
  final VoidCallback onPressed;
  final Widget child;
  @override
  Widget build(BuildContext context) => Material(
    color: ardoise,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: filet),
      borderRadius: BorderRadius.circular(14),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Row(
          children: [
            Icon(icone, color: or),
            const SizedBox(width: 10),
            Expanded(child: child),
            const Icon(Icons.arrow_forward_ios, size: 14, color: or),
          ],
        ),
      ),
    ),
  );
}
