import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

/// Animation d'ouverture construite avec les morceaux du logo (assets/images/intro/) :
/// les ondes se propagent, les lettres « a s ı m e » montent une à une, puis la pièce
/// tombe en tournant et devient le point du « i ».
class IntroAnimee extends StatefulWidget {
  const IntroAnimee({super.key, required this.onFinie});

  final VoidCallback onFinie;

  static const fondHaut = Color(0xFF8A043E);
  static const fondBas = Color(0xFF730235);

  @override
  State<IntroAnimee> createState() => _IntroAnimeeState();
}

/// Position d'un morceau dans le logo (image de 1254 px de côté,
/// générée par assets/propositions/logo_final.py).
class _Morceau {
  const _Morceau(this.image, this.gauche, this.haut, this.droite, this.bas);
  final String image;
  final double gauche, haut, droite, bas;
}

const _tailleLogo = 1254.0;
const _lettres = [
  _Morceau('assets/images/intro/lettre_a.png', 134, 596, 334, 784),
  _Morceau('assets/images/intro/lettre_s.png', 330, 596, 515, 784),
  _Morceau('assets/images/intro/lettre_i.png', 511, 601, 609, 779),
  _Morceau('assets/images/intro/lettre_m.png', 606, 596, 927, 779),
  _Morceau('assets/images/intro/lettre_e.png', 922, 596, 1119, 784),
];
const _piece = _Morceau('assets/images/intro/piece.png', 476, 448, 643, 615);

class _IntroAnimeeState extends State<IntroAnimee> with SingleTickerProviderStateMixin {
  late final _controleur = AnimationController(vsync: this, duration: const Duration(milliseconds: 2100));
  bool _vibree = false;
  bool _lancee = false;

  // Chronologie (fractions de la durée totale).
  late final _ondes = _intervalle(0.00, 0.50, Curves.easeOutCubic);
  // Une lettre toutes les 6 % de la durée, chacune monte pendant 28 %.
  late final _montees = [
    for (var k = 0; k < _lettres.length; k++) _intervalle(0.14 + 0.06 * k, 0.42 + 0.06 * k, Curves.easeOutBack),
  ];
  late final _chute = _intervalle(0.50, 0.84, Curves.bounceOut);
  late final _rotation = _intervalle(0.50, 0.76, Curves.easeOutCubic);
  late final _eclat = _intervalle(0.70, 0.95, Curves.easeOut);
  late final _slogan = _intervalle(0.72, 0.96, Curves.easeOut);

  Animation<double> _intervalle(double debut, double fin, Curve courbe) =>
      CurvedAnimation(parent: _controleur, curve: Interval(debut, fin, curve: courbe));

  @override
  void initState() {
    super.initState();
    _controleur.addListener(_vibrerALArrivee);
    _controleur.addStatusListener((statut) {
      if (statut == AnimationStatus.completed) widget.onFinie();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lancee) return;
    _lancee = true;
    // Images chargées avant de démarrer, pour qu'aucune lettre n'apparaisse en retard.
    Future.wait([
      for (final m in [..._lettres, _piece]) precacheImage(AssetImage(m.image), context),
    ]).whenComplete(() {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controleur.value = 1;
        widget.onFinie();
      } else {
        _controleur.forward();
      }
    });
  }

