// Captures des vrais écrans pour la documentation (docs/Asime — Écrans de l'appli.pdf).
// Boutique de démonstration « Les Crêpes d'Afi », sans ombres (le rendu de test ne sait
// pas les flouter). Lancer avec : DOC=1 flutter test test/captures_doc_test.dart
// Les images vont dans build/doc/.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:asime/app/theme.dart';
import 'package:asime/data/base_locale.dart';
import 'package:asime/features/accueil/accueil_page.dart';
import 'package:asime/features/catalogue/catalogue_page.dart';
import 'package:asime/features/catalogue/image_statut_page.dart';
import 'package:asime/features/catalogue/partage_menu.dart';
import 'package:asime/features/catalogue/produit_page.dart';
import 'package:asime/features/clientes/clientes_page.dart';
import 'package:asime/features/clientes/encaisser.dart';
import 'package:asime/features/clientes/fiche_cliente_page.dart';
import 'package:asime/features/commandes/commande_detail_page.dart';
import 'package:asime/features/commandes/commande_form_page.dart';
import 'package:asime/features/commandes/commandes_page.dart';
import 'package:asime/features/connexion/bienvenue_page.dart';
import 'package:asime/features/connexion/connexion.dart';
import 'package:asime/features/intro/intro_animee.dart';
import 'package:asime/features/profil/avis_page.dart';
import 'package:asime/features/profil/profil_page.dart';
import 'package:asime/features/visite/visite_guidee.dart';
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

