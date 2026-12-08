import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../../app/theme.dart';
import '../../shared/widgets/bouton_principal.dart';

/// Ce que la vendeuse a décidé pour la photo.
sealed class ChoixPhoto {}

class PhotoChoisie extends ChoixPhoto {
  PhotoChoisie(this.webp);
  final Uint8List webp;
}

class PhotoRetiree extends ChoixPhoto {}

/// Prendre une photo ou la choisir dans la galerie, puis la recadrer en carré
/// et la compresser en WebP de 200 Ko max (cahier §7.3). Null si elle renonce.
Future<ChoixPhoto?> choisirPhoto(BuildContext context, {bool retirable = false}) async {
  final source = await showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: AppColors.creme,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined, color: AppColors.bissap),
            title: const Text('Prendre une photo', style: AppText.fort),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined, color: AppColors.bissap),
            title: const Text('Choisir dans la galerie', style: AppText.fort),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          if (retirable)
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.piment),
              title: Text('Retirer la photo', style: AppText.fort.copyWith(color: AppColors.piment)),
              onTap: () => Navigator.pop(context, 'retirer'),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (source == 'retirer') return PhotoRetiree();
  if (source is! ImageSource || !context.mounted) return null;

  final XFile? fichier;
  try {
    fichier = await ImagePicker().pickImage(source: source, maxWidth: 2400, maxHeight: 2400, imageQuality: 92);
  } catch (e) {
    debugPrint('Photo impossible : $e');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir l\'appareil photo. Vérifie les autorisations d\'Asime.')),
      );
    }
    return null;
  }
  if (fichier == null || !context.mounted) return null;

  final brute = await fichier.readAsBytes();
  if (!context.mounted) return null;
  final webp = await Navigator.of(context, rootNavigator: true).push<Uint8List>(
    MaterialPageRoute(fullscreenDialog: true, builder: (_) => RecadragePage(octets: brute)),
  );
  return webp == null ? null : PhotoChoisie(webp);
}

/// Image remise à l'endroit (EXIF) et réduite, pour l'affichage et le recadrage.
Future<(Uint8List, int, int)> _normaliser(Uint8List octets) async {
  final image = img.decodeImage(octets);
  if (image == null) throw const FormatException('Image illisible');
  var droite = img.bakeOrientation(image);
  final petitCote = math.min(droite.width, droite.height);
  if (petitCote > 1600) {
    droite = droite.width < droite.height
        ? img.copyResize(droite, width: 1600, interpolation: img.Interpolation.average)
        : img.copyResize(droite, height: 1600, interpolation: img.Interpolation.average);
  }
  return (img.encodeJpg(droite, quality: 92), droite.width, droite.height);
}

/// Découpe le carré (x, y, côté en pixels) et le réduit à 1000 px au plus.
Uint8List _decouper((Uint8List, int, int, int) args) {
  final (octets, x, y, cote) = args;
  final image = img.decodeJpg(octets)!;
  var carre = img.copyCrop(image, x: x, y: y, width: cote, height: cote);
  if (cote > 1000) carre = img.copyResize(carre, width: 1000, height: 1000, interpolation: img.Interpolation.average);
  return img.encodeJpg(carre, quality: 95);
}

/// WebP sous 200 Ko : on baisse la qualité, puis la taille, jusqu'à passer.
Future<Uint8List> _versWebp(Uint8List jpg, int cote) async {
  const limite = 200 * 1024;
  var taille = cote;
  Uint8List sortie = jpg;
  for (final qualite in [85, 75, 65, 55, 45]) {
    sortie = await FlutterImageCompress.compressWithList(
      jpg,
      format: CompressFormat.webp,
      quality: qualite,
      minWidth: taille,
      minHeight: taille,
    );
    if (sortie.length <= limite) return sortie;
    if (qualite <= 65) taille = (taille * 0.8).round();
  }
  return sortie;
}

/// Recadrage carré : on déplace et on zoome la photo avec les doigts.
class RecadragePage extends StatefulWidget {
  const RecadragePage({super.key, required this.octets});

  final Uint8List octets;

  @override
  State<RecadragePage> createState() => _RecadragePageState();
}

