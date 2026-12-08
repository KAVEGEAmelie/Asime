import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/liens.dart';
import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/donnees.dart';
import '../../shared/format.dart';
import '../../shared/widgets/elements.dart';
import '../commandes/commande_detail_page.dart';
import 'cliente_page.dart';
import 'clientes_depot.dart';
import 'encaisser.dart';

Future<void> ouvrirFicheCliente(BuildContext context, String id) => Navigator.of(context, rootNavigator: true)
    .push(MaterialPageRoute(builder: (_) => FicheClientePage(clienteId: id)));

/// Écran 8.3 — fiche cliente.
class FicheClientePage extends StatelessWidget {
  const FicheClientePage({super.key, required this.clienteId});

  final String clienteId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Donnees.instance,
      builder: (context, _) {
        final donnees = Donnees.instance.actuel;
        final cliente = donnees.cliente(clienteId);
        if (cliente == null) return const Scaffold(body: Center(child: Text('Cliente introuvable')));

        final comptes = donnees.comptes;
        final solde = comptes.solde(cliente.id);
        final avance = comptes.avance(cliente.id);
        final relances = donnees.relancesDe(cliente.id);
        final commandes = comptes.commandesDe(cliente.id);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.creme,
            surfaceTintColor: Colors.transparent,
            actions: [
              PopupMenuButton<String>(
                onSelected: (action) => _menu(context, action, cliente, solde),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'modifier', child: Text('Modifier')),
                  PopupMenuItem(value: 'supprimer', child: Text('Supprimer')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              Row(
                children: [
                  Avatar(nom: cliente.nom, taille: 60),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(child: Text(cliente.nom, style: AppText.ecran.copyWith(fontSize: 24))),
                            if (comptes.estFidele(cliente.id)) ...[
                              const SizedBox(width: 8),
                              const Pastille(texte: 'Fidèle', fond: AppColors.mangueDoux, couleur: AppColors.mangueTexte, point: false),
                            ],
                          ],
                        ),
                        if (cliente.telephone != null) Text(telephone(cliente.telephone!), style: AppText.petit),
                      ],
                    ),
                  ),
                ],
              ),
              if (cliente.note != null) ...[
                const SizedBox(height: 10),
                Text(cliente.note!, style: AppText.corps.copyWith(color: AppColors.gris, fontStyle: FontStyle.italic)),
              ],
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: solde > 0 ? AppColors.pimentDoux : AppColors.feuilleDoux,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      solde > 0 ? 'Te doit ${fcfa(solde)}' : (avance > 0 ? 'Avance ${fcfa(avance)}' : 'À jour'),
                      style: AppText.montantM.copyWith(
                        color: solde > 0 ? AppColors.pimentTexte : AppColors.feuilleTexte,
                        fontSize: 26,
                      ),
                    ),
                    if (relances.isNotEmpty)
                      Text(
                        '${relances.length} relance${relances.length > 1 ? 's' : ''} · dernière ${jourRelatif(relances.first.envoyeeLe)}',
                        style: AppText.petit,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _BoutonRond(
                    icone: Icons.chat_bubble_outline_rounded,
                    label: 'WhatsApp',
                    couleur: AppColors.feuille,
                    onTap: cliente.telephone == null
                        ? null
                        : () => launchUrl(Liens.whatsapp('', numero: cliente.telephone), mode: LaunchMode.externalApplication),
                  ),
                  _BoutonRond(
                    icone: Icons.call_outlined,
                    label: 'Appeler',
                    couleur: AppColors.bissap,
                    onTap: cliente.telephone == null ? null : () => launchUrl(Uri(scheme: 'tel', path: cliente.telephone)),
                  ),
                  _BoutonRond(
                    icone: Icons.add_shopping_cart_rounded,
                    label: 'Commande',
                    couleur: AppColors.encre,
                    onTap: () => nouvelleCommande(context, cliente: cliente),
                  ),
                  if (solde > 0)
                    _BoutonRond(
                      icone: Icons.campaign_outlined,
                      label: 'Relancer',
                      couleur: AppColors.piment,
                      onTap: cliente.telephone == null
                          ? null
                          : () => ClientesDepot.instance.relancer(cliente, montant: solde, depuis: comptes.detteDepuis(cliente.id)),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => ouvrirEncaisser(context, cliente: cliente),
                style: FilledButton.styleFrom(backgroundColor: AppColors.bissap, minimumSize: const Size.fromHeight(52)),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Encaisser'),
              ),
              const SizedBox(height: 18),
              _Statistiques(donnees: donnees, cliente: cliente, commandes: commandes),
              const Etiquette('Historique'),
              _Historique(donnees: donnees, cliente: cliente),
            ],
          ),
        );
      },
    );
  }

  Future<void> _menu(BuildContext context, String action, Cliente cliente, int solde) async {
    if (action == 'modifier') {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => ClientePage(cliente: cliente)));
      return;
    }
    if (solde > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible : ${prenom(cliente.nom)} doit encore ${fcfa(solde)}.')),
      );
      return;
    }
    final ok = await confirmer(
      context,
      titre: 'Supprimer ${cliente.nom} ?',
      texte: 'Elle disparaît de ton carnet. Ses anciennes commandes restent dans l\'historique.',
      action: 'Supprimer',
    );
    if (!ok || !context.mounted) return;
    await ClientesDepot.instance.supprimerCliente(cliente.id);
    if (context.mounted) Navigator.pop(context);
  }
}

