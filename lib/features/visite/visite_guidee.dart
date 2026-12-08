import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme.dart';
import '../notifications/notifications.dart';

/// Éléments mis en lumière pendant la visite guidée.
abstract final class CiblesVisite {
  static final carte = GlobalKey(debugLabel: 'visite-carte');
  static final actions = GlobalKey(debugLabel: 'visite-actions');
  static final profil = GlobalKey(debugLabel: 'visite-profil');
  static final onglets = List.generate(4, (i) => GlobalKey(debugLabel: 'visite-onglet-$i'));
}

/// Une étape : l'élément à éclairer (aucun = bulle au centre) et son explication.
class EtapeVisite {
  const EtapeVisite({this.cible, required this.titre, required this.texte, this.rond = false});

  final GlobalKey? cible;
  final String titre;
  final String texte;
  final bool rond;
}

final _etapes = [
  const EtapeVisite(
    titre: 'Bienvenue sur Asime !',
    texte: 'Je te montre l\'appli en une minute. Tu peux passer à tout moment.',
  ),
  EtapeVisite(
    cible: CiblesVisite.carte,
    titre: 'Ta caisse du jour',
    texte: 'Ici, tu vois l\'argent encaissé aujourd\'hui et ta semaine. Au début, cette carte t\'aide à bien démarrer.',
  ),
  EtapeVisite(
    cible: CiblesVisite.actions,
    titre: 'Les raccourcis',
    texte: 'Enregistre une commande, partage ton menu ou encaisse un paiement en un seul toucher.',
  ),
  EtapeVisite(
    cible: CiblesVisite.onglets[1],
    titre: 'Tes commandes',
    texte: 'Suis chaque commande : en attente, prête, livrée. Glisse une carte vers la gauche pour passer à l\'étape suivante.',
  ),
  EtapeVisite(
    cible: CiblesVisite.onglets[2],
    titre: 'Ton catalogue',
    texte: 'Ajoute tes produits avec photo et prix, puis partage ton menu sur WhatsApp. Tes clientes commandent directement.',
  ),
  EtapeVisite(
    cible: CiblesVisite.onglets[3],
    titre: 'Tes clientes',
    texte: 'Retrouve qui te doit de l\'argent et relance-la sur WhatsApp en un toucher.',
  ),
  EtapeVisite(
    cible: CiblesVisite.profil,
    rond: true,
    titre: 'Ton profil',
    texte: 'Ta boutique, tes numéros Mixx et Moov, ton code PIN… Tu pourras revoir ce guide ici.',
  ),
];

const _cleVue = 'visite_vue';

/// À la toute première ouverture de l'appli.
Future<void> visiteSiPremiereFois(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_cleVue) == true) {
    await Notifications.instance.demanderAutorisation();
    return;
  }
  // Laisse l'Accueil se dessiner avant de mesurer les éléments.
  await Future<void>.delayed(const Duration(milliseconds: 700));
  if (context.mounted) await lancerVisite(context);
}

/// Affiche la visite par-dessus tout l'écran, barre d'onglets comprise.
Future<void> lancerVisite(BuildContext context) async {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entree;
  entree = OverlayEntry(builder: (_) => _Visite(etapes: _etapes, onFin: () {
    entree.remove();
    Notifications.instance.demanderAutorisation();
  }));
  overlay.insert(entree);
  (await SharedPreferences.getInstance()).setBool(_cleVue, true);
}

class _Visite extends StatefulWidget {
  const _Visite({required this.etapes, required this.onFin});

  final List<EtapeVisite> etapes;
  final VoidCallback onFin;

  @override
  State<_Visite> createState() => _VisiteState();
}

class _VisiteState extends State<_Visite> with SingleTickerProviderStateMixin {
  late final _apparition = AnimationController(vsync: this, duration: const Duration(milliseconds: 280))..forward();
  int _index = 0;

  @override
  void dispose() {
    _apparition.dispose();
    super.dispose();
  }

  EtapeVisite get _etape => widget.etapes[_index];

  /// Zone de l'élément à l'écran, un peu agrandie. Null s'il n'est pas affiché.
  Rect? _zone(EtapeVisite etape) {
    final boite = etape.cible?.currentContext?.findRenderObject();
    if (boite is! RenderBox || !boite.attached || !boite.hasSize) return null;
    return (boite.localToGlobal(Offset.zero) & boite.size).inflate(etape.rond ? 6 : 8);
  }

  Future<void> _fermer() async {
    await _apparition.reverse();
    widget.onFin();
  }

