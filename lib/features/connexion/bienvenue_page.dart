import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../shared/widgets/bouton_principal.dart';
import 'connexion.dart';

/// Écran 4.1 — présentation en 3 pages, au premier lancement uniquement.
class BienvenuePage extends StatefulWidget {
  const BienvenuePage({super.key});

  @override
  State<BienvenuePage> createState() => _BienvenuePageState();
}

class _BienvenuePageState extends State<BienvenuePage> {
  static const _pages = [
    (Icons.grid_view_rounded, AppColors.mangueDoux, 'Ton menu, en un lien',
        'Ajoute tes produits et partage ton menu sur WhatsApp. Tes clientes commandent directement.'),
    (Icons.receipt_long_outlined, AppColors.bissapDoux, 'Toutes tes commandes',
        'Note chaque commande en quelques secondes, même sans internet, et suis ce qu\'il reste à préparer.'),
    (Icons.people_outline, AppColors.feuilleDoux, 'Qui te doit de l\'argent',
        'Encaisse, relance par WhatsApp en une touche et vois ta caisse du jour.'),
  ];

  final _controleur = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  Future<void> _continuer() async {
    await Connexion.instance.bienvenueVue();
    if (mounted) context.go('/connexion');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset('assets/images/logo_asime.png', width: 56, height: 56, semanticLabel: 'Asime'),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controleur,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (final (icone, fond, titre, texte) in _pages)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(color: fond, shape: BoxShape.circle),
                            child: Icon(icone, size: 72, color: AppColors.encre),
                          ),
                          const SizedBox(height: 36),
                          Text(titre, style: AppText.ecran, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          Text(texte, style: AppText.corps.copyWith(color: AppColors.gris), textAlign: TextAlign.center),
                        ],
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _page ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == _page ? AppColors.bissap : AppColors.grisClair,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              BoutonPrincipal(label: 'Commencer', onPressed: _continuer),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _continuer,
                child: Text('J\'ai déjà un compte', style: AppText.bouton.copyWith(color: AppColors.bissap)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
