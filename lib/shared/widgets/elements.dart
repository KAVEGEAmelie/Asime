import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/calculs.dart';
import '../format.dart';

/// Avatar à initiale (« K », « Y »…) avec une couleur stable par nom.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.nom, this.taille = 44});

  final String nom;
  final double taille;

  static const _couleurs = [
    (AppColors.mangueDoux, AppColors.mangueTexte),
    (Color(0xFFE6E0F8), Color(0xFF4B3C8C)),
    (AppColors.feuilleDoux, AppColors.feuilleTexte),
    (AppColors.bissapDoux, AppColors.bissapFonce),
  ];

  @override
  Widget build(BuildContext context) {
    final (fond, texte) = _couleurs[nom.trim().toLowerCase().hashCode.abs() % _couleurs.length];
    return Container(
      width: taille,
      height: taille,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(taille * 0.32)),
      child: Text(initiale(nom), style: AppText.fort.copyWith(color: texte, fontSize: taille * 0.38)),
    );
  }
}

/// Puce de filtre (« Tout · 8 », « Me doivent · 2 »).
class PuceFiltre extends StatelessWidget {
  const PuceFiltre({super.key, required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        showCheckmark: false,
        selectedColor: AppColors.bissap,
        backgroundColor: AppColors.blanc,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: AppText.bouton.copyWith(color: active ? AppColors.blanc : AppColors.encre),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

/// Petite pastille arrondie avec un point de couleur optionnel.
class Pastille extends StatelessWidget {
  const Pastille({super.key, required this.texte, required this.fond, required this.couleur, this.point = true});

  final String texte;
  final Color fond;
  final Color couleur;
  final bool point;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (point) ...[
            Container(width: 6, height: 6, decoration: BoxDecoration(color: couleur, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Text(texte, style: AppText.etiquette.copyWith(color: couleur)),
        ],
      ),
    );
  }
}

/// Libellés des moyens de paiement.
const moyensPaiement = {'cash': 'Cash', 'mixx': 'Mixx', 'moov': 'Moov', 'virement': 'Virement'};

/// Pastille de paiement d'une commande (cahier §6.1).
class PastillePaiement extends StatelessWidget {
  const PastillePaiement({super.key, required this.commande, required this.comptes});

  final Commande commande;
  final Comptes comptes;

  @override
  Widget build(BuildContext context) {
    return switch (comptes.etatPaiement(commande)) {
      EtatPaiement.paye => Pastille(
          texte: 'Payé${_moyen()}',
          fond: AppColors.feuilleDoux,
          couleur: AppColors.feuilleTexte,
        ),
      EtatPaiement.partiel => Pastille(
          texte: 'Reste ${fcfa(comptes.resteDu(commande))}',
          fond: AppColors.mangueDoux,
          couleur: AppColors.mangueTexte,
        ),
      EtatPaiement.cashLivraison =>
        const Pastille(texte: 'Cash', fond: AppColors.mangueDoux, couleur: AppColors.mangueTexte),
      EtatPaiement.nonPaye =>
        const Pastille(texte: 'Non payé', fond: AppColors.pimentDoux, couleur: AppColors.pimentTexte),
    };
  }

  String _moyen() {
    final moyen = comptes.moyenPaiement(commande);
    return moyen == null ? '' : ' · ${moyensPaiement[moyen]}';
  }
}

/// État vide d'une liste : une phrase et un bouton (cahier §3).
class EtatVide extends StatelessWidget {
  const EtatVide({super.key, required this.icone, required this.texte, this.action, this.onAction});

  final IconData icone;
  final String texte;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      child: Column(
        children: [
          Icon(icone, size: 44, color: AppColors.grisClair),
          const SizedBox(height: 12),
          Text(texte, style: AppText.fort.copyWith(color: AppColors.gris), textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(backgroundColor: AppColors.bissap),
              child: Text(action!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Titre de section dans un formulaire.
class Etiquette extends StatelessWidget {
  const Etiquette(this.texte, {super.key});
  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(texte, style: AppText.fort),
      );
}

/// Demande de confirmation avant une action définitive (cahier §3).
Future<bool> confirmer(BuildContext context, {required String titre, required String texte, required String action}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titre),
      content: Text(texte),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(action, style: const TextStyle(color: AppColors.piment)),
        ),
      ],
    ),
  );
  return ok ?? false;
}
