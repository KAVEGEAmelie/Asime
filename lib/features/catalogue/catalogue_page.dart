import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/liens.dart';
import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/synchro.dart';
import '../../shared/format.dart';
import '../../shared/widgets/elements.dart';
import '../connexion/connexion.dart';
import 'catalogue_depot.dart';
import 'partage_menu.dart';
import 'produit_page.dart';
import 'vignette_produit.dart';

/// Écran 7 — catalogue et lien du menu.
class CataloguePage extends StatefulWidget {
  const CataloguePage({super.key});

  @override
  State<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends State<CataloguePage> {
  final _flux = CatalogueDepot.instance.produits();
  String? _filtre;
  bool _reorganiser = false;

  static List<String> _categories(List<Produit> produits) => {
        for (final p in produits)
          if (p.categorie != null) p.categorie!
      }.toList()
        ..sort();

  Future<void> _ouvrirProduit(List<Produit> produits, [Produit? produit]) async {
    final supprime = await Navigator.of(context, rootNavigator: true).push<Produit>(
      MaterialPageRoute(builder: (_) => ProduitPage(produit: produit, categories: _categories(produits))),
    );
    if (supprime == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('« ${supprime.nom} » supprimé'),
      duration: const Duration(seconds: 5),
      action: SnackBarAction(label: 'Annuler', onPressed: () => CatalogueDepot.instance.restaurer(supprime)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Produit>>(
      stream: _flux,
      builder: (context, instantane) {
        final produits = instantane.data ?? const [];
        if (_reorganiser) {
          return _Reorganisation(produits: produits, onFini: () => setState(() => _reorganiser = false));
        }

        final categories = _categories(produits);
        if (_filtre != null && !categories.contains(_filtre)) _filtre = null;
        final affiches = _filtre == null ? produits : produits.where((p) => p.categorie == _filtre).toList();

        return SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.bissap,
            onRefresh: Synchro.instance.synchroniser,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  sliver: SliverList.list(children: [
                    Row(
                      children: [
                        const Expanded(child: Text('Mon catalogue', style: AppText.ecran)),
                        FilledButton(
                          onPressed: () => _ouvrirProduit(produits),
                          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16)),
                          child: const Text('+ Produit'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const _CarteLien(),
                    const SizedBox(height: 16),
                    if (produits.isNotEmpty)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            PuceFiltre(
                              label: 'Tout · ${produits.length}',
                              active: _filtre == null,
                              onTap: () => setState(() => _filtre = null),
                            ),
                            for (final c in categories)
                              PuceFiltre(label: c, active: _filtre == c, onTap: () => setState(() => _filtre = c)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 14),
                  ]),
                ),
                if (instantane.hasData && produits.isEmpty)
                  SliverToBoxAdapter(child: _EtatVide(onAjouter: () => _ouvrirProduit(produits)))
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.86,
                      ),
                      itemCount: affiches.length,
                      itemBuilder: (context, i) => _CarteProduit(
                        produit: affiches[i],
                        onTap: () => _ouvrirProduit(produits, affiches[i]),
                        onAppuiLong: () => setState(() => _reorganiser = true),
                      ),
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

/// Carte 7.1 « Ton lien de menu ».
class _CarteLien extends StatelessWidget {
  const _CarteLien();

  @override
  Widget build(BuildContext context) {
    // Se redessine quand le lien change dans le Profil.
    return ListenableBuilder(listenable: Connexion.instance, builder: (context, _) => _contenu(context));
  }

  Widget _contenu(BuildContext context) {
    final slug = Connexion.instance.boutique!['slug'] as String;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.encre, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => launchUrl(Liens.menu(slug), mode: LaunchMode.externalApplication),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ton lien de menu', style: AppText.petit.copyWith(color: AppColors.grisClair)),
                      const SizedBox(height: 2),
                      Text(
                        Liens.menuAffiche(slug),
                        style: AppText.montantS.copyWith(color: AppColors.blanc, fontSize: 19),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () => copierLienMenu(context),
                tooltip: 'Copier',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.blanc.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.copy_rounded, color: AppColors.blanc, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: () => ouvrirPartageMenu(context),
              style: FilledButton.styleFrom(backgroundColor: AppColors.mangue, foregroundColor: AppColors.encre),
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
              label: const Text('Partager sur WhatsApp'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarteProduit extends StatelessWidget {
  const _CarteProduit({required this.produit, required this.onTap, required this.onAppuiLong});

  final Produit produit;
  final VoidCallback onTap;
  final VoidCallback onAppuiLong;

  @override
  Widget build(BuildContext context) {
    final epuise = !produit.disponible;
    return Material(
      color: AppColors.blanc,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        onLongPress: onAppuiLong,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      VignetteProduit(categorie: produit.categorie, photo: produit.photoPath, grise: epuise),
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: _Pastille(
                          texte: epuise ? 'Épuisé' : fcfa(produit.prix),
                          fond: epuise ? AppColors.encre : AppColors.blanc,
                          couleur: epuise ? AppColors.blanc : AppColors.bissap,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  // Deux lignes : « Robe pa… » ne permettait pas de reconnaître le produit.
                  Expanded(
                    child: Text(
                      produit.nom,
                      style: AppText.fort.copyWith(fontSize: 14, height: 1.2, color: epuise ? AppColors.gris : null),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Interrupteur réduit pour de vrai (Transform.scale gardait toute sa largeur).
                  SizedBox(
                    width: 42,
                    height: 26,
                    child: FittedBox(
                      child: Switch(
                        value: produit.disponible,
                        activeTrackColor: AppColors.feuille,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (v) => CatalogueDepot.instance.changerDisponible(produit, v),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pastille extends StatelessWidget {
  const _Pastille({required this.texte, required this.fond, required this.couleur});

  final String texte;
  final Color fond;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(20)),
        child: Text(texte, style: AppText.etiquette.copyWith(color: couleur)),
      );
}

class _EtatVide extends StatelessWidget {
  const _EtatVide({required this.onAjouter});
  final VoidCallback onAjouter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      child: Column(
        children: [
          const Icon(Icons.grid_view_rounded, size: 48, color: AppColors.grisClair),
          const SizedBox(height: 12),
          const Text('Ton catalogue est vide', style: AppText.section),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onAjouter,
            style: FilledButton.styleFrom(backgroundColor: AppColors.bissap),
            child: const Text('Ajouter mon premier produit'),
          ),
        ],
      ),
    );
  }
}

/// Mode réorganisation (appui long) : glisser pour changer l'ordre du menu.
class _Reorganisation extends StatefulWidget {
  const _Reorganisation({required this.produits, required this.onFini});

  final List<Produit> produits;
  final VoidCallback onFini;

  @override
  State<_Reorganisation> createState() => _ReorganisationState();
}

class _ReorganisationState extends State<_Reorganisation> {
  late final _ordre = [...widget.produits];

  Future<void> _terminer() async {
    await CatalogueDepot.instance.reordonner(_ordre);
    widget.onFini();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (aQuitte, _) {
        if (!aQuitte) _terminer();
      },
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
              child: Row(
                children: [
                  const Expanded(child: Text('Changer l\'ordre', style: AppText.ecran)),
                  FilledButton(
                    onPressed: _terminer,
                    style: FilledButton.styleFrom(backgroundColor: AppColors.bissap),
                    child: const Text('Terminé'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Glisse les produits. Ton menu suivra cet ordre.', style: AppText.petit),
            ),
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                itemCount: _ordre.length,
                onReorderItem: (de, vers) => setState(() => _ordre.insert(vers, _ordre.removeAt(de))),
                itemBuilder: (context, i) {
                  final p = _ordre[i];
                  return Padding(
                    key: ValueKey(p.id),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: AppColors.blanc,
                      borderRadius: BorderRadius.circular(16),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox.square(
                            dimension: 44,
                            child: VignetteProduit(
                                categorie: p.categorie, photo: p.photoPath, taille: 22, grise: !p.disponible),
                          ),
                        ),
                        title: Text(p.nom, style: AppText.fort),
                        subtitle: Text(fcfa(p.prix), style: AppText.petit),
                        trailing: const Icon(Icons.drag_handle_rounded, color: AppColors.gris),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
