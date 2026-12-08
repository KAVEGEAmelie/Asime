import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/liens.dart';
import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/donnees.dart';
import '../../shared/format.dart';
import '../../shared/widgets/elements.dart';
import '../abonnement/limites.dart';
import '../clientes/encaisser.dart';
import '../clientes/fiche_cliente_page.dart';
import '../connexion/connexion.dart';
import 'commande_form_page.dart';
import 'commandes_depot.dart';

Future<void> ouvrirCommande(BuildContext context, String id) => Navigator.of(context, rootNavigator: true)
    .push(MaterialPageRoute(builder: (_) => CommandeDetailPage(commandeId: id)));

Future<void> nouvelleCommande(BuildContext context, {Cliente? cliente}) async {
  if (!await Limites.commandePossible(context) || !context.mounted) return;
  await Navigator.of(context, rootNavigator: true)
      .push(MaterialPageRoute(builder: (_) => CommandeFormPage(cliente: cliente)));
}

/// Écran 6.2 — détail d'une commande.
class CommandeDetailPage extends StatelessWidget {
  const CommandeDetailPage({super.key, required this.commandeId});

  final String commandeId;

  /// « Bonjour Kossiwa ! Ta commande n° A7K2 : … Total : 1 500 F »
  static String recapitulatif(Commande c, List<LignesCommandeData> lignes, Cliente? cliente, int reste) {
    final boutique = Connexion.instance.boutique!;
    return [
      'Bonjour${cliente == null ? '' : ' ${prenom(cliente.nom)}'} !',
      'Ta commande${c.numero == null ? '' : ' n° ${c.numero}'} chez ${boutique['nom']} :',
      for (final l in lignes) '${l.quantite} × ${l.nomProduit} (${fcfa(l.quantite * l.prixUnitaire)})',
      if (c.fraisLivraison > 0) 'Livraison : ${fcfa(c.fraisLivraison)}',
      'Total : ${fcfa(c.total)}',
      if (reste > 0 && reste < c.total) 'Reste à payer : ${fcfa(reste)}',
      'Merci !',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Donnees.instance,
      builder: (context, _) {
        final donnees = Donnees.instance.actuel;
        final commande = donnees.commandes.where((c) => c.id == commandeId).firstOrNull;
        if (commande == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        final comptes = donnees.comptes;
        final lignes = donnees.lignesDe(commande.id);
        final cliente = donnees.cliente(commande.clienteId);
        final reste = comptes.resteDu(commande);
        final annulee = commande.statut == 'annulee';
        final paiements = [for (final p in donnees.paiements) if (p.commandeId == commande.id) p];
        final verrouillee = commande.statut == 'livree' && reste == 0;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.creme,
            surfaceTintColor: Colors.transparent,
            title: Text(commande.numero == null ? 'Commande' : 'Commande ${commande.numero}', style: AppText.section),
            actions: [
              PopupMenuButton<String>(
                onSelected: (action) => _menu(context, action, commande, lignes),
                itemBuilder: (_) => [
                  if (annulee)
                    const PopupMenuItem(value: 'retablir', child: Text('Rétablir la commande'))
                  else
                    const PopupMenuItem(value: 'annuler', child: Text('Annuler la commande')),
                  const PopupMenuItem(value: 'dupliquer', child: Text('Dupliquer')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              _CarteCliente(cliente: cliente, commande: commande),
              const SizedBox(height: 14),
              if (annulee)
                const Pastille(texte: 'Commande annulée', fond: AppColors.pimentDoux, couleur: AppColors.pimentTexte)
              else
                _FriseStatut(commande: commande),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.blanc, borderRadius: BorderRadius.circular(22)),
                child: Column(
                  children: [
                    for (final l in lignes)
                      _LigneMontant(
                        gauche: Text.rich(TextSpan(children: [
                          TextSpan(text: '${l.quantite}× ', style: AppText.fort.copyWith(color: AppColors.bissap)),
                          TextSpan(text: l.nomProduit, style: AppText.corps),
                        ])),
                        montant: l.quantite * l.prixUnitaire,
                      ),
                    if (commande.fraisLivraison > 0)
                      _LigneMontant(gauche: const Text('Livraison', style: AppText.corps), montant: commande.fraisLivraison),
                    const Divider(height: 20, color: AppColors.ligne),
                    Row(
                      children: [
                        const Expanded(child: Text('Total', style: AppText.fort)),
                        Text(fcfa(commande.total), style: AppText.montantM),
                      ],
                    ),
                    if (!annulee) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(reste > 0 ? 'Reste à payer : ${fcfa(reste)}' : 'Entièrement payée', style: AppText.petit),
                          ),
                          PastillePaiement(commande: commande, comptes: comptes),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (commande.note != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.mangueDoux, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      const Icon(Icons.sticky_note_2_outlined, color: AppColors.mangueTexte),
                      const SizedBox(width: 10),
                      Expanded(child: Text(commande.note!, style: AppText.corps.copyWith(color: AppColors.mangueTexte))),
                    ],
                  ),
                ),
              ],
              if (paiements.isNotEmpty) ...[
                const Etiquette('Paiements'),
                for (final p in paiements)
                  _LigneMontant(
                    gauche: Text('${dateCourte(p.payeLe)} · ${moyensPaiement[p.moyen]}', style: AppText.corps),
                    montant: p.montant,
                    couleur: AppColors.feuille,
                  ),
              ],
              const SizedBox(height: 20),
              if (!annulee && reste > 0)
                FilledButton.icon(
                  onPressed: () => ouvrirEncaisser(context, cliente: cliente, commande: commande),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.bissap, minimumSize: const Size.fromHeight(52)),
                  icon: const Icon(Icons.payments_outlined),
                  label: Text('Encaisser ${fcfa(reste)}'),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: verrouillee || annulee
                          ? null
                          : () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => CommandeFormPage(commande: commande)),
                              ),
                      style: _styleSecondaire,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Modifier'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => launchUrl(
                        Liens.whatsapp(recapitulatif(commande, lignes, cliente, reste), numero: cliente?.telephone),
                        mode: LaunchMode.externalApplication,
                      ),
                      style: _styleSecondaire,
                      icon: const Icon(Icons.send_outlined),
                      label: const Text('Récapitulatif'),
                    ),
                  ),
                ],
              ),
              if (verrouillee)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Une commande livrée et payée ne peut plus être modifiée.', style: AppText.petit),
                ),
            ],
          ),
        );
      },
    );
  }

  static final _styleSecondaire = OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(48),
    foregroundColor: AppColors.encre,
    side: const BorderSide(color: AppColors.grisClair),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    textStyle: AppText.bouton,
  );

  Future<void> _menu(BuildContext context, String action, Commande commande, List<LignesCommandeData> lignes) async {
    final depot = CommandesDepot.instance;
    switch (action) {
      case 'annuler':
        final ok = await confirmer(
          context,
          titre: 'Annuler cette commande ?',
          texte: 'Elle sort de la caisse et du solde. Ses paiements deviennent une avance pour la cliente. Tu pourras la rétablir.',
          action: 'Annuler la commande',
        );
        if (ok) await depot.changerStatut(commande, 'annulee');
      case 'retablir':
        await depot.changerStatut(commande, 'en_attente');
      case 'dupliquer':
        if (!await Limites.commandePossible(context) || !context.mounted) return;
        final id = await depot.dupliquer(commande, lignes);
        if (context.mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CommandeDetailPage(commandeId: id)));
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Commande dupliquée')));
        }
    }
  }
}

