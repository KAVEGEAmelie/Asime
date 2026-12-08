import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/calculs.dart';
import '../../data/donnees.dart';
import '../../data/synchro.dart';
import '../../shared/format.dart';
import '../../shared/widgets/elements.dart';
import 'commande_detail_page.dart';
import 'commandes_depot.dart';
import '../notifications/notifications.dart';
import 'import_menu.dart';

/// Écran 6.1 — commandes du jour et leur suivi.
class CommandesPage extends StatefulWidget {
  const CommandesPage({super.key});

  @override
  State<CommandesPage> createState() => _CommandesPageState();
}

class _CommandesPageState extends State<CommandesPage> {
  static const _onglets = {'en_attente': 'En attente', 'prete': 'Prêtes', 'livree': 'Livrées'};

  DateTime _jour = maintenant();
  String _statut = 'en_attente';
  bool _nonSoldees = false;

  Future<void> _choisirJour() async {
    final jour = await showDatePicker(
      context: context,
      initialDate: _jour.toLocal(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (jour != null) setState(() => _jour = DateTime.utc(jour.year, jour.month, jour.day, 12));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Donnees.instance,
      builder: (context, _) {
        final donnees = Donnees.instance.actuel;
        final comptes = donnees.comptes;
        final duJour = [for (final c in comptes.commandes) if (Comptes.memeJour(c.createdAt, _jour)) c]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final aEncaisser = comptes.aEncaisser(_jour);
        final sommeDue = aEncaisser.fold(0, (total, c) => total + comptes.resteDu(c));
        int nombre(String statut) => duJour.where((c) => c.statut == statut).length;

        final affichees = duJour
            .where((c) => c.statut == _statut && (!_nonSoldees || comptes.resteDu(c) > 0))
            .toList();
        final aujourdhui = Comptes.memeJour(_jour, maintenant());

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 84),
            child: FloatingActionButton(
              onPressed: () => nouvelleCommande(context),
              backgroundColor: AppColors.mangue,
              foregroundColor: AppColors.encre,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              tooltip: 'Nouvelle commande',
              child: const Icon(Icons.add_rounded, size: 30),
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: AppColors.bissap,
              onRefresh: Synchro.instance.synchroniser,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _choisirJour,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(dateLongue(_jour), style: AppText.petit),
                                  const Icon(Icons.expand_more_rounded, size: 16, color: AppColors.gris),
                                ],
                              ),
                              const Text('Commandes', style: AppText.ecran),
                            ],
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (choix) =>
                            choix == 'importer' ? ouvrirImportMenu(context) : setState(() => _statut = choix),
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'importer', child: Text('Importer une commande du menu')),
                          PopupMenuItem(value: 'annulee', child: Text('Annulées (${nombre('annulee')})')),
                        ],
                      ),
                    ],
                  ),
                  if (sommeDue > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => setState(() => _nonSoldees = !_nonSoldees),
                          child: Pastille(
                            texte: '${fcfa(sommeDue)} à encaisser',
                            fond: _nonSoldees ? AppColors.piment : AppColors.pimentDoux,
                            couleur: _nonSoldees ? AppColors.blanc : AppColors.pimentTexte,
                            point: false,
                          ),
                        ),
                      ),
                    ),
                  if (!aujourdhui)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => setState(() => _jour = maintenant()),
                        child: Text('Revenir à aujourd\'hui', style: AppText.bouton.copyWith(color: AppColors.bissap)),
                      ),
                    ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => ouvrirImportMenu(context),
                    icon: const Icon(Icons.shopping_basket_outlined, size: 20),
                    // Compteur des paniers envoyés depuis le menu, pas encore importés.
                    label: ValueListenableBuilder<int>(
                      valueListenable: Notifications.instance.paniers,
                      builder: (_, nombre, __) =>
                          Text(nombre > 0 ? 'Importer une commande du menu · $nombre' : 'Importer une commande du menu'),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.bissap,
                      backgroundColor: AppColors.blanc,
                      side: const BorderSide(color: AppColors.bissapDoux),
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: AppText.bouton,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(color: AppColors.blanc, borderRadius: BorderRadius.circular(18)),
                    child: Row(
                      children: [
                        for (final statut in statutsCommande)
                          Expanded(
                            child: _Onglet(
                              label: '${_onglets[statut]} · ${nombre(statut)}',
                              actif: _statut == statut,
                              onTap: () => setState(() => _statut = statut),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_statut == 'annulee')
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text('Commandes annulées', style: AppText.fort.copyWith(color: AppColors.piment)),
                    ),
                  const SizedBox(height: 14),
                  if (Donnees.instance.charge && affichees.isEmpty)
                    EtatVide(
                      icone: Icons.receipt_long_outlined,
                      texte: duJour.isEmpty ? 'Aucune commande ${aujourdhui ? 'aujourd\'hui' : 'ce jour-là'}' : 'Rien ici',
                      action: duJour.isEmpty && aujourdhui ? 'Enregistrer une commande' : null,
                      onAction: () => nouvelleCommande(context),
                    ),
                  for (final c in affichees) CarteCommande(commande: c, donnees: donnees),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Onglet extends StatelessWidget {
  const _Onglet({required this.label, required this.actif, required this.onTap});

  final String label;
  final bool actif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(color: actif ? AppColors.bissap : Colors.transparent, borderRadius: BorderRadius.circular(14)),
        alignment: Alignment.center,
        child: FittedBox(
          child: Text(label, style: AppText.bouton.copyWith(color: actif ? AppColors.blanc : AppColors.encre)),
        ),
      ),
    );
  }
}

