import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Cahier §10.5 — questions fréquentes.
class QuestionsPage extends StatelessWidget {
  const QuestionsPage({super.key});

  static const _questions = [
    (
      'Est-ce que l\'appli marche sans internet ?',
      'Oui. Commandes, clientes et paiements sont enregistrés sur ton téléphone, puis envoyés dès que le réseau revient. '
          'Il faut internet pour te connecter, modifier ton profil, importer une commande du menu et envoyer les photos.',
    ),
    (
      'Comment mes clientes commandent-elles ?',
      'Partage ton lien de menu sur WhatsApp. Ta cliente choisit ses articles sans rien installer, et sa commande '
          't\'arrive sur WhatsApp avec un code. Dans Commandes, touche « Importer une commande du menu » pour l\'enregistrer.',
    ),
    (
      'Comment relancer une cliente qui me doit de l\'argent ?',
      'Dans Clientes ou à l\'Accueil, touche le bouton WhatsApp à côté de son nom : le message de rappel est déjà écrit. '
          'Tu peux changer ce message dans Profil > Message de relance.',
    ),
    (
      'Une cliente paie en plusieurs fois, comment faire ?',
      'Touche « Encaisser » et indique le montant reçu. Asime calcule ce qu\'il reste à payer. Si tu ne choisis pas de '
          'commande, le paiement solde d\'abord les plus anciennes.',
    ),
    (
      'J\'ai oublié mon code PIN.',
      'Sur l\'écran du code, touche « Code oublié ». Tu recevras un code par SMS, puis tu choisiras un nouveau code PIN. '
          'Tes données ne sont pas perdues.',
    ),
    (
      'Je change de téléphone, je perds mes données ?',
      'Non, si tes changements ont bien été envoyés. Installe Asime sur le nouveau téléphone et connecte-toi avec ton '
          'numéro : tout revient.',
    ),
    (
      'Que se passe-t-il à la fin de l\'essai de 30 jours ?',
      'Tu passes à l\'offre Gratuite : 15 produits et 30 commandes par mois. Rien n\'est supprimé, et tu peux toujours '
          'consulter et encaisser tes commandes.',
    ),
    (
      'Est-ce qu\'Asime prend de l\'argent sur mes ventes ?',
      'Non. L\'argent de tes ventes va directement de ta cliente à toi. Asime ne touche pas à tes paiements.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.creme,
        surfaceTintColor: Colors.transparent,
        title: const Text('Questions fréquentes', style: AppText.section),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          for (final (question, reponse) in _questions)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.blanc,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  iconColor: AppColors.bissap,
                  collapsedIconColor: AppColors.gris,
                  title: Text(question, style: AppText.fort),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(reponse, style: AppText.corps.copyWith(color: AppColors.gris))],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
