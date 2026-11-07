// Tests d'écran : chaque écran est dessiné à la taille d'un petit téléphone
// (360 × 780, comme l'Infinix de test) avec des données réalistes et longues.
// Échoue sur tout débordement ou erreur d'affichage ; les captures vont dans
// build/ecrans/ (lancer avec ECRANS=1 pour les enregistrer).

import 'dart:io';
import 'dart:ui' as ui;

import 'package:asime/app/theme.dart';
import 'package:asime/data/base_locale.dart';
import 'package:asime/features/accueil/accueil_page.dart';
import 'package:asime/features/catalogue/catalogue_page.dart';
import 'package:asime/features/catalogue/choisir_photo.dart';
import 'package:asime/features/catalogue/image_statut_page.dart';
import 'package:asime/features/catalogue/partage_menu.dart';
import 'package:asime/features/catalogue/produit_page.dart';
import 'package:asime/features/clientes/choisir_cliente.dart';
import 'package:asime/features/clientes/cliente_page.dart';
import 'package:asime/features/clientes/clientes_page.dart';
import 'package:asime/features/clientes/encaisser.dart';
import 'package:asime/features/clientes/fiche_cliente_page.dart';
import 'package:asime/features/commandes/commande_detail_page.dart';
import 'package:asime/features/commandes/commande_form_page.dart';
import 'package:asime/features/commandes/commandes_page.dart';
import 'package:asime/features/connexion/connexion.dart';
import 'package:asime/features/intro/intro_animee.dart';
import 'package:asime/features/profil/avis_page.dart';
import 'package:asime/features/profil/changer_numero_page.dart';
import 'package:asime/features/profil/changer_pin_page.dart';
import 'package:asime/features/profil/message_relance_page.dart';
import 'package:asime/features/profil/profil_page.dart';
import 'package:asime/features/profil/questions_page.dart';
import 'package:asime/shared/widgets/nav_bar.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _taille = Size(360, 780);
final _captures = Platform.environment['ECRANS'] == '1';
final _cadre = GlobalKey();

Future<void> _polices() async {
  Future<void> charger(String famille, List<String> fichiers) async {
    final loader = FontLoader(famille);
    for (final f in fichiers) {
      loader.addFont(File(f).readAsBytes().then((b) => ByteData.view(b.buffer)));
    }
    await loader.load();
  }

  await charger('Bricolage', ['assets/fonts/BricolageGrotesque-ExtraBold.ttf']);
  await charger('Jakarta', [
    'assets/fonts/PlusJakartaSans-Medium.ttf',
    'assets/fonts/PlusJakartaSans-Bold.ttf',
    'assets/fonts/PlusJakartaSans-ExtraBold.ttf',
  ]);
  final flutter = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/snap/flutter/common/flutter';
  final icones = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icones.existsSync()) await charger('MaterialIcons', [icones.path]);
}

final _maintenant = DateTime.now().toUtc();
DateTime _ilYa({int jours = 0, int heures = 0, int minutes = 0}) =>
    _maintenant.subtract(Duration(days: jours, hours: heures, minutes: minutes));

