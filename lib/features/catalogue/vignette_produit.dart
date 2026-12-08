import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/photos.dart';
import '../connexion/connexion.dart';

/// Visuel d'un produit : sa photo (fichier du téléphone, sinon le stockage).
/// Sans photo : illustration par défaut selon l'activité de la boutique, sur un
/// fond de couleur propre à la catégorie (cahier §7.3).
class VignetteProduit extends StatelessWidget {
  const VignetteProduit({super.key, required this.categorie, this.photo, this.grise = false, this.taille = 56});

  final String? categorie;
  final String? photo;
  final bool grise;
  final double taille;

  static const _fonds = [AppColors.mangueDoux, AppColors.bissapDoux, AppColors.feuilleDoux, Color(0xFFE6E0F8), Color(0xFFFCE3D6)];

  static const _icones = {
    'nourriture': Icons.restaurant_rounded,
    'boissons': Icons.local_drink_rounded,
    'cosmetique': Icons.spa_rounded,
    'bijoux': Icons.diamond_rounded,
    'mode': Icons.checkroom_rounded,
    'revente': Icons.shopping_bag_rounded,
    'savons_bien_etre': Icons.soap_rounded,
    'services': Icons.handyman_rounded,
  };

  static Color fondPour(String? categorie) =>
      categorie == null ? AppColors.mangueDoux : _fonds[categorie.toLowerCase().hashCode.abs() % _fonds.length];

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    if (photo == null) return _illustration();
    final locale = Photos.instance.locale(photo);
    final image = locale != null
        ? Image.file(locale, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _illustration())
        : CachedNetworkImage(
            imageUrl: Photos.instance.url(photo),
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: fondPour(categorie)),
            errorWidget: (_, __, ___) => _illustration(),
          );
    if (!grise) return image;
    // Épuisé : photo en noir et blanc, atténuée.
    return Opacity(
      opacity: 0.55,
      child: ColorFiltered(colorFilter: const ColorFilter.matrix(_noirEtBlanc), child: image),
    );
  }

  static const _noirEtBlanc = <double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ];

  Widget _illustration() {
    final activite = Connexion.instance.boutique?['activite'] as String?;
    return Container(
      color: grise ? const Color(0xFFEDE7E2) : fondPour(categorie),
      alignment: Alignment.center,
      child: Icon(
        _icones[activite] ?? Icons.storefront_rounded,
        size: taille,
        color: grise ? AppColors.grisClair : AppColors.encre.withValues(alpha: 0.75),
      ),
    );
  }
}
