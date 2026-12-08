import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/donnees.dart';
import '../../shared/format.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../../shared/widgets/champ_montant.dart';
import '../../shared/widgets/elements.dart';
import '../catalogue/catalogue_depot.dart';
import '../catalogue/vignette_produit.dart';
import '../clientes/choisir_cliente.dart';
import 'commandes_depot.dart';

/// Écran 6.3 — nouvelle commande ou modification. Objectif : moins de 30 secondes.
class CommandeFormPage extends StatefulWidget {
  const CommandeFormPage({super.key, this.commande, this.cliente});

  final Commande? commande;
  final Cliente? cliente;

  @override
  State<CommandeFormPage> createState() => _CommandeFormPageState();
}

class _CommandeFormPageState extends State<CommandeFormPage> {
  final _flux = CatalogueDepot.instance.produits();
  final _articles = <Article>[];
  final _adresse = TextEditingController();
  final _frais = TextEditingController();
  final _note = TextEditingController();
  final _montantPaye = TextEditingController();
  late ChoixCliente? _cliente = widget.cliente == null ? null : ChoixCliente(widget.cliente);
  String _remise = 'retrait';
  String _paiement = 'plus_tard';
  String _moyen = 'cash';
  bool _montantModifie = false;
  bool _enregistrement = false;

  bool get _modification => widget.commande != null;

  @override
  void initState() {
    super.initState();
    final c = widget.commande;
    if (c == null) return;
    final donnees = Donnees.instance.actuel;
    _cliente = ChoixCliente(donnees.cliente(c.clienteId));
    _remise = c.remise;
    _paiement = c.paiementPrevu == 'deja_paye' ? 'plus_tard' : c.paiementPrevu;
    _adresse.text = c.adresse ?? '';
    _frais.text = c.fraisLivraison > 0 ? ChampMontant.texte(c.fraisLivraison) : '';
    _note.text = c.note ?? '';
    // Les prix déjà copiés sont gardés, même si le catalogue a changé.
    _articles.addAll([
      for (final l in donnees.lignesDe(c.id))
        Article(produitId: l.produitId, nom: l.nomProduit, prix: l.prixUnitaire, quantite: l.quantite),
    ]);
  }