/// Une boutique bien remplie, avec des noms longs et de gros montants.
Future<void> _remplir(BaseLocale base) async {
  Future<void> produit(String id, String nom, int prix, String cat, {bool dispo = true, int pos = 0, String? desc}) =>
      base.into(base.produits).insert(ProduitsCompanion.insert(
            id: Value(id), boutiqueId: 'b1', nom: nom, prix: prix, categorie: Value(cat),
            disponible: Value(dispo), position: Value(pos), description: Value(desc), aEnvoyer: const Value(false)));
  await produit('p1', 'Robe pagne wax Vlisco grande taille', 1250000, 'Robes', pos: 0, desc: 'Coupe sirène, tissu hollandais');
  await produit('p2', 'Chemise', 15000, 'Hommes', pos: 1);
  await produit('p3', 'Ensemble bazin brodé pour cérémonie', 85000, 'Cérémonie', pos: 2, dispo: false);
  await produit('p4', 'Foulard', 3500, 'Accessoires', pos: 3);
  await produit('p5', 'Sac en raphia tressé main', 22500, 'Accessoires', pos: 4);

  Future<void> cliente(String id, String nom, String? tel, int jours) => base.into(base.clientes).insert(
      ClientesCompanion.insert(id: Value(id), boutiqueId: 'b1', nom: nom, telephone: Value(tel),
          createdAt: Value(_ilYa(jours: jours)), aEnvoyer: const Value(false)));
  await cliente('k1', 'Kossiwa Ameyo Adjoa Mensah-Lawson', '+22890123456', 90);
  await cliente('k2', 'Afi', '+22891000000', 40);
  await cliente('k3', 'Mawuena Akpéné', null, 10);

  var n = 0;
  Future<void> commande(String id, String? cliente, List<(String?, String, int, int)> lignes,
      {String statut = 'en_attente', String remise = 'livraison', String? adresse, DateTime? quand, String? note}) async {
    final total = lignes.fold(0, (t, l) => t + l.$3 * l.$4);
    await base.into(base.commandes).insert(CommandesCompanion.insert(
          id: Value(id), boutiqueId: 'b1', clienteId: Value(cliente), statut: Value(statut), remise: Value(remise),
          adresse: Value(adresse), total: Value(total), numero: Value('A${n++}K2'), note: Value(note),
          createdAt: Value(quand ?? _ilYa(minutes: 30)), aEnvoyer: const Value(false)));
    for (final (pid, nom, prix, q) in lignes) {
      await base.into(base.lignesCommande).insert(LignesCommandeCompanion.insert(
            boutiqueId: 'b1', commandeId: id, produitId: Value(pid), nomProduit: nom, quantite: q, prixUnitaire: prix,
            aEnvoyer: const Value(false)));
    }
  }

  await commande('c1', 'k1', [('p1', 'Robe pagne wax Vlisco grande taille', 1250000, 2), ('p4', 'Foulard', 3500, 12)],
      adresse: 'Tokoin Hôpital, derrière la pharmacie du Grand Marché', note: 'Livrer avant 18h, appeler en arrivant');
  await commande('c2', 'k2', [('p2', 'Chemise', 15000, 1)], statut: 'prete', remise: 'retrait');
  await commande('c3', null, [(null, 'Retouche ourlet', 2000, 1)], statut: 'livree', remise: 'sur_place');
  await commande('c4', 'k3', [('p5', 'Sac en raphia tressé main', 22500, 1)], quand: _ilYa(jours: 9));
  await commande('c5', 'k2', [('p2', 'Chemise', 15000, 2)], statut: 'livree', quand: _ilYa(jours: 1));

  Future<void> paiement(String? commande, String? cliente, int montant, String moyen, DateTime quand) =>
      base.into(base.paiements).insert(PaiementsCompanion.insert(
            boutiqueId: 'b1', commandeId: Value(commande), clienteId: Value(cliente), montant: montant, moyen: moyen,
            payeLe: Value(quand), aEnvoyer: const Value(false)));
  await paiement('c1', 'k1', 500000, 'mixx', _ilYa(minutes: 20));
  await paiement('c3', null, 2000, 'cash', _ilYa(minutes: 10));
  await paiement('c5', 'k2', 30000, 'moov', _ilYa(jours: 1));
}

