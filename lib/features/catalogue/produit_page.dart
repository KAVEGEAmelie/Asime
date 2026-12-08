import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/photos.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../../shared/widgets/champ_montant.dart';
import '../abonnement/limites.dart';
import '../connexion/connexion.dart';
import 'catalogue_depot.dart';
import 'choisir_photo.dart';
import 'vignette_produit.dart';

/// Écran 7.3 — ajouter ou modifier un produit.
/// Renvoie le produit supprimé, pour proposer « Annuler ».
class ProduitPage extends StatefulWidget {
  const ProduitPage({super.key, this.produit, required this.categories});

  final Produit? produit;
  final List<String> categories;

  @override
  State<ProduitPage> createState() => _ProduitPageState();
}

class _ProduitPageState extends State<ProduitPage> {
  late final _nom = TextEditingController(text: widget.produit?.nom);
  late final _prix = TextEditingController(text: ChampMontant.texte(widget.produit?.prix));
  late final _description = TextEditingController(text: widget.produit?.description);
  final _nouvelleCategorie = TextEditingController();
  late final _categories = [...widget.categories];
  late String? _categorie = widget.produit?.categorie;
  late bool _disponible = widget.produit?.disponible ?? true;
  late String? _photo = widget.produit?.photoPath;
  Uint8List? _nouvellePhoto;
  int _ajoutes = 0;

  bool get _modification => widget.produit != null;
  bool get _pret => _nom.text.trim().isNotEmpty && ChampMontant.valeur(_prix) != null;

