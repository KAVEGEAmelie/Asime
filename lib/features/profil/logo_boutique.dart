import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/photos.dart';
import '../../shared/format.dart';
import '../connexion/connexion.dart';

/// Rond de la boutique : son logo, sinon l'initiale (cahier §5.1, §10.1).
class LogoBoutique extends StatelessWidget {
  const LogoBoutique({super.key, this.taille = 52});

  final double taille;

  @override
  Widget build(BuildContext context) {
    final boutique = Connexion.instance.boutique;
    final nom = (boutique?['prenom'] ?? boutique?['nom'] ?? '?') as String;
    final logo = boutique?['logo_path'] as String?;

    final initialeSeule = Center(
      child: Text(initiale(nom), style: AppText.montantS.copyWith(color: AppColors.bissap, fontSize: taille * 0.4)),
    );
    Widget contenu = initialeSeule;
    if (logo != null) {
      final locale = Photos.instance.locale(logo);
      contenu = locale != null
          ? Image.file(locale, fit: BoxFit.cover, errorBuilder: (_, __, ___) => initialeSeule)
          : CachedNetworkImage(
              imageUrl: Photos.instance.url(logo),
              fit: BoxFit.cover,
              placeholder: (_, __) => initialeSeule,
              errorWidget: (_, __, ___) => initialeSeule,
            );
    }

    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.blanc,
        border: Border.all(color: AppColors.mangue, width: taille > 60 ? 3 : 2.5),
      ),
      child: ClipOval(child: contenu),
    );
  }
}
