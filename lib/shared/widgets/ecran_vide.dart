import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Écran temporaire, en attendant de coder chaque fonctionnalité.
class EcranVide extends StatelessWidget {
  const EcranVide({super.key, required this.titre, required this.aFaire});

  final String titre;
  final String aFaire;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 110),
        children: [
          Text(titre, style: AppText.ecran),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(aFaire, style: AppText.corps.copyWith(color: AppColors.gris)),
            ),
          ),
        ],
      ),
    );
  }
}
