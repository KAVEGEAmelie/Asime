import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/calculs.dart';
import '../../data/donnees.dart';
import '../../data/synchro.dart';
import '../../shared/format.dart';
import '../../shared/widgets/elements.dart';
import '../catalogue/partage_menu.dart';
import '../catalogue/produit_page.dart';
import '../clientes/clientes_page.dart';
import '../clientes/encaisser.dart';
import '../commandes/commande_detail_page.dart';
import '../connexion/connexion.dart';
import '../commandes/import_menu.dart';
import '../notifications/notifications.dart';
import '../profil/logo_boutique.dart';
import '../visite/visite_guidee.dart';
import '../profil/profil_page.dart';

/// Écran 5 — Accueil : « combien j'ai gagné aujourd'hui » et « qui dois-je relancer ».
class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  @override
  void initState() {
    super.initState();
    // Première ouverture : visite guidée de l'appli.
    WidgetsBinding.instance.addPostFrameCallback((_) => visiteSiPremiereFois(context));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Donnees.instance,
      builder: (context, _) {
        final donnees = Donnees.instance.actuel;
        final demarrage = Donnees.instance.charge && (donnees.produits.isEmpty || donnees.commandes.isEmpty);

        return SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.bissap,
            onRefresh: Synchro.instance.synchroniser,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
              children: [
                const _EnTete(),
                const SizedBox(height: 18),
                KeyedSubtree(
                  key: CiblesVisite.carte,
                  child: demarrage ? _Demarrage(donnees: donnees) : _CarteCaisse(comptes: donnees.comptes),
                ),
                const SizedBox(height: 16),
                _ActionsRapides(key: CiblesVisite.actions),
                const SizedBox(height: 22),
                _EllesTeDoivent(donnees: donnees),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EnTete extends StatelessWidget {
  const _EnTete();

  @override
  Widget build(BuildContext context) {
    // Se redessine quand le profil change (prénom, logo).
    return ListenableBuilder(listenable: Connexion.instance, builder: (context, _) => _contenu(context));
  }

  Widget _contenu(BuildContext context) {
    final prenomVendeuse = Connexion.instance.boutique?['prenom'] as String?;
    return Row(
      children: [
        GestureDetector(
          key: CiblesVisite.profil,
          onTap: () => ouvrirProfil(context),
          child: const LogoBoutique(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(dateLongue(maintenant()), style: AppText.petit),
              Text(prenomVendeuse == null ? 'Bonjour' : 'Bonjour, $prenomVendeuse', style: AppText.ecran.copyWith(fontSize: 26)),
            ],
          ),
        ),
        const _Cloche(),
      ],
    );
  }
}

/// Carte « Caisse du jour » avec le graphique des 7 derniers jours (cahier §5.2).
class _CarteCaisse extends StatefulWidget {
  const _CarteCaisse({required this.comptes});
  final Comptes comptes;

  @override
  State<_CarteCaisse> createState() => _CarteCaisseState();
}

class _CarteCaisseState extends State<_CarteCaisse> {
  int? _barreChoisie;

  static const _initiales = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  /// « +18 % vs hier » ; au-delà du triple, « ×16 vs hier » se lit mieux.
  static String _evolution(int pourcent) =>
      pourcent >= 200 ? '×${(1 + pourcent / 100).round()} vs hier' : '${pourcent >= 0 ? '+' : ''}$pourcent % vs hier';

  @override
  Widget build(BuildContext context) {
    final comptes = widget.comptes;
    final n = comptes.maintenant;
    final jours = [for (var i = 6; i >= 0; i--) n.subtract(Duration(days: i))];
    final caisses = [for (final j in jours) comptes.caisse(j)];
    final plusHaute = max(1, caisses.reduce(max));
    final ventes = comptes.ventes(n).length;
    final aEncaisser = comptes.aEncaisser(n).length;
    final evolution = comptes.evolutionVsHier();
    final choisie = _barreChoisie;

    return GestureDetector(
      onTap: () => _detailCaisse(context, comptes),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bissap,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: AppColors.bissap.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: _Cercles(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // La pastille d'évolution est en haut : le montant garde toute la largeur.
                Row(
                  children: [
                    Pastille(
                      texte: 'Caisse du jour',
                      fond: AppColors.blanc.withValues(alpha: 0.16),
                      couleur: AppColors.blanc,
                      point: false,
                    ),
                    const Spacer(),
                    if (evolution != null)
                      Pastille(
                        texte: _evolution(evolution),
                        fond: evolution >= 0 ? AppColors.mangue : AppColors.piment,
                        couleur: evolution >= 0 ? AppColors.encre : AppColors.blanc,
                        point: false,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(milliers(caisses.last), style: AppText.montantXL.copyWith(color: AppColors.blanc, fontSize: 44)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 8),
                      child: Text('FCFA', style: AppText.fort.copyWith(color: AppColors.blanc)),
                    ),
                  ],
                ),
                Text(
                  '$ventes vente${ventes > 1 ? 's' : ''} · $aEncaisser à encaisser',
                  style: AppText.corps.copyWith(color: AppColors.blanc.withValues(alpha: 0.85)),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 88,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _barreChoisie = choisie == i ? null : i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (choisie == i)
                                    FittedBox(
                                      child: Text(milliers(caisses[i]), style: AppText.etiquette.copyWith(color: AppColors.blanc)),
                                    ),
                                  const SizedBox(height: 2),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    height: 10 + 44 * caisses[i] / plusHaute,
                                    decoration: BoxDecoration(
                                      color: i == 6 ? AppColors.mangue : AppColors.blanc.withValues(alpha: choisie == i ? 0.6 : 0.3),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    i == 6 ? 'Auj.' : _initiales[jours[i].weekday - 1],
                                    style: AppText.etiquette.copyWith(
                                      color: AppColors.blanc.withValues(alpha: i == 6 ? 1 : 0.7),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Détail de la caisse : paiements du jour par moyen.
  void _detailCaisse(BuildContext context, Comptes comptes) {
    final n = comptes.maintenant;
    final paiements = [for (final p in comptes.paiements) if (Comptes.memeJour(p.payeLe, n)) p]
      ..sort((a, b) => b.payeLe.compareTo(a.payeLe));
    final donnees = Donnees.instance.actuel;
    Cliente? payeuse(Paiement p) =>
        donnees.cliente(p.clienteId ?? donnees.commandes.where((c) => c.id == p.commandeId).firstOrNull?.clienteId);
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.creme,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.75,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Text('Caisse du jour', style: AppText.ecran),
            Text(fcfa(comptes.caisse(n)), style: AppText.montantM.copyWith(color: AppColors.bissap)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(key: cle, value: label) in moyensPaiement.entries)
                  Pastille(
                    texte: '$label · ${fcfa(paiements.where((p) => p.moyen == cle).fold(0, (t, p) => t + p.montant))}',
                    fond: AppColors.blanc,
                    couleur: AppColors.encre,
                    point: false,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (paiements.isEmpty) const EtatVide(icone: Icons.payments_outlined, texte: 'Aucun paiement aujourd\'hui'),
            for (final p in paiements)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Avatar(nom: payeuse(p)?.nom ?? '?', taille: 38),
                title: Text(payeuse(p)?.nom ?? 'Sans nom', style: AppText.fort),
                subtitle: Text('${heure(p.payeLe)} · ${moyensPaiement[p.moyen]}', style: AppText.petit),
                trailing: Text('+${milliers(p.montant)}', style: AppText.montantS.copyWith(color: AppColors.feuille)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Cercles décoratifs de la carte (comme les ondes du logo).
class _Cercles extends CustomPainter {
  @override
  void paint(Canvas canvas, Size taille) {
    final pinceau = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = AppColors.blanc.withValues(alpha: 0.07);
    for (final (x, y) in [(0.78, 0.08), (0.98, 0.08), (0.88, 0.32)]) {
      for (final r in [14.0, 28.0]) {
        canvas.drawCircle(Offset(taille.width * x, taille.height * y), r, pinceau);
      }
    }
  }

  @override
  bool shouldRepaint(_Cercles ancien) => false;
}

class _ActionsRapides extends StatelessWidget {
  const _ActionsRapides({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Action(
          icone: Icons.add_rounded,
          fond: AppColors.encre,
          couleur: AppColors.blanc,
          label: 'Commande',
          onTap: () => nouvelleCommande(context),
        ),
        const SizedBox(width: 12),
        _Action(
          icone: Icons.share_outlined,
          fond: AppColors.feuilleDoux,
          couleur: AppColors.feuille,
          label: 'Partager',
          onTap: () => _partager(context),
        ),
        const SizedBox(width: 12),
        _Action(
          icone: Icons.credit_card_rounded,
          fond: AppColors.mangueDoux,
          couleur: AppColors.mangueTexte,
          label: 'Encaisser',
          onTap: () => ouvrirEncaisser(context),
        ),
      ],
    );
  }
}

/// Partage du menu, mémorisé pour cocher la liste de démarrage.
Future<void> _partager(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('menu_partage', true);
  if (context.mounted) await ouvrirPartageMenu(context);
}

class _Action extends StatelessWidget {
  const _Action({required this.icone, required this.fond, required this.couleur, required this.label, required this.onTap});

  final IconData icone;
  final Color fond;
  final Color couleur;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.blanc,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(14)),
                  child: Icon(icone, color: couleur),
                ),
                const SizedBox(height: 8),
                Text(label, style: AppText.fort.copyWith(fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cloche de l'Accueil (cahier §5.1) : ce qui demande une action, avec un point orange s'il y en a.
class _Cloche extends StatelessWidget {
  const _Cloche();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([Donnees.instance, Notifications.instance.paniers]),
      builder: (context, _) {
        final elements = _elements(context);
        return Stack(
          children: [
            IconButton(
              onPressed: () => _ouvrir(context),
              tooltip: elements.isEmpty ? 'Notifications' : 'Notifications : ${elements.length}',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.blanc,
                fixedSize: const Size(52, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.notifications_none_rounded, color: AppColors.encre),
            ),
            if (elements.isNotEmpty)
              const Positioned(
                right: 15,
                top: 13,
                child: IgnorePointer(
                  child: SizedBox.square(
                    dimension: 10,
                    child: DecoratedBox(decoration: BoxDecoration(color: AppColors.mangue, shape: BoxShape.circle)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// (icône, texte, action) de chaque élément à signaler.
  List<(IconData, String, void Function(BuildContext))> _elements(BuildContext context) {
    final paniers = Notifications.instance.paniers.value;
    final comptes = Donnees.instance.actuel.comptes;
    final anciennes = Donnees.instance.actuel.clientes.where((c) => comptes.detteAncienne(c.id)).length;
    final fin = Connexion.instance.abonnementConnu.fin;
    final finProche = fin != null && fin.difference(DateTime.now()).inDays < 3;
    return [
      if (paniers > 0)
        (
          Icons.shopping_basket_outlined,
          paniers == 1 ? '1 commande du menu à importer' : '$paniers commandes du menu à importer',
          ouvrirImportMenu,
        ),
      if (anciennes > 0)
        (
          Icons.campaign_outlined,
          texteDettesAnciennes(anciennes),
          (c) {
            ClientesPage.filtreDemande.value = FiltreClientes.meDoivent;
            c.go('/clientes');
          },
        ),
      if (finProche) (Icons.workspace_premium_outlined, 'Ton offre se termine le ${dateCourte(fin)}', ouvrirProfil),
    ];
  }

  void _ouvrir(BuildContext context) {
    final elements = _elements(context);
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.creme,
      showDragHandle: true,
      builder: (feuille) => SafeArea(
        child: elements.isEmpty
            ? const SizedBox(
                height: 200,
                child: EtatVide(icone: Icons.notifications_none_rounded, texte: 'Aucune notification pour l\'instant'),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(8, 0, 8, 12),
                      child: Text('Notifications', style: AppText.section),
                    ),
                    for (final (icone, texte, action) in elements)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: AppColors.blanc,
                          borderRadius: BorderRadius.circular(18),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            leading: Icon(icone, color: AppColors.bissap),
                            title: Text(texte, style: AppText.fort),
                            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.grisClair),
                            onTap: () {
                              Navigator.pop(feuille);
                              action(context);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Bloc « Elles te doivent » : les 3 plus gros soldes (cahier §5.4).
class _EllesTeDoivent extends StatelessWidget {
  const _EllesTeDoivent({required this.donnees});
  final Instantane donnees;

  @override
  Widget build(BuildContext context) {
    final comptes = donnees.comptes;
    final debitrices = [for (final c in donnees.clientes) if (comptes.solde(c.id) > 0) c]
      ..sort((a, b) {
        final parMontant = comptes.solde(b.id).compareTo(comptes.solde(a.id));
        if (parMontant != 0) return parMontant;
        return comptes.detteDepuis(a.id)!.compareTo(comptes.detteDepuis(b.id)!);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Elles te doivent', style: AppText.section)),
            if (debitrices.isNotEmpty)
              TextButton(
                onPressed: () {
                  ClientesPage.filtreDemande.value = FiltreClientes.meDoivent;
                  context.go('/clientes');
                },
                child: Text('Tout voir', style: AppText.bouton.copyWith(color: AppColors.bissap)),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: AppColors.blanc, borderRadius: BorderRadius.circular(22)),
          child: debitrices.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: AppColors.feuille),
                      const SizedBox(width: 10),
                      Text('Personne ne te doit d\'argent', style: AppText.fort.copyWith(color: AppColors.feuilleTexte)),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < min(3, debitrices.length); i++) ...[
                      if (i > 0) const Divider(height: 1, color: AppColors.ligne),
                      BoutonRelance(cliente: debitrices[i], donnees: donnees),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// Liste de démarrage d'une nouvelle boutique (cahier §5.5) : chaque ligne se coche toute seule.
class _Demarrage extends StatefulWidget {
  const _Demarrage({required this.donnees});
  final Instantane donnees;

  @override
  State<_Demarrage> createState() => _DemarrageState();
}

class _DemarrageState extends State<_Demarrage> {
  bool _menuPartage = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _menuPartage = p.getBool('menu_partage') ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final etapes = [
      (
        'Ajouter mon premier produit',
        widget.donnees.produits.isNotEmpty,
        () => Navigator.of(context, rootNavigator: true)
            .push(MaterialPageRoute(builder: (_) => const ProduitPage(categories: []))),
      ),
      (
        'Partager mon menu sur WhatsApp',
        _menuPartage,
        () async {
          await _partager(context);
          if (mounted) setState(() => _menuPartage = true);
        },
      ),
      ('Enregistrer ma première commande', widget.donnees.commandes.isNotEmpty, () => nouvelleCommande(context)),
    ];
    final faites = etapes.where((e) => e.$2).length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.bissap, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bienvenue sur Asime !', style: AppText.section.copyWith(color: AppColors.blanc)),
          const SizedBox(height: 4),
          Text('$faites sur 3 · pour bien démarrer', style: AppText.corps.copyWith(color: AppColors.blanc.withValues(alpha: 0.8))),
          const SizedBox(height: 14),
          for (final (texte, faite, action) in etapes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppColors.blanc.withValues(alpha: faite ? 0.1 : 0.16),
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  onTap: faite ? null : action,
                  leading: Icon(
                    faite ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: faite ? AppColors.mangue : AppColors.blanc,
                  ),
                  title: Text(
                    texte,
                    style: AppText.fort.copyWith(
                      color: AppColors.blanc,
                      decoration: faite ? TextDecoration.lineThrough : null,
                      decorationColor: AppColors.blanc,
                    ),
                  ),
                  trailing: faite ? null : const Icon(Icons.chevron_right_rounded, color: AppColors.blanc),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
