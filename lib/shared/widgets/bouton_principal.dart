import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Grand bouton bissap pleine largeur (« Nouvelle commande » dans les maquettes).
/// Grisé quand [onPressed] est null ; affiche une roue pendant [chargement].
class BoutonPrincipal extends StatelessWidget {
  const BoutonPrincipal({super.key, required this.label, required this.onPressed, this.chargement = false});

  final String label;
  final VoidCallback? onPressed;
  final bool chargement;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: chargement ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.bissap,
          disabledBackgroundColor: AppColors.grisClair,
          disabledForegroundColor: AppColors.blanc,
        ),
        child: chargement
            ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.blanc))
            : Text(label),
      ),
    );
  }
}
