import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/liens.dart';
import '../../app/theme.dart';
import '../abonnement/limites.dart';
import '../connexion/connexion.dart';
import 'image_statut_page.dart';

/// Copie le lien du menu et le confirme (cahier §7.1).
Future<void> copierLienMenu(BuildContext context) async {
  final slug = Connexion.instance.boutique!['slug'] as String;
  await Clipboard.setData(ClipboardData(text: Liens.menu(slug).toString()));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lien copié')));
  }
}

/// Fenêtre « Partager mon menu » (cahier §7.4).
Future<void> ouvrirPartageMenu(BuildContext context) {
  final boutique = Connexion.instance.boutique!;
  final lien = Liens.menu(boutique['slug'] as String);

  return showModalBottomSheet(
    context: context,
    // Hauteur selon le contenu (la limite par défaut, 9/16 de l'écran, coupait le dernier choix).
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: AppColors.creme,
    showDragHandle: true,
    builder: (feuille) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Text('Partager mon menu', style: AppText.section),
              ),
              _Option(
                icone: Icons.chat_rounded,
                couleur: AppColors.feuille,
                titre: 'Envoyer à une cliente',
                sousTitre: 'Ouvre WhatsApp avec le lien de ton menu',
                onTap: () {
                  Navigator.pop(feuille);
                  launchUrl(
                    Liens.whatsapp('Bonjour ! Voici le menu de ${boutique['nom']} : $lien. Commande directement ici.'),
                    mode: LaunchMode.externalApplication,
                  );
                },
              ),
              _Option(
                icone: Icons.image_outlined,
                couleur: AppColors.mangueTexte,
                titre: 'Mettre en statut WhatsApp',
                sousTitre: 'Une belle image de ton menu, prête à publier',
                onTap: () {
                  Navigator.pop(feuille);
                  if (Limites.gratuit) {
                    Limites.proposerPro(
                      context,
                      titre: 'L\'image de statut est dans Pro',
                      texte: 'Avec Pro, crée en un toucher une image de ton menu pour ton statut WhatsApp.',
                    );
                    return;
                  }
                  Navigator.of(context, rootNavigator: true)
                      .push(MaterialPageRoute(builder: (_) => const ImageStatutPage()));
                },
              ),
              _Option(
                icone: Icons.link_rounded,
                couleur: AppColors.bissap,
                titre: 'Copier le lien',
                sousTitre: Liens.menuAffiche(boutique['slug'] as String),
                onTap: () {
                  Navigator.pop(feuille);
                  copierLienMenu(context);
                },
              ),
              _Option(
                icone: Icons.qr_code_2_rounded,
                couleur: AppColors.encre,
                titre: 'Code QR',
                sousTitre: 'À montrer ou à afficher sur ton stand',
                onTap: () {
                  Navigator.pop(feuille);
                  _afficherQr(context, lien.toString(), boutique['nom'] as String);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void _afficherQr(BuildContext context, String lien, String nom) {
  showDialog(context: context, builder: (_) => _DialogueQr(lien: lien, nom: nom));
}

/// Code QR du menu, avec « Enregistrer l'image » (cahier §7.4).
class _DialogueQr extends StatefulWidget {
  const _DialogueQr({required this.lien, required this.nom});

  final String lien;
  final String nom;

  @override
  State<_DialogueQr> createState() => _DialogueQrState();
}

class _DialogueQrState extends State<_DialogueQr> {
  final _cadre = GlobalKey();
  bool _occupe = false;

  Future<void> _enregistrer() async {
    setState(() => _occupe = true);
    final messager = ScaffoldMessenger.of(context);
    String? probleme;
    try {
      final fichier = await capturerImage(_cadre, 'asime-qr', nettete: 4);
      await Gal.putImage(fichier.path, album: 'Asime');
    } on GalException catch (e) {
      debugPrint('Code QR non enregistré : $e');
      probleme = e.type == GalExceptionType.accessDenied
          ? 'Asime n\'a pas le droit d\'enregistrer dans ta galerie. Autorise-le dans les réglages du téléphone.'
          : 'Le code QR n\'a pas pu être enregistré.';
    } catch (e) {
      debugPrint('Code QR non enregistré : $e');
      probleme = 'Le code QR n\'a pas pu être enregistré.';
    }
    if (!mounted) return;
    if (probleme == null) Navigator.pop(context);
    setState(() => _occupe = false);
    messager.showSnackBar(SnackBar(content: Text(probleme ?? 'Code QR enregistré dans ta galerie')));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.blanc,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ce cadre devient l'image enregistrée : nom, code et lien, sur fond blanc.
            RepaintBoundary(
              key: _cadre,
              child: Container(
                color: AppColors.blanc,
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.nom, style: AppText.section, textAlign: TextAlign.center),
                    const SizedBox(height: 4),
                    Text('Scanne pour voir le menu', style: AppText.petit),
                    const SizedBox(height: 16),
                    QrImageView(
                      data: widget.lien,
                      size: 220,
                      backgroundColor: AppColors.blanc,
                      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.encre),
                      dataModuleStyle:
                          const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.encre),
                    ),
                    const SizedBox(height: 12),
                    Text(widget.lien.replaceFirst('https://', ''),
                        style: AppText.fort.copyWith(color: AppColors.bissap), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _occupe ? null : _enregistrer,
                icon: _occupe
                    ? const SizedBox.square(
                        dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.blanc))
                    : const Icon(Icons.download_rounded),
                label: const Text('Enregistrer l\'image'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.icone, required this.couleur, required this.titre, required this.sousTitre, this.onTap});

  final IconData icone;
  final Color couleur;
  final String titre;
  final String sousTitre;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.blanc,
        borderRadius: BorderRadius.circular(18),
        child: ListTile(
          enabled: onTap != null,
          onTap: onTap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          leading: CircleAvatar(
            backgroundColor: couleur.withValues(alpha: 0.12),
            child: Icon(icone, color: couleur),
          ),
          title: Text(titre, style: AppText.fort.copyWith(color: onTap == null ? AppColors.gris : null)),
          subtitle: Text(sousTitre, style: AppText.petit),
        ),
      ),
    );
  }
}