  @override
  void dispose() {
    for (final c in [_adresse, _frais, _note, _montantPaye]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _fraisLivraison => _remise == 'livraison' ? (ChampMontant.valeur(_frais) ?? 0) : 0;
  int get _total => CommandesDepot.total(_articles, _fraisLivraison);
  int get _nombreArticles => _articles.fold(0, (n, a) => n + a.quantite);

  Article? _article(Produit p) => _articles.where((a) => a.produitId == p.id).firstOrNull;

  void _changer(Produit p, int delta) {
    setState(() {
      final a = _article(p);
      if (a == null) {
        if (delta > 0) _articles.add(Article(produitId: p.id, nom: p.nom, prix: p.prix));
      } else {
        a.quantite += delta;
        if (a.quantite <= 0) _articles.remove(a);
      }
      _majMontantPaye();
    });
  }

  /// « Déjà payé » : montant = total par défaut, tant que la vendeuse ne l'a pas changé.
  void _majMontantPaye() {
    if (!_montantModifie) _montantPaye.text = ChampMontant.texte(_total);
  }

  Future<void> _choisirCliente() async {
    final choix = await choisirCliente(context, sansNomPossible: true);
    if (choix != null) setState(() => _cliente = choix);
  }

  Future<void> _articleLibre() async {
    final nom = TextEditingController();
    final prix = TextEditingController();
    final ajoute = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Article libre'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nom,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Nom'),
              inputFormatters: [LengthLimitingTextInputFormatter(60)],
            ),
            const SizedBox(height: 10),
            ChampMontant(controller: prix, hint: 'Prix'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ajouter')),
        ],
      ),
    );
    final valeur = ChampMontant.valeur(prix);
    if (ajoute == true && nom.text.trim().isNotEmpty && valeur != null) {
      setState(() {
        _articles.add(Article(nom: nom.text.trim(), prix: valeur));
        _majMontantPaye();
      });
    }
    nom.dispose();
    prix.dispose();
  }

  Future<void> _enregistrer() async {
    setState(() => _enregistrement = true);
    final depot = CommandesDepot.instance;
    final adresse = _remise == 'livraison' && _adresse.text.trim().isNotEmpty ? _adresse.text.trim() : null;
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final dejaPaye = _paiement == 'deja_paye';

    if (_modification) {
      await depot.modifier(
        widget.commande!,
        clienteId: _cliente?.cliente?.id,
        articles: _articles,
        remise: _remise,
        adresse: adresse,
        frais: _fraisLivraison,
        paiementPrevu: _paiement,
        note: note,
      );
    } else {
      await depot.creer(
        clienteId: _cliente?.cliente?.id,
        articles: _articles,
        remise: _remise,
        adresse: adresse,
        frais: _fraisLivraison,
        paiementPrevu: _paiement,
        paiement: dejaPaye ? PaiementImmediat(moyen: _moyen, montant: ChampMontant.valeur(_montantPaye) ?? _total) : null,
        note: note,
      );
    }
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_modification ? 'Commande modifiée' : 'Commande enregistrée')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pret = _articles.isNotEmpty && _cliente != null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.creme,
        surfaceTintColor: Colors.transparent,
        title: Text(_modification ? 'Modifier la commande' : 'Nouvelle commande', style: AppText.section),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const _Etape(numero: 1, titre: 'Cliente'),
          Material(
            color: AppColors.blanc,
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: _cliente?.cliente == null
                  ? Icon(_cliente == null ? Icons.person_search_rounded : Icons.storefront_rounded, color: AppColors.bissap)
                  : Avatar(nom: _cliente!.cliente!.nom, taille: 36),
              title: Text(
                _cliente == null ? 'Choisir la cliente' : (_cliente!.cliente?.nom ?? 'Sans nom'),
                style: AppText.fort.copyWith(color: _cliente == null ? AppColors.bissap : null),
              ),
              trailing: const Icon(Icons.expand_more_rounded),
              onTap: _choisirCliente,
            ),
          ),
          _Etape(numero: 2, titre: 'Articles', detail: _nombreArticles > 0 ? '$_nombreArticles' : null),
          StreamBuilder<List<Produit>>(
            stream: _flux,
            builder: (context, instantane) {
              final disponibles = [for (final p in instantane.data ?? const <Produit>[]) if (p.disponible) p];
              return Column(
                children: [
                  for (final p in disponibles) _LigneProduit(produit: p, quantite: _article(p)?.quantite ?? 0, onChanger: (d) => _changer(p, d)),
                  for (final a in _articles.where((a) => a.produitId == null || !disponibles.any((p) => p.id == a.produitId)))
                    _LigneArticleLibre(
                      article: a,
                      onChanger: (d) => setState(() {
                        a.quantite += d;
                        if (a.quantite <= 0) _articles.remove(a);
                        _majMontantPaye();
                      }),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _articleLibre,
                      icon: const Icon(Icons.add_rounded, color: AppColors.bissap),
                      label: Text('Article libre', style: AppText.bouton.copyWith(color: AppColors.bissap)),
                    ),
                  ),
                ],
              );
            },
          ),
          const _Etape(numero: 3, titre: 'Remise'),
          Wrap(
            children: [
              for (final MapEntry(key: cle, value: label) in libellesRemise.entries)
                PuceFiltre(label: label, active: _remise == cle, onTap: () => setState(() {
                  _remise = cle;
                  _majMontantPaye();
                })),
            ],
          ),
          if (_remise == 'livraison') ...[
            const SizedBox(height: 10),
            TextField(
              controller: _adresse,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Quartier ou adresse (ex. Tokoin)'),
            ),
            const SizedBox(height: 10),
            ChampMontant(controller: _frais, hint: 'Frais de livraison (facultatif)', onChanged: (_) => setState(_majMontantPaye)),
          ],
          if (!_modification || widget.commande!.paiementPrevu != 'deja_paye') ...[
            const _Etape(numero: 4, titre: 'Paiement'),
            Wrap(
              children: [
                for (final (cle, label) in [
                  if (!_modification) ('deja_paye', 'Déjà payé'),
                  ('plus_tard', 'Paiera plus tard'),
                  ('cash_livraison', 'Cash à la livraison'),
                ])
                  PuceFiltre(label: label, active: _paiement == cle, onTap: () => setState(() {
                    _paiement = cle;
                    _majMontantPaye();
                  })),
              ],
            ),
            if (_paiement == 'deja_paye') ...[
              const SizedBox(height: 10),
              Wrap(
                children: [
                  for (final MapEntry(key: cle, value: label) in moyensPaiement.entries)
                    PuceFiltre(label: label, active: _moyen == cle, onTap: () => setState(() => _moyen = cle)),
                ],
              ),
              const SizedBox(height: 10),
              ChampMontant(controller: _montantPaye, onChanged: (_) => _montantModifie = true),
            ],
          ],
          const _Etape(numero: 5, titre: 'Note'),
          TextField(
            controller: _note,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Ex. sans sucre'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: BoutonPrincipal(
            label: 'Enregistrer · ${fcfa(_total)}',
            onPressed: pret ? _enregistrer : null,
            chargement: _enregistrement,
          ),
        ),
      ),
    );
  }
}