class _BoutonRond extends StatelessWidget {
  const _BoutonRond({required this.icone, required this.label, required this.couleur, this.onTap});

  final IconData icone;
  final String label;
  final Color couleur;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final actif = onTap != null;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: (actif ? couleur : AppColors.gris).withValues(alpha: 0.12),
                child: Icon(icone, color: actif ? couleur : AppColors.grisClair),
              ),
              const SizedBox(height: 4),
              Text(label, style: AppText.petit.copyWith(color: actif ? AppColors.encre : AppColors.grisClair)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nombre de commandes, total dépensé, produit préféré, cliente depuis.
class _Statistiques extends StatelessWidget {
  const _Statistiques({required this.donnees, required this.cliente, required this.commandes});

  final Instantane donnees;
  final Cliente cliente;
  final List<Commande> commandes;

  @override
  Widget build(BuildContext context) {
    final quantites = <String, int>{};
    for (final c in commandes) {
      for (final l in donnees.lignesDe(c.id)) {
        quantites[l.nomProduit] = (quantites[l.nomProduit] ?? 0) + l.quantite;
      }
    }
    final prefere = quantites.entries.isEmpty
        ? '—'
        : quantites.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    final depense = commandes.fold(0, (total, c) => total + c.total);

    Widget case_(String valeur, String label) => Expanded(
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.blanc, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(valeur, style: AppText.montantS, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(label, style: AppText.petit),
              ],
            ),
          ),
        );

    return Column(
      children: [
        Row(children: [case_('${commandes.length}', commandes.length > 1 ? 'commandes' : 'commande'), case_(fcfa(depense), 'dépensés')]),
        Row(children: [case_(prefere, 'produit préféré'), case_(dateCourte(cliente.createdAt), 'cliente depuis')]),
      ],
    );
  }
}

/// Commandes et paiements mélangés, du plus récent au plus ancien.
class _Historique extends StatelessWidget {
  const _Historique({required this.donnees, required this.cliente});

  final Instantane donnees;
  final Cliente cliente;

  @override
  Widget build(BuildContext context) {
    final comptes = donnees.comptes;
    final commandes = [for (final c in donnees.commandes) if (c.clienteId == cliente.id) c];
    final idsCommandes = {for (final c in commandes) c.id};
    final paiements = [
      for (final p in donnees.paiements)
        if (p.clienteId == cliente.id || idsCommandes.contains(p.commandeId)) p,
    ];
    final elements = <(DateTime, Widget)>[
      for (final c in commandes)
        (
          c.createdAt,
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: const CircleAvatar(
              backgroundColor: AppColors.bissapDoux,
              child: Icon(Icons.receipt_long_outlined, color: AppColors.bissap, size: 20),
            ),
            // Le montant seul en titre : « Commande · 2 542 000 F » se coupait en morceaux.
            title: Text(
              c.statut == 'annulee' ? 'Commande annulée' : fcfa(c.total),
              style: AppText.fort.copyWith(color: c.statut == 'annulee' ? AppColors.gris : null),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${dateCourte(c.createdAt)} · ${donnees.lignesDe(c.id).map((l) => '${l.quantite}× ${l.nomProduit}').join(', ')}',
              style: AppText.petit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: c.statut == 'annulee' ? null : PastillePaiement(commande: c, comptes: comptes),
            onTap: () => ouvrirCommande(context, c.id),
          ),
        ),
      for (final p in paiements)
        (
          p.payeLe,
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: const CircleAvatar(
              backgroundColor: AppColors.feuilleDoux,
              child: Icon(Icons.payments_outlined, color: AppColors.feuille, size: 20),
            ),
            title: Text('Paiement · ${moyensPaiement[p.moyen]}', style: AppText.fort),
            subtitle: Text('${dateCourte(p.payeLe)} à ${heure(p.payeLe)}', style: AppText.petit),
            trailing: Text('+${milliers(p.montant)}', style: AppText.montantS.copyWith(color: AppColors.feuille)),
            onTap: () => _supprimerPaiement(context, p),
          ),
        ),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    if (elements.isEmpty) return const EtatVide(icone: Icons.history_rounded, texte: 'Rien pour l\'instant');
    // Material (et non Container) : l'effet du toucher des lignes reste visible.
    return Material(
      color: AppColors.blanc,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < elements.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.ligne),
            elements[i].$2,
          ],
        ],
      ),
    );
  }

  Future<void> _supprimerPaiement(BuildContext context, Paiement p) async {
    final ok = await confirmer(
      context,
      titre: 'Supprimer ce paiement ?',
      texte: '${fcfa(p.montant)} du ${dateCourte(p.payeLe)}. La caisse et le solde seront corrigés.',
      action: 'Supprimer',
    );
    if (!ok) return;
    await ClientesDepot.instance.supprimerPaiement(p.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Paiement supprimé'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: 'Annuler', onPressed: () => ClientesDepot.instance.supprimerPaiement(p.id, supprime: false)),
      ));
    }
  }
}
