// Sélecteur de rôle affiché dans la barre de titre (démonstration, pas une connexion).
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/roles/role.dart';
import 'role_cubit.dart';

class SelecteurDeRole extends StatelessWidget {
  const SelecteurDeRole({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoleCubit, Role>(
      builder: (context, role) =>
          MediaQuery.sizeOf(context).width < 760 ||
              MediaQuery.textScalerOf(context).scale(14) > 16
          ? PopupMenuButton<Role>(
              tooltip: 'Changer de rôle',
              initialValue: role,
              onSelected: context.read<RoleCubit>().choisir,
              itemBuilder: (_) => [
                for (final r in Role.values)
                  PopupMenuItem(value: r, child: Text(r.libelle)),
              ],
              child: SizedBox(
                height: 48,
                child: Row(
                  mainAxisSize: .min,
                  children: [Text(role.libelle), const Icon(Icons.expand_more)],
                ),
              ),
            )
          : SegmentedButton<Role>(
              showSelectedIcon: false,
              segments: [
                for (final r in Role.values)
                  ButtonSegment(value: r, label: Text(r.libelle)),
              ],
              selected: {role},
              onSelectionChanged: (choix) =>
                  context.read<RoleCubit>().choisir(choix.single),
            ),
    );
  }
}