final _doc = Platform.environment['DOC'] == '1';
const _taille = Size(360, 780);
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
  await charger('MaterialIcons', ['$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

final _maintenant = DateTime.now().toUtc();
DateTime _ilYa({int jours = 0, int heures = 0, int minutes = 0}) =>
    _maintenant.subtract(Duration(days: jours, hours: heures, minutes: minutes));

Future<void> _remplir(BaseLocale base) async {
  var pos = 0;
  Future<void> produit(String id, String nom, int prix, String cat, {bool dispo = true, String? desc}) =>
      base.into(base.produits).insert(ProduitsCompanion.insert(
            id: Value(id), boutiqueId: 'b1', nom: nom, prix: prix, categorie: Value(cat), description: Value(desc),
            disponible: Value(dispo), position: Value(pos++), aEnvoyer: const Value(false)));
  await produit('p1', 'Crêpe chocolat', 1000, 'Crêpes', desc: 'Nutella maison');
  await produit('p2', 'Crêpe banane', 800, 'Crêpes');
  await produit('p3', 'Gaufre nature', 400, 'Gaufres');
  await produit('p4', 'Jus bissap', 500, 'Jus', desc: 'Frais, peu sucré');
  await produit('p5', 'Jus ananas', 500, 'Jus');
  await produit('p6', 'Crêpe salée poulet', 1500, 'Crêpes', dispo: false);

  Future<void> cliente(String id, String nom, String tel, int jours) => base.into(base.clientes).insert(
      ClientesCompanion.insert(id: Value(id), boutiqueId: 'b1', nom: nom, telephone: Value(tel),
          createdAt: Value(_ilYa(jours: jours)), aEnvoyer: const Value(false)));
  await cliente('k1', 'Kossiwa', '+22890123456', 120);
  await cliente('k2', 'Yawa', '+22891234567', 60);
  await cliente('k3', 'Akouvi', '+22892345678', 30);
  await cliente('k4', 'Mawuena', '+22893456789', 20);
  await cliente('k5', 'Ama', '+22897654321', 15);

  var n = 0;
  const numeros = ['A7K2', 'B3XM', 'C9QT', 'D4HW', 'E6PR', 'F2ZN', 'G8LV', 'H5JD', 'J3SC', 'K7FB', 'L4MX', 'M9RA'];
  Future<String> commande(String? cliente, List<(String, String, int, int)> lignes,
      {String statut = 'en_attente', String remise = 'livraison', String? adresse, required DateTime quand,
      String prevu = 'plus_tard', String? note}) async {
    final id = 'c${n++}';
    final total = lignes.fold(0, (t, l) => t + l.$3 * l.$4);
    await base.into(base.commandes).insert(CommandesCompanion.insert(
          id: Value(id), boutiqueId: 'b1', clienteId: Value(cliente), statut: Value(statut), remise: Value(remise),
          adresse: Value(adresse), total: Value(total), numero: Value(numeros[n - 1]), note: Value(note),
          paiementPrevu: Value(prevu), createdAt: Value(quand), aEnvoyer: const Value(false)));
    for (final (pid, nom, prix, q) in lignes) {
      await base.into(base.lignesCommande).insert(LignesCommandeCompanion.insert(
            boutiqueId: 'b1', commandeId: id, produitId: Value(pid), nomProduit: nom, quantite: q, prixUnitaire: prix,
            aEnvoyer: const Value(false)));
    }
    return id;
  }

  Future<void> paiement(String? commande, String? cliente, int montant, String moyen, DateTime quand) =>
      base.into(base.paiements).insert(PaiementsCompanion.insert(
            boutiqueId: 'b1', commandeId: Value(commande), clienteId: Value(cliente), montant: montant, moyen: moyen,
            payeLe: Value(quand), aEnvoyer: const Value(false)));

  // Aujourd'hui
  final c1 = await commande('k1', [('p1', 'Crêpe chocolat', 1000, 2), ('p4', 'Jus bissap', 500, 1)],
      adresse: 'Tokoin', quand: _ilYa(minutes: 12), note: 'Sans sucre sur le jus');
  await paiement(c1, 'k1', 2500, 'mixx', _ilYa(minutes: 10));
  await commande('k3', [('p3', 'Gaufre nature', 400, 4), ('p5', 'Jus ananas', 500, 2)],
      remise: 'retrait', quand: _ilYa(minutes: 25));
  await commande('k4', [('p1', 'Crêpe chocolat', 1000, 3)], statut: 'prete', adresse: 'Bè', quand: _ilYa(minutes: 50),
      prevu: 'cash_livraison');
  for (var i = 0; i < 6; i++) {
    final c = await commande(i.isEven ? 'k5' : null, [('p2', 'Crêpe banane', 800, 5), ('p4', 'Jus bissap', 500, 1)],
        statut: 'livree', remise: 'sur_place', quand: _ilYa(heures: 1 + i, minutes: 5));
    await paiement(c, i.isEven ? 'k5' : null, 4500, i.isEven ? 'cash' : 'moov', _ilYa(heures: 1 + i));
  }
  await paiement(null, null, 8000, 'cash', _ilYa(minutes: 5));
  // Dettes plus anciennes
  await commande('k2', [('p1', 'Crêpe chocolat', 1000, 5)], remise: 'retrait', quand: _ilYa(jours: 2), statut: 'livree');
  final k = await commande('k1', [('p2', 'Crêpe banane', 800, 5)], statut: 'livree', quand: _ilYa(jours: 2));
  await paiement(k, 'k1', 1000, 'cash', _ilYa(jours: 2));
  // Semaine passée (graphique)
  for (final (jours, montant) in [(1, 31800), (2, 22000), (3, 41000), (4, 18500), (5, 27000), (6, 33500)]) {
    await paiement(null, null, montant, 'cash', _ilYa(jours: jours, heures: 2));
  }
}

void main() {
  setUpAll(() async {
    if (!_doc) return;
    TestWidgetsFlutterBinding.ensureInitialized();
    debugDisableShadows = true;
    SharedPreferences.setMockInitialValues({'visite_vue': true, 'menu_partage': true});
    await initializeDateFormatting('fr');
    await _polices();
    await Supabase.initialize(
      url: 'http://localhost:54321',
      publishableKey: 'cle-de-test',
      authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
    );
    final base = BaseLocale(NativeDatabase.memory());
    BaseLocale.instance = base;
    await _remplir(base);
    await Connexion.instance.ouvrirPourTests({
      'id': 'b1',
      'nom': 'Les Crêpes d\'Afi',
      'slug': 'crepes-afi',
      'whatsapp': '+22890000000',
      'prenom': 'Afi',
      'activite': 'nourriture',
      'ville': 'Lomé',
      'zones': 'Bè, Tokoin, Adidogomé',
      'horaires': 'Ouvert jusqu\'à 20h',
      'description': 'Crêpes, gaufres et jus frais faits maison',
      'numero_mixx': '+22890000000',
      'numero_moov': '+22899000000',
    });
  });

  Future<void> attendre(WidgetTester t, {int fois = 6}) async {
    for (var i = 0; i < fois; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> photo(WidgetTester t, String nom) async {
    final boite = _cadre.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await t.runAsync(() async {
      final image = await boite.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/doc/$nom.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> ecran(WidgetTester t, String nom, Widget page,
      {int onglet = -1, Future<void> Function(WidgetTester t, BuildContext c)? ensuite}) async {
    t.view.physicalSize = _taille * 3;
    t.view.devicePixelRatio = 3;
    t.view.padding = const FakeViewPadding(top: 96, bottom: 60);
    t.view.viewPadding = const FakeViewPadding(top: 96, bottom: 60);
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(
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
    await attendre(t);
    if (ensuite != null) {
      await ensuite(t, t.element(find.byType(Scaffold).first));
      await attendre(t);
      await t.pump(const Duration(milliseconds: 500));
    }
    await photo(t, nom);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }

  final passer = !_doc;
  const accueil = AccueilPage();

  testWidgets('intro', skip: passer, (t) async {
    t.view.physicalSize = _taille * 3;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(
      key: _cadre,
      child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildTheme(), home: IntroAnimee(onFinie: () {})),
    ));
    await attendre(t, fois: 10);
    await t.pump(const Duration(seconds: 3));
    await photo(t, '01_ouverture');
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('bienvenue', skip: passer, (t) => ecran(t, '02_bienvenue', const BienvenuePage()));
  testWidgets('accueil', skip: passer, (t) => ecran(t, '03_accueil', accueil, onglet: 0));
  testWidgets('visite', skip: passer, (t) async {
    await ecran(t, '04_visite', accueil, onglet: 0, ensuite: (t, c) async {
      lancerVisite(c);
      await attendre(t);
      await t.tap(find.text('Commencer'));
      await t.pump(const Duration(milliseconds: 600));
    });
  });
  testWidgets('commandes', skip: passer, (t) => ecran(t, '05_commandes', const CommandesPage(), onglet: 1));
  testWidgets('detail', skip: passer, (t) => ecran(t, '06_detail_commande', const CommandeDetailPage(commandeId: 'c0')));
  testWidgets('nouvelle commande', skip: passer, (t) => ecran(t, '07_nouvelle_commande', const CommandeFormPage()));
  testWidgets('catalogue', skip: passer, (t) => ecran(t, '08_catalogue', const CataloguePage(), onglet: 2));
  testWidgets('produit', skip: passer,
      (t) => ecran(t, '09_nouveau_produit', const ProduitPage(categories: ['Crêpes', 'Gaufres', 'Jus'])));
  testWidgets('partager', skip: passer,
      (t) => ecran(t, '10_partager', accueil, onglet: 0, ensuite: (t, c) async {
        ouvrirPartageMenu(c);
      }));
  testWidgets('statut', skip: passer, (t) => ecran(t, '11_image_statut', const ImageStatutPage()));
  testWidgets('clientes', skip: passer, (t) => ecran(t, '12_clientes', const ClientesPage(), onglet: 3));
  testWidgets('fiche', skip: passer, (t) => ecran(t, '13_fiche_cliente', const FicheClientePage(clienteId: 'k2')));
  testWidgets('encaisser', skip: passer,
      (t) => ecran(t, '14_encaisser', accueil, onglet: 0, ensuite: (t, c) async {
        ouvrirEncaisser(c);
      }));
  testWidgets('relances', skip: passer,
      (t) => ecran(t, '15_relances', accueil, onglet: 0, ensuite: (t, c) async {
        ouvrirRelances(c);
      }));
  testWidgets('profil', skip: passer, (t) => ecran(t, '16_profil', const ProfilPage()));
  testWidgets('avis', skip: passer, (t) => ecran(t, '17_avis', const AvisPage()));
}