late BaseLocale _base;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({'visite_vue': true, 'menu_partage': true});
    await initializeDateFormatting('fr');
    await _polices();
    await Supabase.initialize(
      url: 'http://localhost:54321',
      publishableKey: 'cle-de-test',
      authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
    );
    _base = BaseLocale(NativeDatabase.memory());
    BaseLocale.instance = _base;
    await _remplir(_base);
    await Connexion.instance.ouvrirPourTests({
      'id': 'b1',
      'nom': 'Afrikmodes Couture & Tissus de Lomé',
      'slug': 'afrikmodes-couture-tissus-lome',
      'whatsapp': '+22890000000',
      'prenom': 'Amélie-Gabrielle',
      'activite': 'mode',
      'ville': 'Lomé',
      'zones': 'Bè, Tokoin, Adidogomé, Agoè, Kégué, Hédzranawoé',
      'horaires': 'Du lundi au samedi, de 8h à 20h',
      'numero_mixx': '+22890000000',
    });
  });

  Future<void> ecran(WidgetTester tester, String nom, Widget page,
      {int onglet = -1, void Function(BuildContext context)? feuille}) async {
    tester.view.physicalSize = _taille * 2;
    tester.view.devicePixelRatio = 2;
    // Barre d'état en haut et barre de gestes en bas, comme sur l'Infinix.
    tester.view.padding = const FakeViewPadding(top: 64, bottom: 40);
    tester.view.viewPadding = const FakeViewPadding(top: 64, bottom: 40);
    addTearDown(tester.view.reset);

    final erreurs = <String>[];
    final ancien = FlutterError.onError;
    FlutterError.onError = (d) => erreurs.add(d.exceptionAsString().split('\n').first);

    await tester.pumpWidget(RepaintBoundary(
      key: _cadre,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: onglet < 0
            ? page
            : Scaffold(extendBody: true, body: page, bottomNavigationBar: AppNavBar(index: onglet, onTap: (_) {})),
      ),
    ));
    // Laisse la base locale se charger.
    Future<void> attendre() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await attendre();
    // Fenêtre du bas ouverte par-dessus l'écran (Partager, Encaisser…).
    if (feuille != null) {
      feuille(tester.element(find.byType(Scaffold).first));
      await attendre();
      await tester.pump(const Duration(milliseconds: 400));
    }

    if (_captures) {
      final boite = _cadre.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boite.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/ecrans/$nom.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    FlutterError.onError = ancien;
    await tester.pumpWidget(const SizedBox());
    // Les requêtes de la base locale se ferment avec un court délai.
    await tester.pump(const Duration(seconds: 1));
    expect(erreurs, isEmpty, reason: 'Erreurs d\'affichage sur « $nom »');
  }

  testWidgets('1 Accueil', (t) => ecran(t, '1_accueil', const AccueilPage(), onglet: 0));
  testWidgets('2 Commandes', (t) => ecran(t, '2_commandes', const CommandesPage(), onglet: 1));
  testWidgets('3 Catalogue', (t) => ecran(t, '3_catalogue', const CataloguePage(), onglet: 2));
  testWidgets('4 Clientes', (t) => ecran(t, '4_clientes', const ClientesPage(), onglet: 3));
  testWidgets('5 Fiche cliente', (t) => ecran(t, '5_fiche_cliente', const FicheClientePage(clienteId: 'k1')));
  testWidgets('6 Détail commande', (t) => ecran(t, '6_detail_commande', const CommandeDetailPage(commandeId: 'c1')));
  testWidgets('7 Nouvelle commande', (t) => ecran(t, '7_nouvelle_commande', const CommandeFormPage()));
  testWidgets('8 Nouveau produit', (t) => ecran(t, '8_nouveau_produit', const ProduitPage(categories: ['Robes', 'Hommes'])));
  testWidgets('9 Nouvelle cliente', (t) => ecran(t, '9_nouvelle_cliente', const ClientePage()));
  testWidgets('10 Profil', (t) => ecran(t, '10_profil', const ProfilPage()));
  testWidgets('11 Message de relance', (t) => ecran(t, '11_relance', const MessageRelancePage()));
  testWidgets('12 Changer PIN', (t) => ecran(t, '12_pin', const ChangerPinPage()));
  testWidgets('13 Donner mon avis', (t) => ecran(t, '13_avis', const AvisPage()));
  testWidgets('16 Changer de numéro', (t) => ecran(t, '16_numero', const ChangerNumeroPage()));
  testWidgets('17 Questions fréquentes', (t) => ecran(t, '17_questions', const QuestionsPage()));
  testWidgets('14 Image de statut', (t) => ecran(t, '14_image_statut', const ImageStatutPage()));
  testWidgets('15 Animation d\'ouverture (fin)', (t) async {
    t.view.physicalSize = _taille * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    var finie = false;
    await t.pumpWidget(RepaintBoundary(
      key: _cadre,
      child: MaterialApp(theme: buildTheme(), home: IntroAnimee(onFinie: () => finie = true)),
    ));
    // Les images se chargent pour de vrai, puis l'animation (2,1 s) va au bout.
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(finie, isTrue);
    if (_captures) {
      final boite = _cadre.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await t.runAsync(() async {
        final image = await boite.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('build/ecrans/15_intro.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
  });

  // Fenêtres du bas, ouvertes depuis un onglet (leur hauteur est limitée par défaut).
  const fond = AccueilPage();
  testWidgets('20 Partager mon menu', (t) => ecran(t, '20_partager', fond, onglet: 0, feuille: ouvrirPartageMenu));
  testWidgets('21 Encaisser', (t) => ecran(t, '21_encaisser', fond, onglet: 0, feuille: ouvrirEncaisser));
  testWidgets('22 Choisir la cliente', (t) => ecran(t, '22_choisir_cliente', fond, onglet: 0, feuille: choisirCliente));
  testWidgets('23 Relances', (t) => ecran(t, '23_relances', fond, onglet: 0, feuille: ouvrirRelances));
  testWidgets('24 Photo', (t) => ecran(t, '24_photo', fond, onglet: 0, feuille: (c) => choisirPhoto(c, retirable: true)));
}