class _CarteCliente extends StatelessWidget {
  const _CarteCliente({required this.cliente, required this.commande});

  final Cliente? cliente;
  final Commande commande;

  @override
  Widget build(BuildContext context) {
    final remise = [
      libellesRemise[commande.remise],
      if (commande.adresse != null) adresseLisible(commande.adresse!),
    ].join(' · ');
    final carte = lienCarte(commande.adresse);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.blanc, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          Avatar(nom: cliente?.nom ?? '?'),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: cliente == null ? null : () => ouvrirFicheCliente(context, cliente!.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cliente?.nom ?? 'Sans nom', style: AppText.fort),
                  Text('${dateCourte(commande.createdAt)} à ${heure(commande.createdAt)} · $remise', style: AppText.petit),
                ],
              ),
            ),
          ),
          // Position GPS envoyée par la cliente depuis le menu : itinéraire dans l'appli de cartes.
          if (carte != null)
            IconButton(
              onPressed: () => launchUrl(carte, mode: LaunchMode.externalApplication),
              tooltip: 'Itinéraire',
              icon: const Icon(Icons.directions_outlined, color: AppColors.mangueTexte),
            ),
          if (cliente?.telephone != null) ...[
            IconButton(
              onPressed: () => launchUrl(Liens.whatsapp('', numero: cliente!.telephone), mode: LaunchMode.externalApplication),
              tooltip: 'WhatsApp',
              icon: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.feuille),
            ),
            IconButton(
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: cliente!.telephone)),
              tooltip: 'Appeler',
              icon: const Icon(Icons.call_outlined, color: AppColors.bissap),
            ),
          ],
        ],
      ),
    );
  }
}

/// Frise En attente → Prête → Livrée ; toucher une étape change le statut.
class _FriseStatut extends StatelessWidget {
  const _FriseStatut({required this.commande});
  final Commande commande;

  @override
  Widget build(BuildContext context) {
    final actuel = statutsCommande.indexOf(commande.statut);
    return Row(
      children: [
        for (var i = 0; i < statutsCommande.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => CommandesDepot.instance.changerStatut(commande, statutsCommande[i]),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Container(height: 3, color: i == 0 ? Colors.transparent : (i <= actuel ? AppColors.bissap : AppColors.ligne))),
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: i <= actuel ? AppColors.bissap : AppColors.ligne,
                        child: Icon(i < actuel ? Icons.check_rounded : _icones[i], size: 16, color: i <= actuel ? AppColors.blanc : AppColors.gris),
                      ),
                      Expanded(
                        child: Container(
                          height: 3,
                          color: i == statutsCommande.length - 1 ? Colors.transparent : (i < actuel ? AppColors.bissap : AppColors.ligne),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    libellesStatut[statutsCommande[i]]!,
                    style: AppText.etiquette.copyWith(color: i <= actuel ? AppColors.bissap : AppColors.gris),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  static const _icones = [Icons.hourglass_top_rounded, Icons.inventory_2_outlined, Icons.local_shipping_outlined];
}

class _LigneMontant extends StatelessWidget {
  const _LigneMontant({required this.gauche, required this.montant, this.couleur});

  final Widget gauche;
  final int montant;
  final Color? couleur;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: gauche),
            Text(milliers(montant), style: AppText.fort.copyWith(color: couleur)),
          ],
        ),
      );
}
