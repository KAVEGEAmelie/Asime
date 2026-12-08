import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../features/visite/visite_guidee.dart';

/// Barre de navigation flottante (composant "Nav" dans Figma).
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _onglets = [
    (Icons.home_outlined, 'Accueil'),
    (Icons.receipt_long_outlined, 'Commandes'),
    (Icons.grid_view_rounded, 'Catalogue'),
    (Icons.people_outline, 'Clientes'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Container(
        height: 68,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.encre,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x4D2A1B24), blurRadius: 28, offset: Offset(0, 12))],
        ),
        child: Row(
          children: [
            for (var i = 0; i < _onglets.length; i++)
              Expanded(
                child: _Onglet(
                  key: CiblesVisite.onglets[i],
                  icone: _onglets[i].$1,
                  label: _onglets[i].$2,
                  actif: i == index,
                  onTap: () => onTap(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Onglet extends StatelessWidget {
  const _Onglet({super.key, required this.icone, required this.label, required this.actif, required this.onTap});

  final IconData icone;
  final String label;
  final bool actif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final couleur = actif ? AppColors.blanc : AppColors.grisClair;
    return Semantics(
      button: true,
      selected: actif,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: actif ? AppColors.bissap : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icone, size: 22, color: couleur),
              const SizedBox(height: 2),
              Text(label, style: AppText.nav.copyWith(color: couleur)),
            ],
          ),
        ),
      ),
    );
  }
}
