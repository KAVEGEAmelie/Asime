import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/calculs.dart';
import '../../data/donnees.dart';
import '../../data/synchro.dart';
import '../../shared/format.dart';
import '../../shared/widgets/elements.dart';
import 'cliente_page.dart';
import 'clientes_depot.dart';
import 'fiche_cliente_page.dart';

enum FiltreClientes { toutes, meDoivent, fideles, aRecontacter }

/// Écran 8.1 — carnet de clientes.
class ClientesPage extends StatefulWidget {
  const ClientesPage({super.key});

  /// Filtre à appliquer à la prochaine ouverture (« Tout voir » depuis l'Accueil).
  static final filtreDemande = ValueNotifier<FiltreClientes?>(null);

  @override
  State<ClientesPage> createState() => _ClientesPageState();
}

class _ClientesPageState extends State<ClientesPage> {
  final _recherche = TextEditingController();
  FiltreClientes _filtre = FiltreClientes.toutes;

  @override
  void initState() {
    super.initState();
    ClientesPage.filtreDemande.addListener(_filtreDemande);
    _filtreDemande();
  }

  @override
  void dispose() {
    ClientesPage.filtreDemande.removeListener(_filtreDemande);
    _recherche.dispose();
    super.dispose();
  }

  void _filtreDemande() {
    final demande = ClientesPage.filtreDemande.value;
    if (demande == null) return;
    setState(() => _filtre = demande);
    ClientesPage.filtreDemande.value = null;
  }

  void _ajouter() => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(builder: (_) => const ClientePage()));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Donnees.instance,
      builder: (context, _) {
        final donnees = Donnees.instance.actuel;
        final comptes = donnees.comptes;
        final debitrices = [for (final c in donnees.clientes) if (comptes.solde(c.id) > 0) c];
        final fideles = [for (final c in donnees.clientes) if (comptes.estFidele(c.id)) c];
        final aRecontacter = [for (final c in donnees.clientes) if (comptes.aRecontacter(c.id)) c];

        final texte = _recherche.text.trim().toLowerCase();
        final chiffres = texte.replaceAll(RegExp(r'\D'), '');
        final base = switch (_filtre) {
          FiltreClientes.toutes => donnees.clientes,
          FiltreClientes.meDoivent => debitrices,
          FiltreClientes.fideles => fideles,
          FiltreClientes.aRecontacter => aRecontacter,
        };
        final affichees = base
            .where((c) =>
                texte.isEmpty ||
                c.nom.toLowerCase().contains(texte) ||
                (chiffres.isNotEmpty && (c.telephone ?? '').contains(chiffres)))
            .toList();

        return SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.bissap,
            onRefresh: Synchro.instance.synchroniser,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('Mes clientes', style: AppText.ecran)),
                    IconButton.filled(
                      onPressed: _ajouter,
                      tooltip: 'Ajouter une cliente',
                      style: IconButton.styleFrom(backgroundColor: AppColors.encre),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _recherche,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Nom ou numéro'),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                _CarteResteAEncaisser(donnees: donnees, debitrices: debitrices),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (filtre, label, nombre) in [
                        (FiltreClientes.toutes, 'Toutes', donnees.clientes.length),
                        (FiltreClientes.meDoivent, 'Me doivent', debitrices.length),
                        (FiltreClientes.fideles, 'Fidèles', fideles.length),
                        (FiltreClientes.aRecontacter, 'À recontacter', aRecontacter.length),
                      ])
                        PuceFiltre(
                          label: nombre > 0 ? '$label · $nombre' : label,
                          active: _filtre == filtre,
                          onTap: () => setState(() => _filtre = filtre),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (Donnees.instance.charge && affichees.isEmpty)
                  EtatVide(
                    icone: Icons.people_outline,
                    texte: donnees.clientes.isEmpty
                        ? 'Aucune cliente pour l\'instant'
                        : (_filtre == FiltreClientes.meDoivent ? 'Personne ne te doit d\'argent' : 'Aucune cliente ici'),
                    action: donnees.clientes.isEmpty ? 'Ajouter ma première cliente' : null,
                    onAction: _ajouter,
                  )
                else if (affichees.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(color: AppColors.blanc, borderRadius: BorderRadius.circular(22)),
                    child: Column(
                      children: [
                        for (var i = 0; i < affichees.length; i++) ...[
                          if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.ligne),
                          LigneCliente(cliente: affichees[i], comptes: comptes),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Carte « Reste à encaisser » : total dû, clientes concernées, part encaissée sur le mois.
class _CarteResteAEncaisser extends StatelessWidget {
  const _CarteResteAEncaisser({required this.donnees, required this.debitrices});

  final Instantane donnees;
  final List<Cliente> debitrices;

  @override
  Widget build(BuildContext context) {
    final comptes = donnees.comptes;
    final du = debitrices.fold(0, (total, c) => total + comptes.solde(c.id));
    final n = comptes.maintenant;
    final encaisseMois = donnees.paiements
        .where((p) => p.payeLe.year == n.year && p.payeLe.month == n.month)
        .fold(0, (total, p) => total + p.montant);
    final part = encaisseMois + du == 0 ? 1.0 : encaisseMois / (encaisseMois + du);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.blanc, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 64,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: part,
                  strokeWidth: 7,
                  strokeCap: StrokeCap.round,
                  color: AppColors.feuille,
                  backgroundColor: AppColors.pimentDoux,
                ),
                Center(child: Text('${(part * 100).round()}%', style: AppText.etiquette)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reste à encaisser', style: AppText.petit),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(fcfa(du), style: AppText.montantM.copyWith(color: du > 0 ? AppColors.piment : AppColors.feuille)),
                ),
                Text(
                  debitrices.isEmpty
                      ? 'Tout le monde est à jour'
                      : '${debitrices.length} cliente${debitrices.length > 1 ? 's' : ''} concernée${debitrices.length > 1 ? 's' : ''}',
                  style: AppText.petit,
                ),
              ],
            ),
          ),
          if (debitrices.isNotEmpty)
            FilledButton(
              onPressed: () => ouvrirRelances(context),
              style: FilledButton.styleFrom(backgroundColor: AppColors.piment, padding: const EdgeInsets.symmetric(horizontal: 16)),
              child: const Text('Relancer'),
            ),
        ],
      ),
    );
  }
}

