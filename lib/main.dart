import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'data/photos.dart';
import 'data/synchro.dart';
import 'features/connexion/coffre.dart';
import 'features/connexion/connexion.dart';
import 'features/intro/intro_animee.dart';
import 'features/notifications/notifications.dart';
import 'features/notifications/push.dart';

/// Les clés ne sont JAMAIS écrites dans le code.
/// Lancer avec : flutter run --dart-define-from-file=env.json
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Erreur imprévue d'affichage en production : un message clair au lieu d'une zone grise.
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const Material(
          color: AppColors.creme,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Cette partie n\'a pas pu s\'afficher. Reviens en arrière et réessaie.',
                textAlign: TextAlign.center,
                style: AppText.corps,
              ),
            ),
          ),
        );
  }

  if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
    runApp(const _ClesManquantes());
    return;
  }

  runApp(const Racine());
}

/// Préparation lancée pendant l'animation d'ouverture, pour ne pas rallonger le démarrage.
Future<void> _preparer() async {
  await initializeDateFormatting('fr');
  await Coffre.preparer();
  await Photos.instance.preparer();
  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(localStorage: StockageSession()),
  );
  await Connexion.instance.demarrer();
  Synchro.instance.demarrer();
  // Offre à jour pour les limites de l'offre Gratuite (sans attendre le réseau).
  if (Connexion.instance.boutique != null) Connexion.instance.abonnement();
  Synchro.instance.apresSynchro = Notifications.instance.verifierPaniers;
  await Notifications.instance.demarrer();
  // Après les notifications : le canal « Nouvelles commandes » doit déjà exister.
  await Push.instance.demarrer();
}

/// Affiche l'animation d'ouverture, puis l'appli quand les deux sont prêtes.
class Racine extends StatefulWidget {
  const Racine({super.key});

  @override
  State<Racine> createState() => _RacineState();
}

class _RacineState extends State<Racine> {
  bool _pret = false;
  bool _introFinie = false;

  @override
  void initState() {
    super.initState();
    _preparer().then((_) {
      if (mounted) setState(() => _pret = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: _pret && _introFinie
          ? const AppAsi(key: ValueKey('appli'))
          : MaterialApp(
              key: const ValueKey('intro'),
              debugShowCheckedModeBanner: false,
              theme: buildTheme(),
              home: IntroAnimee(onFinie: () => setState(() => _introFinie = true)),
            ),
    );
  }
}

class AppAsi extends StatelessWidget {
  const AppAsi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Asime',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: appRouter,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}

class _ClesManquantes extends StatelessWidget {
  const _ClesManquantes();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Clés Supabase manquantes.\nLancer avec : flutter run --dart-define-from-file=env.json'),
          ),
        ),
      ),
    );
  }
}
