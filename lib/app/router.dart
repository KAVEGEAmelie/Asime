import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/accueil/accueil_page.dart';
import '../features/catalogue/catalogue_page.dart';
import '../features/clientes/clientes_page.dart';
import '../features/commandes/commandes_page.dart';
import '../features/connexion/bienvenue_page.dart';
import '../features/connexion/code_page.dart';
import '../features/connexion/connexion.dart';
import '../features/connexion/creer_boutique_page.dart';
import '../features/connexion/numero_page.dart';
import '../features/connexion/pin_page.dart';
import '../shared/widgets/bandeau_reseau.dart';
import '../shared/widgets/nav_bar.dart';

const _ecransConnexion = ['/bienvenue', '/connexion', '/connexion/code', '/boutique', '/pin'];

/// Écran où était la vendeuse avant le verrouillage, pour l'y ramener.
String? _retour;

final appRouter = GoRouter(
  initialLocation: '/accueil',
  refreshListenable: Connexion.instance,
  redirect: _redirection,
  routes: [
    GoRoute(path: '/bienvenue', builder: (_, __) => const BienvenuePage()),
    GoRoute(
      path: '/connexion',
      builder: (_, __) => const NumeroPage(),
      routes: [GoRoute(path: 'code', builder: (_, __) => const CodePage())],
    ),
    GoRoute(path: '/boutique', builder: (_, __) => const CreerBoutiquePage()),
    GoRoute(path: '/pin', builder: (_, __) => const PinPage()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Coquille(shell: shell),
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/accueil', builder: (_, __) => const AccueilPage())]),
        StatefulShellBranch(routes: [GoRoute(path: '/commandes', builder: (_, __) => const CommandesPage())]),
        StatefulShellBranch(routes: [GoRoute(path: '/catalogue', builder: (_, __) => const CataloguePage())]),
        StatefulShellBranch(routes: [GoRoute(path: '/clientes', builder: (_, __) => const ClientesPage())]),
      ],
    ),
  ],
);

/// Envoie la vendeuse sur l'écran qu'impose son état de connexion (cahier §4).
String? _redirection(BuildContext context, GoRouterState state) {
  final lieu = state.matchedLocation;
  final autorises = switch (Connexion.instance.etat) {
    EtatConnexion.bienvenue => ['/bienvenue', '/connexion', '/connexion/code'],
    EtatConnexion.deconnectee => ['/connexion', '/connexion/code'],
    EtatConnexion.sansBoutique => ['/boutique'],
    EtatConnexion.pinACreer || EtatConnexion.verrouillee => ['/pin'],
    EtatConnexion.pinOublie => ['/connexion/code'],
    EtatConnexion.ouverte => null,
  };

  if (autorises == null) {
    if (!_ecransConnexion.contains(lieu)) return null;
    final retour = _retour;
    _retour = null;
    return retour ?? '/accueil';
  }
  if (autorises.contains(lieu)) return null;
  if (!_ecransConnexion.contains(lieu)) _retour = state.uri.toString();
  return autorises.first;
}

/// Garde les 4 onglets en mémoire (pas de rechargement en changeant d'onglet).
class _Coquille extends StatelessWidget {
  const _Coquille({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    // Retour Android (cahier §3) : une fenêtre ouverte se ferme d'abord (elle est au-dessus),
    // puis on revient à l'Accueil, et seulement ensuite on quitte l'appli.
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (aQuitte, _) {
        if (!aQuitte) shell.goBranch(0);
      },
      child: Scaffold(
        extendBody: true,
        body: BandeauReseau(child: shell),
        bottomNavigationBar: Builder(
          builder: (context) => AppNavBar(
            index: shell.currentIndex,
            onTap: (i) {
              if (i == shell.currentIndex) {
                // Onglet déjà ouvert : retour en haut de la liste.
                final defilement = PrimaryScrollController.maybeOf(context);
                if (defilement != null && defilement.hasClients) {
                  for (final position in defilement.positions) {
                    position.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
                  }
                }
              }
              shell.goBranch(i, initialLocation: i == shell.currentIndex);
            },
          ),
        ),
      ),
    );
  }
}
