import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/synchro.dart';

/// Éléments communs à tous les écrans (cahier §3) : bandeau « Hors ligne »
/// en haut, et petite icône qui tourne pendant la synchronisation.
class BandeauReseau extends StatelessWidget {
  const BandeauReseau({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Synchro.instance,
      builder: (context, _) {
        final synchro = Synchro.instance;
        return Stack(
          children: [
            Column(
              children: [
                if (synchro.horsLigne)
                  Container(
                    width: double.infinity,
                    color: AppColors.mangueDoux,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_off_rounded, size: 18, color: AppColors.mangueTexte),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Hors ligne · tes données sont enregistrées sur le téléphone',
                                style: AppText.petit.copyWith(color: AppColors.mangueTexte, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: MediaQuery.removePadding(context: context, removeTop: synchro.horsLigne, child: child),
                ),
              ],
            ),
            if (synchro.enCours && !synchro.horsLigne)
              const Positioned(
                top: 0,
                right: 8,
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(6),
                    child: SizedBox.square(
                      dimension: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.bissap),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