  void _suivant() {
    HapticFeedback.selectionClick();
    if (_index == widget.etapes.length - 1) {
      _fermer();
      return;
    }
    // Saute une étape dont l'élément n'est pas visible.
    var suivant = _index + 1;
    while (suivant < widget.etapes.length - 1 &&
        widget.etapes[suivant].cible != null &&
        _zone(widget.etapes[suivant]) == null) {
      suivant++;
    }
    setState(() => _index = suivant);
  }

  void _precedent() {
    if (_index == 0) return;
    HapticFeedback.selectionClick();
    setState(() => _index--);
  }

  @override
  Widget build(BuildContext context) {
    final ecran = MediaQuery.sizeOf(context);
    final zone = _zone(_etape);
    final dernier = _index == widget.etapes.length - 1;

    // La bulle se place du côté où il reste le plus de place.
    final enBas = zone == null || zone.center.dy < ecran.height / 2;

    return FadeTransition(
      opacity: _apparition,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _suivant,
                child: TweenAnimationBuilder<Rect?>(
                  tween: RectTween(end: zone ?? Rect.fromCenter(center: ecran.center(Offset.zero), width: 0, height: 0)),
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeInOutCubic,
                  builder: (_, trou, __) => CustomPaint(painter: _Voile(trou: trou, rond: _etape.rond)),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeInOutCubic,
              left: 16,
              right: 16,
              top: zone == null ? ecran.height * 0.3 : (enBas ? zone.bottom + 14 : null),
              bottom: zone != null && !enBas ? ecran.height - zone.top + 14 : null,
              child: _Bulle(
                etape: _etape,
                index: _index,
                total: widget.etapes.length,
                dernier: dernier,
                onSuivant: _suivant,
                onPrecedent: _index == 0 ? null : _precedent,
                onPasser: _fermer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Voile sombre percé à l'endroit de l'élément expliqué, avec un liseré mangue.
class _Voile extends CustomPainter {
  _Voile({required this.trou, required this.rond});

  final Rect? trou;
  final bool rond;

  @override
  void paint(Canvas canvas, Size size) {
    final ecran = Path()..addRect(Offset.zero & size);
    final t = trou;
    if (t == null || t.isEmpty) {
      canvas.drawPath(ecran, Paint()..color = AppColors.encre.withValues(alpha: 0.82));
      return;
    }
    final forme = rond
        ? (Path()..addOval(t))
        : (Path()..addRRect(RRect.fromRectAndRadius(t, const Radius.circular(22))));
    canvas.drawPath(
      Path.combine(PathOperation.difference, ecran, forme),
      Paint()..color = AppColors.encre.withValues(alpha: 0.82),
    );
    canvas.drawPath(
      forme,
      Paint()
        ..color = AppColors.mangue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_Voile ancien) => ancien.trou != trou || ancien.rond != rond;
}

class _Bulle extends StatelessWidget {
  const _Bulle({
    required this.etape,
    required this.index,
    required this.total,
    required this.dernier,
    required this.onSuivant,
    required this.onPrecedent,
    required this.onPasser,
  });

  final EtapeVisite etape;
  final int index;
  final int total;
  final bool dernier;
  final VoidCallback onSuivant;
  final VoidCallback? onPrecedent;
  final VoidCallback onPasser;

  @override
  Widget build(BuildContext context) {
    final accueil = etape.cible == null;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: Container(
        key: ValueKey(index),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
        decoration: BoxDecoration(
          color: AppColors.creme,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 10))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: accueil ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            if (accueil) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset('assets/images/logo_asime.png', width: 72, height: 72),
              ),
              const SizedBox(height: 14),
            ] else
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Text('$index sur ${total - 1}', style: AppText.petit.copyWith(color: AppColors.bissap)),
                    const Spacer(),
                    for (var i = 1; i < total; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(left: 5),
                        width: i == index ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i <= index ? AppColors.bissap : AppColors.bissapDoux,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ),
            Text(etape.titre, style: AppText.section, textAlign: accueil ? TextAlign.center : TextAlign.start),
            const SizedBox(height: 6),
            Text(etape.texte,
                style: AppText.corps.copyWith(color: AppColors.gris),
                textAlign: accueil ? TextAlign.center : TextAlign.start),
            const SizedBox(height: 16),
            Row(
              children: [
                if (onPrecedent != null)
                  IconButton(
                    onPressed: onPrecedent,
                    tooltip: 'Précédent',
                    icon: const Icon(Icons.arrow_back_rounded, color: AppColors.gris),
                  )
                else if (!dernier)
                  TextButton(
                    onPressed: onPasser,
                    child: Text('Passer', style: AppText.bouton.copyWith(color: AppColors.gris)),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: onSuivant,
                  style: FilledButton.styleFrom(backgroundColor: AppColors.bissap),
                  child: Text(accueil ? 'Commencer' : (dernier ? 'C\'est parti !' : 'Suivant')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