  /// Petite vibration quand la pièce touche le « i ».
  void _vibrerALArrivee() {
    if (!_vibree && _controleur.value >= 0.62) {
      _vibree = true;
      HapticFeedback.lightImpact();
    }
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ecran = MediaQuery.sizeOf(context);
    final cote = min(ecran.width * 0.66, 300.0);
    final echelle = cote / _tailleLogo;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [IntroAnimee.fondHaut, IntroAnimee.fondBas],
            ),
          ),
          child: AnimatedBuilder(
            animation: _controleur,
            builder: (context, _) => Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _Ondes(_ondes.value))),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: cote,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _eclatPiece(echelle),
                            for (var k = 0; k < _lettres.length; k++) _lettre(_lettres[k], _montees[k].value, echelle),
                            _pieceQuiTombe(echelle, ecran.height),
                          ],
                        ),
                      ),
                      Opacity(
                        opacity: _slogan.value,
                        child: Transform.translate(
                          offset: Offset(0, 12 * (1 - _slogan.value)),
                          child: Text(
                            'Ton business, rangé dans ton téléphone.',
                            style: AppText.corps.copyWith(color: const Color(0xD9FBF5E9)),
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

  Widget _place(_Morceau m, double echelle, {required Widget child}) => Positioned(
        left: m.gauche * echelle,
        top: m.haut * echelle,
        width: (m.droite - m.gauche) * echelle,
        height: (m.bas - m.haut) * echelle,
        child: child,
      );

  /// Chaque lettre monte depuis le bas en grandissant légèrement.
  Widget _lettre(_Morceau m, double t, double echelle) {
    final hauteur = (m.bas - m.haut) * echelle;
    return _place(
      m,
      echelle,
      child: Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, hauteur * 0.45 * (1 - t)),
          child: Transform.scale(scale: 0.8 + 0.2 * t, child: Image.asset(m.image, fit: BoxFit.fill)),
        ),
      ),
    );
  }

  /// La pièce tombe du haut de l'écran en tournant sur elle-même, puis rebondit.
  Widget _pieceQuiTombe(double echelle, double hauteurEcran) {
    if (_controleur.value < 0.5) return const SizedBox.shrink();
    final depart = -(hauteurEcran / 2 + _piece.haut * echelle);
    final angle = (1 - _rotation.value) * 4 * pi; // deux tours, de face à l'arrivée
    return _place(
      _piece,
      echelle,
      child: Transform.translate(
        offset: Offset(0, depart * (1 - _chute.value)),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002)
            ..rotateY(angle),
          child: Image.asset(_piece.image, fit: BoxFit.fill),
        ),
      ),
    );
  }

  /// Halo doré qui s'élargit quand la pièce se pose.
  Widget _eclatPiece(double echelle) {
    final t = _eclat.value;
    if (t == 0 || t == 1) return const SizedBox.shrink();
    final diametre = (_piece.droite - _piece.gauche) * echelle * (1 + 1.6 * t);
    final centreX = (_piece.gauche + _piece.droite) / 2 * echelle;
    final centreY = (_piece.haut + _piece.bas) / 2 * echelle;
    return Positioned(
      left: centreX - diametre / 2,
      top: centreY - diametre / 2,
      width: diametre,
      height: diametre,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              AppColors.mangue.withValues(alpha: 0.55 * (1 - t)),
              AppColors.mangue.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ondes roses dans deux coins de l'écran, comme sur le logo.
class _Ondes extends CustomPainter {
  _Ondes(this.t);
  final double t;

  static const _rose = Color(0xFFC8166E);

  @override
  void paint(Canvas canvas, Size taille) {
    if (t == 0) return;
    final unite = taille.shortestSide;
    final pinceau = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = unite * 0.045;

    void ondes(Offset centre, double retard) {
      for (final (rang, rayonFinal) in [(0, 0.20), (1, 0.34)]) {
        final avance = ((t - retard - rang * 0.12) / (1 - retard - rang * 0.12)).clamp(0.0, 1.0);
        if (avance == 0) continue;
        pinceau.color = _rose.withValues(alpha: 0.75 * avance);
        canvas.drawCircle(centre, unite * rayonFinal * avance, pinceau);
      }
    }

    ondes(Offset(unite * 0.06, unite * 0.10), 0);
    ondes(Offset(taille.width - unite * 0.04, taille.height - unite * 0.06), 0.15);
  }

  @override
  bool shouldRepaint(_Ondes ancien) => ancien.t != t;
}