class _RecadragePageState extends State<RecadragePage> {
  final _transformation = TransformationController();
  Uint8List? _image;
  int _largeur = 0, _hauteur = 0;
  double? _cadre;
  bool _travail = false;

  @override
  void initState() {
    super.initState();
    _preparer();
  }

  Future<void> _preparer() async {
    try {
      final (image, largeur, hauteur) = await compute(_normaliser, widget.octets);
      if (!mounted) return;
      setState(() {
        _image = image;
        _largeur = largeur;
        _hauteur = hauteur;
      });
    } catch (e) {
      debugPrint('Recadrage impossible : $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cette image ne peut pas être ouverte.')));
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _transformation.dispose();
    super.dispose();
  }

  /// Échelle qui fait couvrir tout le cadre par l'image.
  double _couverture(double cadre) => cadre / math.min(_largeur, _hauteur);

  void _centrer(double cadre) {
    if (_cadre == cadre) return;
    _cadre = cadre;
    final k = _couverture(cadre);
    _transformation.value = Matrix4.identity()
      ..translateByDouble(-(_largeur * k - cadre) / 2, -(_hauteur * k - cadre) / 2, 0, 1);
  }

  Future<void> _valider() async {
    final cadre = _cadre!;
    final m = _transformation.value;
    final zoom = m.getMaxScaleOnAxis();
    final k = _couverture(cadre) * zoom;
    final cote = math.min((cadre / k).round(), math.min(_largeur, _hauteur));
    final x = (-m.entry(0, 3) / k).round().clamp(0, _largeur - cote);
    final y = (-m.entry(1, 3) / k).round().clamp(0, _hauteur - cote);

    setState(() => _travail = true);
    try {
      final jpg = await compute(_decouper, (_image!, x, y, cote));
      final webp = await _versWebp(jpg, math.min(cote, 1000));
      if (mounted) Navigator.pop(context, webp);
    } catch (e) {
      debugPrint('Compression impossible : $e');
      if (!mounted) return;
      setState(() => _travail = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La photo n\'a pas pu être préparée.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.encre,
      appBar: AppBar(
        backgroundColor: AppColors.encre,
        foregroundColor: AppColors.blanc,
        surfaceTintColor: Colors.transparent,
        title: Text('Recadrer', style: AppText.section.copyWith(color: AppColors.blanc)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Text(
                'Déplace la photo et zoome avec deux doigts.',
                style: AppText.corps.copyWith(color: AppColors.blanc.withValues(alpha: 0.75)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: _image == null
                      ? const CircularProgressIndicator(color: AppColors.mangue)
                      : LayoutBuilder(builder: (context, contraintes) {
                          final cadre = math.min(contraintes.maxWidth, contraintes.maxHeight);
                          _centrer(cadre);
                          final k = _couverture(cadre);
                          return SizedBox.square(
                            dimension: cadre,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Stack(
                                children: [
                                  InteractiveViewer(
                                    transformationController: _transformation,
                                    constrained: false,
                                    minScale: 1,
                                    maxScale: 5,
                                    boundaryMargin: EdgeInsets.zero,
                                    child: Image.memory(
                                      _image!,
                                      width: _largeur * k,
                                      height: _hauteur * k,
                                      fit: BoxFit.fill,
                                      gaplessPlayback: true,
                                    ),
                                  ),
                                  const IgnorePointer(child: CustomPaint(size: Size.infinite, painter: _Grille())),
                                ],
                              ),
                            ),
                          );
                        }),
                ),
              ),
              const SizedBox(height: 24),
              BoutonPrincipal(
                label: 'Utiliser cette photo',
                chargement: _travail,
                onPressed: _image == null || _travail ? null : _valider,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Repères des tiers, pour bien placer le produit.
class _Grille extends CustomPainter {
  const _Grille();

  @override
  void paint(Canvas canvas, Size size) {
    final trait = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      canvas.drawLine(Offset(size.width * i / 3, 0), Offset(size.width * i / 3, size.height), trait);
      canvas.drawLine(Offset(0, size.height * i / 3), Offset(size.width, size.height * i / 3), trait);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24)).deflate(1),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_Grille oldDelegate) => false;
}