  @override
  void dispose() {
    for (final c in [_nom, _prix, _description, _nouvelleCategorie]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _texte(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _changerPhoto() async {
    final choix = await choisirPhoto(context, retirable: _photo != null || _nouvellePhoto != null);
    if (choix == null || !mounted) return;
    setState(() {
      switch (choix) {
        case PhotoChoisie(:final webp):
          _nouvellePhoto = webp;
        case PhotoRetiree():
          _nouvellePhoto = null;
          _photo = null;
      }
    });
  }

  Future<void> _enregistrer({required bool unAutre}) async {
    if (!_modification && !await Limites.produitPossible(context)) return;
    final depot = CatalogueDepot.instance;
    final nouvelle = _nouvellePhoto;
    if (nouvelle != null) {
      _photo = await Photos.instance.enregistrer(nouvelle, boutiqueId: Connexion.instance.boutiqueId);
      _nouvellePhoto = null;
    }
    if (_modification) {
      await depot.modifier(
        widget.produit!.id,
        ProduitsCompanion(
          nom: Value(_nom.text.trim()),
          prix: Value(ChampMontant.valeur(_prix)!),
          description: Value(_texte(_description)),
          categorie: Value(_categorie),
          photoPath: Value(_photo),
          disponible: Value(_disponible),
        ),
      );
    } else {
      await depot.ajouter(
        nom: _nom.text.trim(),
        prix: ChampMontant.valeur(_prix)!,
        description: _texte(_description),
        categorie: _categorie,
        photoPath: _photo,
        disponible: _disponible,
      );
    }
    if (!mounted) return;
    if (!unAutre) return Navigator.pop(context);

    // Saisie rapide de tout un catalogue : on garde la catégorie.
    setState(() {
      _ajoutes++;
      _nom.clear();
      _prix.clear();
      _description.clear();
      _disponible = true;
      _photo = null;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Produit enregistré ($_ajoutes)'), duration: const Duration(seconds: 2)));
  }

  Future<void> _supprimer() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce produit ?'),
        content: const Text('Il disparaît du catalogue et du menu. Les anciennes commandes gardent son nom et son prix.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Garder')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: AppColors.piment)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await CatalogueDepot.instance.supprimer(widget.produit!);
    if (mounted) Navigator.pop(context, widget.produit);
  }

  void _creerCategorie() {
    final nom = _nouvelleCategorie.text.trim();
    if (nom.isEmpty) return;
    Navigator.pop(context);
    setState(() {
      if (!_categories.contains(nom)) _categories.add(nom);
      _categorie = nom;
    });
    _nouvelleCategorie.clear();
  }

  void _demanderCategorie() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle catégorie'),
        content: TextField(
          controller: _nouvelleCategorie,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Ex. Crêpes, Jus, Savons'),
          inputFormatters: [LengthLimitingTextInputFormatter(30)],
          onSubmitted: (_) => _creerCategorie(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          TextButton(onPressed: _creerCategorie, child: const Text('Créer')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.creme,
        surfaceTintColor: Colors.transparent,
        title: Text(_modification ? 'Modifier le produit' : 'Nouveau produit', style: AppText.section),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const SizedBox(height: 8),
          Center(child: _CasePhoto(photo: _photo, nouvelle: _nouvellePhoto, categorie: _categorie, onTap: _changerPhoto)),
          const _Etiquette('Nom *'),
          TextField(
            controller: _nom,
            autofocus: !_modification,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Crêpe chocolat'),
            inputFormatters: [LengthLimitingTextInputFormatter(60)],
            onChanged: (_) => setState(() {}),
          ),
          const _Etiquette('Prix *'),
          ChampMontant(controller: _prix, onChanged: (_) => setState(() {})),
          const _Etiquette('Description'),
          TextField(
            controller: _description,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 140,
            decoration: const InputDecoration(hintText: 'Nutella maison'),
          ),
          const _Etiquette('Catégorie'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in _categories)
                ChoiceChip(
                  label: Text(c),
                  selected: _categorie == c,
                  showCheckmark: false,
                  selectedColor: AppColors.bissap,
                  backgroundColor: AppColors.blanc,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  labelStyle: AppText.bouton.copyWith(color: _categorie == c ? AppColors.blanc : AppColors.encre),
                  onSelected: (choisie) => setState(() => _categorie = choisie ? c : null),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 18, color: AppColors.bissap),
                label: Text('Nouvelle', style: AppText.bouton.copyWith(color: AppColors.bissap)),
                backgroundColor: AppColors.blanc,
                side: const BorderSide(color: AppColors.bissapDoux),
                shape: const StadiumBorder(),
                onPressed: _demanderCategorie,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Material(
            color: AppColors.blanc,
            borderRadius: BorderRadius.circular(16),
            child: SwitchListTile(
              value: _disponible,
              activeTrackColor: AppColors.feuille,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Disponible', style: AppText.fort),
              subtitle: Text(_disponible ? 'Visible et commandable dans le menu' : 'Épuisé : grisé dans le menu',
                  style: AppText.petit),
              onChanged: (v) => setState(() => _disponible = v),
            ),
          ),
          const SizedBox(height: 28),
          BoutonPrincipal(label: 'Enregistrer', onPressed: _pret ? () => _enregistrer(unAutre: false) : null),
          if (!_modification) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: _pret ? () => _enregistrer(unAutre: true) : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.bissap,
                  side: const BorderSide(color: AppColors.bissap, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  textStyle: AppText.bouton,
                ),
                child: const Text('Enregistrer et ajouter un autre'),
              ),
            ),
          ],
          if (_modification) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _supprimer,
              icon: const Icon(Icons.delete_outline, color: AppColors.piment),
              label: Text('Supprimer le produit', style: AppText.bouton.copyWith(color: AppColors.piment)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Grande case carrée : la photo du produit, ou une invitation à en ajouter une.
class _CasePhoto extends StatelessWidget {
  const _CasePhoto({required this.photo, required this.nouvelle, required this.categorie, required this.onTap});

  final String? photo;
  final Uint8List? nouvelle;
  final String? categorie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final aUnePhoto = photo != null || nouvelle != null;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox.square(
        dimension: 150,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: nouvelle != null
                    ? Image.memory(nouvelle!, fit: BoxFit.cover)
                    : photo != null
                        ? VignetteProduit(categorie: categorie, photo: photo)
                        : Container(
                            color: AppColors.blanc,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add_a_photo_outlined, size: 34, color: AppColors.bissap),
                                const SizedBox(height: 8),
                                Text('Ajouter une photo', style: AppText.petit.copyWith(color: AppColors.bissap)),
                              ],
                            ),
                          ),
              ),
            ),
            if (aUnePhoto)
              Positioned(
                right: -6,
                bottom: -6,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.bissap,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.creme, width: 3),
                  ),
                  child: const Icon(Icons.edit_rounded, size: 18, color: AppColors.blanc),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Etiquette extends StatelessWidget {
  const _Etiquette(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(texte, style: AppText.fort),
      );
}