/// Carte d'une commande : cliente, heure, remise, articles, total, pastille, action.
class CarteCommande extends StatelessWidget {
  const CarteCommande({super.key, required this.commande, required this.donnees});

  final Commande commande;
  final Instantane donnees;

  @override
  Widget build(BuildContext context) {
    final cliente = donnees.cliente(commande.clienteId);
    final lignes = donnees.lignesDe(commande.id);
    final suivant = CommandesDepot.statutSuivant(commande.statut);
    final remise =
        [libellesRemise[commande.remise], if (commande.adresse != null) adresseLisible(commande.adresse!)].join(' ');

    final carte = Material(
      color: AppColors.blanc,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: () => ouvrirCommande(context, commande.id),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Avatar(nom: cliente?.nom ?? '?'),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cliente?.nom ?? 'Sans nom', style: AppText.fort, overflow: TextOverflow.ellipsis),
                        Text('${ilYa(commande.createdAt)} · $remise', style: AppText.petit, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  if (commande.statut != 'annulee') PastillePaiement(commande: commande, comptes: donnees.comptes),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: AppColors.creme, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  children: [
                    for (final l in lignes)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text('${l.quantite}×', style: AppText.fort.copyWith(color: AppColors.bissap, fontSize: 14)),
                            ),
                            Expanded(child: Text(l.nomProduit, style: AppText.corps, overflow: TextOverflow.ellipsis)),
                            Text(milliers(l.quantite * l.prixUnitaire), style: AppText.corps.copyWith(color: AppColors.gris)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text(fcfa(commande.total), style: AppText.montantM)),
                  if (suivant != null)
                    FilledButton(
                      onPressed: () => CommandesDepot.instance.changerStatut(commande, suivant),
                      child: Text(suivant == 'prete' ? 'Marquer prête' : 'Marquer livrée'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (suivant == null) return Padding(padding: const EdgeInsets.only(bottom: 14), child: carte);

    // Glisser vers la gauche : passer au statut suivant.
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Dismissible(
        key: ValueKey('${commande.id}-${commande.statut}'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async {
          await CommandesDepot.instance.changerStatut(commande, suivant);
          return false;
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(color: AppColors.feuille, borderRadius: BorderRadius.circular(24)),
          child: Text(suivant == 'prete' ? 'Prête ✓' : 'Livrée ✓', style: AppText.fort.copyWith(color: AppColors.blanc)),
        ),
        child: carte,
      ),
    );
  }
}
