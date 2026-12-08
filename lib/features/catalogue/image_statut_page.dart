import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/liens.dart';
import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/donnees.dart';
import '../../shared/format.dart';
import '../connexion/connexion.dart';
import '../profil/logo_boutique.dart';
import 'vignette_produit.dart';

/// Capture un widget affiché (RepaintBoundary) en PNG, à la taille d'un écran de téléphone.
Future<File> capturerImage(GlobalKey cadre, String nom, {double nettete = 3}) async {
  final boite = cadre.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boite.toImage(pixelRatio: nettete);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  final fichier = File('${(await getTemporaryDirectory()).path}/$nom.png');
  await fichier.writeAsBytes(png!.buffer.asUint8List(), flush: true);
  return fichier;
}

/// Cahier §7.4 — « Mettre en statut WhatsApp » : une image du menu (nom, 6 produits
/// avec prix, lien) au format d'un statut, puis le partage vers WhatsApp.
class ImageStatutPage extends StatefulWidget {
  const ImageStatutPage({super.key});

  @override
  State<ImageStatutPage> createState() => _ImageStatutPageState();
}

class _ImageStatutPageState extends State<ImageStatutPage> {
  final _cadre = GlobalKey();
  bool _occupe = false;

  Future<void> _partager() async {
    setState(() => _occupe = true);
    try {
      final boutique = Connexion.instance.boutique!;
      final fichier = await capturerImage(_cadre, 'asime-statut-${boutique['slug']}');
      await SharePlus.instance.share(ShareParams(
        files: [XFile(fichier.path, mimeType: 'image/png')],
        text: 'Commande ici : ${Liens.menu(boutique['slug'] as String)}',
      ));
    } catch (e) {
      debugPrint('Image de statut impossible : $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('L\'image n\'a pas pu être créée.')));
      }
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final produits = [
      for (final p in [...Donnees.instance.actuel.produits]..sort((a, b) => a.position.compareTo(b.position)))
        if (p.disponible) p,
    ].take(6).toList();

    return Scaffold(
      backgroundColor: AppColors.encre,
      appBar: AppBar(
        backgroundColor: AppColors.encre,
        foregroundColor: AppColors.blanc,
        surfaceTintColor: Colors.transparent,
        title: Text('Image pour ton statut', style: AppText.section.copyWith(color: AppColors.blanc)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: produits.isEmpty
                    ? Center(
                        child: Text(
                          'Ajoute au moins un produit disponible pour créer ton image.',
                          style: AppText.corps.copyWith(color: AppColors.blanc),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : FittedBox(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: RepaintBoundary(key: _cadre, child: AfficheStatut(produits: produits)),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: produits.isEmpty || _occupe ? null : _partager,
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: AppColors.blanc),
                  icon: _occupe
                      ? const SizedBox.square(
                          dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.blanc))
                      : const Icon(Icons.share_rounded),
                  label: const Text('Partager sur WhatsApp'),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Text(
                'Choisis WhatsApp, puis « Mon statut ». Pense à écrire ton lien dans la légende.',
                style: AppText.petit.copyWith(color: AppColors.blanc.withValues(alpha: 0.7)),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// L'image elle-même : 360 × 640 (format statut 9:16), capturée en 1080 × 1920.
class AfficheStatut extends StatelessWidget {
  const AfficheStatut({super.key, required this.produits});

  final List<Produit> produits;

  @override
  Widget build(BuildContext context) {
    final boutique = Connexion.instance.boutique!;
    return Container(
      width: 360,
      height: 640,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8A043E), Color(0xFF730235)],
        ),
      ),
      child: Stack(
        children: [
          // Cercles du logo, en filigrane.
          Positioned(top: -60, right: -60, child: _Cercle(taille: 200)),
          Positioned(bottom: 80, left: -70, child: _Cercle(taille: 170)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const LogoBoutique(taille: 56),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            boutique['nom'] as String,
                            style: AppText.ecran.copyWith(color: AppColors.blanc, fontSize: 24, height: 1.1),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text('Commande en ligne, c\'est simple !',
                              style: AppText.petit.copyWith(color: AppColors.blanc.withValues(alpha: 0.85))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: produits.length <= 2 ? 0.8 : (produits.length <= 4 ? 0.95 : 1.12),
                    children: [for (final p in produits) _CarteProduit(produit: p)],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: AppColors.mangue, borderRadius: BorderRadius.circular(18)),
                  child: Column(
                    children: [
                      Text('Pour commander :', style: AppText.petit.copyWith(color: AppColors.encre)),
                      FittedBox(
                        child: Text(
                          Liens.menuAffiche(boutique['slug'] as String),
                          style: AppText.section.copyWith(color: AppColors.encre, fontSize: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Fait avec Asime',
                  style: AppText.petit.copyWith(color: AppColors.blanc.withValues(alpha: 0.6), fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CarteProduit extends StatelessWidget {
  const _CarteProduit({required this.produit});

  final Produit produit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(color: AppColors.blanc, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: SizedBox.expand(
                child: VignetteProduit(categorie: produit.categorie, photo: produit.photoPath, taille: 30),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(produit.nom,
              style: AppText.fort.copyWith(fontSize: 12.5, height: 1.15), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(fcfa(produit.prix), style: AppText.fort.copyWith(fontSize: 12.5, color: AppColors.bissap)),
        ],
      ),
    );
  }
}

class _Cercle extends StatelessWidget {
  const _Cercle({required this.taille});
  final double taille;

  @override
  Widget build(BuildContext context) => Container(
        width: taille,
        height: taille,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.blanc.withValues(alpha: 0.08), width: 22),
        ),
      );
}