/// Une ligne du carnet : avatar, nom, badge « Fidèle », commandes, solde à droite.
class LigneCliente extends StatelessWidget {
  const LigneCliente({super.key, required this.cliente, required this.comptes});

  final Cliente cliente;
  final Comptes comptes;

  @override
  Widget build(BuildContext context) {
    final commandes = comptes.commandesDe(cliente.id);
    final solde = comptes.solde(cliente.id);
    final aRecontacter = comptes.aRecontacter(cliente.id);
    final sousTitre = commandes.isEmpty
        ? 'Aucune commande'
        : aRecontacter
            ? 'pas vue depuis ${_depuis(commandes.last.createdAt, comptes.maintenant)}'
            : '${commandes.length} commande${commandes.length > 1 ? 's' : ''} · dernière ${jourRelatif(commandes.last.createdAt)}';

    final (droite, couleur) = solde > 0
        ? ('−${milliers(solde)}', AppColors.piment)
        : aRecontacter
            ? ('Relancer', AppColors.bissap)
            : ('À jour', AppColors.feuille);

    return InkWell(
      onTap: () => ouvrirFicheCliente(context, cliente.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Avatar(nom: cliente.nom),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(cliente.nom, style: AppText.fort, overflow: TextOverflow.ellipsis)),
                      if (comptes.estFidele(cliente.id)) ...[
                        const SizedBox(width: 6),
                        const Pastille(texte: 'Fidèle', fond: AppColors.mangueDoux, couleur: AppColors.mangueTexte, point: false),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(sousTitre, style: AppText.petit, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(droite, style: AppText.montantS.copyWith(color: couleur, fontSize: droite.startsWith('−') ? 17 : 14)),
          ],
        ),
      ),
    );
  }

  static String _depuis(DateTime date, DateTime maintenant) {
    final semaines = maintenant.difference(date).inDays ~/ 7;
    return semaines >= 2 ? '$semaines semaines' : '${maintenant.difference(date).inDays} jours';
  }
}

/// « Relancer » : liste des clientes qui doivent, un bouton WhatsApp par ligne
/// (WhatsApp n'autorise pas l'envoi groupé automatique).
Future<void> ouvrirRelances(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: AppColors.creme,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.8,
      child: ListenableBuilder(
        listenable: Donnees.instance,
        builder: (context, _) {
          final donnees = Donnees.instance.actuel;
          final comptes = donnees.comptes;
          final debitrices = [for (final c in donnees.clientes) if (comptes.solde(c.id) > 0) c]
            ..sort((a, b) => comptes.solde(b.id).compareTo(comptes.solde(a.id)));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              const Text('Relancer', style: AppText.ecran),
              const SizedBox(height: 4),
              Text('Un message WhatsApp prérempli par cliente.', style: AppText.petit),
              const SizedBox(height: 12),
              for (final c in debitrices) BoutonRelance(cliente: c, donnees: donnees),
            ],
          );
        },
      ),
    ),
  );
}

/// Ligne d'une cliente qui doit, avec le bouton WhatsApp vert.
class BoutonRelance extends StatelessWidget {
  const BoutonRelance({super.key, required this.cliente, required this.donnees});

  final Cliente cliente;
  final Instantane donnees;

  @override
  Widget build(BuildContext context) {
    final comptes = donnees.comptes;
    final depuis = comptes.detteDepuis(cliente.id);
    final relances = donnees.relancesDe(cliente.id).length;
    final sousTitre = [
      if (depuis != null) 'depuis ${jourRelatif(depuis)}',
      if (relances > 0) '$relances relance${relances > 1 ? 's' : ''}',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Avatar(nom: cliente.nom),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: () => ouvrirFicheCliente(context, cliente.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cliente.nom, style: AppText.fort, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (sousTitre.isNotEmpty)
                    Text(sousTitre, style: AppText.petit, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ),
          Text(fcfa(comptes.solde(cliente.id)), style: AppText.montantS.copyWith(color: AppColors.pimentTexte)),
          const SizedBox(width: 10),
          IconButton.filled(
            onPressed: cliente.telephone == null
                ? null
                : () => ClientesDepot.instance.relancer(cliente, montant: comptes.solde(cliente.id), depuis: depuis),
            tooltip: cliente.telephone == null ? 'Pas de numéro' : 'Relancer sur WhatsApp',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.feuilleDoux,
              foregroundColor: AppColors.feuille,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.chat_bubble_outline_rounded),
          ),
        ],
      ),
    );
  }
}