class _Etape extends StatelessWidget {
  const _Etape({required this.numero, required this.titre, this.detail});

  final int numero;
  final String titre;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: AppColors.bissap,
            child: Text('$numero', style: AppText.etiquette.copyWith(color: AppColors.blanc, fontSize: 11)),
          ),
          const SizedBox(width: 8),
          Text(titre, style: AppText.fort),
          if (detail != null) ...[
            const SizedBox(width: 6),
            Pastille(texte: detail!, fond: AppColors.bissapDoux, couleur: AppColors.bissap, point: false),
          ],
        ],
      ),
    );
  }
}

/// Produit du catalogue avec les boutons − et +.
class _LigneProduit extends StatelessWidget {
  const _LigneProduit({required this.produit, required this.quantite, required this.onChanger});

  final Produit produit;
  final int quantite;
  final ValueChanged<int> onChanger;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: quantite > 0 ? AppColors.bissap : Colors.transparent, width: 1.5),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(dimension: 44, child: VignetteProduit(categorie: produit.categorie, photo: produit.photoPath, taille: 22)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(produit.nom, style: AppText.fort, overflow: TextOverflow.ellipsis),
                Text(fcfa(produit.prix), style: AppText.petit.copyWith(color: AppColors.bissap, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Quantite(quantite: quantite, onChanger: onChanger),
        ],
      ),
    );
  }
}

class _LigneArticleLibre extends StatelessWidget {
  const _LigneArticleLibre({required this.article, required this.onChanger});

  final Article article;
  final ValueChanged<int> onChanger;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bissap, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(article.nom, style: AppText.fort),
                Text(fcfa(article.prix), style: AppText.petit.copyWith(color: AppColors.bissap, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Quantite(quantite: article.quantite, onChanger: onChanger),
        ],
      ),
    );
  }
}

/// Sélecteur − / quantité / + (comme dans le menu public).
class Quantite extends StatelessWidget {
  const Quantite({super.key, required this.quantite, required this.onChanger});

  final int quantite;
  final ValueChanged<int> onChanger;

  @override
  Widget build(BuildContext context) {
    final plus = IconButton.filled(
      onPressed: () => onChanger(1),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.bissap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: const Icon(Icons.add_rounded),
    );
    if (quantite == 0) return plus;
    return Container(
      decoration: BoxDecoration(color: AppColors.creme, borderRadius: BorderRadius.circular(14)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(onPressed: () => onChanger(-1), icon: const Icon(Icons.remove_rounded)),
          Text('$quantite', style: AppText.montantS),
          const SizedBox(width: 4),
          plus,
        ],
      ),
    );
  }
}
