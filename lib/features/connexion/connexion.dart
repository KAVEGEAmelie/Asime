import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/base_locale.dart';
import '../../data/photos.dart';
import '../../data/synchro.dart';
import '../../shared/format.dart';
import '../notifications/notifications.dart';
import '../notifications/push.dart';
import 'coffre.dart';

/// Où en est la vendeuse dans le parcours de connexion (cahier §4).
enum EtatConnexion {
  bienvenue, // 4.1, premier lancement
  deconnectee, // 4.2, connexion avec Google
  sansBoutique, // 4.4
  pinACreer, // 4.5, première fois
  pinOublie, // nouvelle connexion Google (même compte) avant un nouveau PIN
  verrouillee, // 4.5, à l'ouverture
  ouverte,
}

/// Identifiant « Web » du client OAuth Google (console Google Cloud), le même que dans Supabase.
/// Lancer avec : flutter run --dart-define-from-file=env.json
const _googleClientWeb = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

/// La vendeuse a fermé la fenêtre Google : rien à afficher.
class ConnexionAnnulee implements Exception {
  const ConnexionAnnulee();
}

/// Erreur à afficher telle quelle à la vendeuse.
class ErreurConnexion implements Exception {
  const ErreurConnexion(this.message);
  final String message;
}

String messageErreur(Object e) {
  if (e is ErreurConnexion) return e.message;
  if (e is AuthRetryableFetchException || e is IOException || _erreurReseau(e)) {
    return 'Pas de connexion internet. Réessaie quand tu as du réseau.';
  }
  if (e is AuthException && e.statusCode == '429') return 'Trop de demandes. Réessaie dans quelques minutes.';
  if (e is AuthException && e.code == 'provider_disabled') {
    debugPrint('Connexion Google désactivée dans Supabase : $e');
    return 'La connexion Google n\'est pas encore activée. Réessaie plus tard.';
  }
  debugPrint('Erreur inattendue : $e');
  return 'Une erreur est survenue. Réessaie.';
}

/// Les requêtes vers la base échouent sans réseau avec une erreur du client HTTP.
bool _erreurReseau(Object e) {
  final texte = e.toString();
  return texte.contains('ClientException') || texte.contains('SocketException') || texte.contains('Failed host lookup');
}

/// État de connexion de l'appli. Le routeur l'écoute pour choisir l'écran.
class Connexion extends ChangeNotifier with WidgetsBindingObserver {
  Connexion._();
  static final instance = Connexion._();

  static const maxEssaisPin = 5;
  static const delaiVerrouillage = Duration(minutes: 5);

  EtatConnexion etat = EtatConnexion.bienvenue;

  /// Boutique de la vendeuse (gardée dans le coffre pour fonctionner hors ligne,
  /// en attendant la base locale Drift).
  Map<String, dynamic>? boutique;

  bool biometrieActive = false;

  late SharedPreferences _prefs;
  bool _pinDefini = false;
  bool _googlePret = false;
  DateTime? _miseEnArrierePlan;
  final _localAuth = LocalAuthentication();

  SupabaseClient get _supabase => Supabase.instance.client;

  Future<void> demarrer() async {
    _prefs = await SharedPreferences.getInstance();
    _pinDefini = await Coffre.pinDefini();
    biometrieActive = await Coffre.lire('biometrie') == '1';
    final cache = await Coffre.lire('boutique');
    boutique = cache == null ? null : jsonDecode(cache) as Map<String, dynamic>;

    if (_supabase.auth.currentSession != null && boutique == null) {
      try {
        await _chargerBoutique();
      } catch (_) {
        // Sans réseau : l'écran « Créer ma boutique » réessaiera.
      }
    }

    etat = _etatDeBase();
    if (etat == EtatConnexion.ouverte) {
      etat = _prefs.getBool('pin_oublie') == true ? EtatConnexion.pinOublie : EtatConnexion.verrouillee;
    }

    WidgetsBinding.instance.addObserver(this);
    _supabase.auth.onAuthStateChange.listen((evenement) {
      if (evenement.event == AuthChangeEvent.signedOut) _oublierTout();
    });
  }

  EtatConnexion _etatDeBase() {
    if (_supabase.auth.currentSession == null) {
      return _prefs.getBool('bienvenue_vue') == true ? EtatConnexion.deconnectee : EtatConnexion.bienvenue;
    }
    if (boutique == null) return EtatConnexion.sansBoutique;
    if (!_pinDefini) return EtatConnexion.pinACreer;
    return EtatConnexion.ouverte;
  }

  void _changer(EtatConnexion nouvel) {
    etat = nouvel;
    notifyListeners();
  }

  // ---------- 4.1 Bienvenue ----------

  Future<void> bienvenueVue() async {
    await _prefs.setBool('bienvenue_vue', true);
    if (etat == EtatConnexion.bienvenue) _changer(EtatConnexion.deconnectee);
  }

  // ---------- 4.2 Connexion avec le compte Google ----------

  /// Gratuit et sans SMS : le téléphone Android a déjà un compte Google.
  /// Après « Code oublié », il faut le même compte qu'avant.
  Future<void> connecterAvecGoogle() async {
    if (_googleClientWeb.isEmpty) {
      throw const ErreurConnexion('Connexion Google pas encore configurée (GOOGLE_WEB_CLIENT_ID manque).');
    }
    final google = GoogleSignIn.instance;
    if (!_googlePret) {
      await google.initialize(serverClientId: _googleClientWeb);
      _googlePret = true;
    }

    final GoogleSignInAccount compte;
    try {
      compte = await google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled || e.code == GoogleSignInExceptionCode.interrupted) {
        throw const ConnexionAnnulee();
      }
      debugPrint('Connexion Google refusée : ${e.code} ${e.description}');
      throw const ErreurConnexion("La connexion Google n'a pas marché. Réessaie.");
    }
    final jeton = compte.authentication.idToken;
    if (jeton == null) throw const ErreurConnexion("La connexion Google n'a pas marché. Réessaie.");

    if (etat == EtatConnexion.pinOublie) {
      // Vérifié avant de toucher à la session : avec un autre compte, on ne déconnecte pas
      // la vendeuse (ses changements non envoyés seraient effacés) et on n'ouvre rien.
      final attendu = _supabase.auth.currentUser?.email?.toLowerCase();
      if (attendu != null && compte.email.toLowerCase() != attendu) {
        await google.signOut();
        throw ErreurConnexion('Utilise le même compte Google que d\'habitude ($attendu).');
      }
    }

    await _supabase.auth.signInWithIdToken(provider: OAuthProvider.google, idToken: jeton);

    if (etat == EtatConnexion.pinOublie) {
      await Coffre.effacerPin();
      await _prefs.remove('pin_oublie');
      _pinDefini = false;
    }
    await _prefs.setBool('bienvenue_vue', true);
    await _chargerBoutique();
    _changer(_etatDeBase());
    Synchro.instance.synchroniser();
    if (boutique != null) abonnement();
  }

  /// Identifiant de la boutique, pour les écritures dans la base locale.
  String get boutiqueId => boutique!['id'] as String;

  Future<void> _chargerBoutique() async {
    final ligne = await _supabase.from('boutiques').select().maybeSingle();
    await _memoriserBoutique(ligne);
  }

  Future<void> _memoriserBoutique(Map<String, dynamic>? ligne) async {
    boutique = ligne;
    if (ligne == null) {
      await Coffre.effacer('boutique');
    } else {
      await Coffre.ecrire('boutique', jsonEncode(ligne));
    }
  }

  // ---------- 4.4 Créer ma boutique ----------

  /// Le lien du menu est-il libre ?
  /// Les anciens liens d'une autre boutique restent réservés 90 jours (supabase/006).
  Future<bool> lienDisponible(String slug) async {
    try {
      return await _supabase.rpc('lien_disponible', params: {'p_slug': slug}) as bool;
    } on PostgrestException catch (e) {
      // Fonction absente (006 pas encore appliqué) : ancienne vérification par la vue.
      if (e.code != 'PGRST202') rethrow;
      final ligne = await _supabase.from('menu_boutiques').select('slug').eq('slug', slug).maybeSingle();
      return ligne == null;
    }
  }

  Future<void> creerBoutique(Map<String, dynamic> champs) async {
    try {
      final ligne = await _supabase
          .from('boutiques')
          .insert({...champs, 'owner_id': _supabase.auth.currentUser!.id})
          .select()
          .single();
      await _memoriserBoutique(ligne);
    } on PostgrestException catch (e) {
      if (e.code == '23505' && e.message.contains('slug')) {
        throw const ErreurConnexion('Ce lien de menu est déjà pris.');
      }
      if (e.code == '23505') {
        // Une boutique existe déjà pour ce compte : on la reprend.
        await _chargerBoutique();
      } else {
        rethrow;
      }
    }
    abonnement(); // l'essai de 30 jours vient d'être créé par le serveur
    _changer(_etatDeBase());
  }

  // ---------- 4.5 Code PIN ----------

  int get essaisPinRestants => maxEssaisPin - (_prefs.getInt('essais_pin') ?? 0);

  Future<bool> biometrieDisponible() async {
    try {
      return await _localAuth.canCheckBiometrics && (await _localAuth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> creerPin(String pin, {required bool biometrie}) async {
    await Coffre.enregistrerPin(pin);
    _pinDefini = true;
    await activerBiometrie(biometrie);
    await _prefs.remove('essais_pin');
    _changer(EtatConnexion.ouverte);
  }

  Future<void> activerBiometrie(bool active) async {
    biometrieActive = active;
    await Coffre.ecrire('biometrie', active ? '1' : '0');
  }

  /// Vrai si le PIN est bon. Après 5 erreurs : retour obligatoire au code SMS.
  Future<bool> verifierPin(String pin) async {
    if (await Coffre.pinCorrect(pin)) {
      await _prefs.remove('essais_pin');
      _changer(EtatConnexion.ouverte);
      return true;
    }
    final essais = (_prefs.getInt('essais_pin') ?? 0) + 1;
    await _prefs.setInt('essais_pin', essais);
    if (essais >= maxEssaisPin) await pinOublie();
    return false;
  }

  Future<void> deverrouillerParBiometrie() async {
    try {
      final ok = await _localAuth.authenticate(
        localizedReason: 'Ouvre Asime',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
      if (ok) {
        await _prefs.remove('essais_pin');
        _changer(EtatConnexion.ouverte);
      }
    } catch (_) {
      // Annulé ou indisponible : la vendeuse tape son PIN.
    }
  }

  /// « Code oublié » : nouvelle connexion Google avec le même compte, puis un nouveau PIN.
  Future<void> pinOublie() async {
    await _prefs.remove('essais_pin');
    // Gardé même si l'appli est fermée : pas de nouveaux essais sans reconnexion Google.
    await _prefs.setBool('pin_oublie', true);
    _changer(EtatConnexion.pinOublie);
  }

  // ---------- Verrouillage après 5 minutes en arrière-plan ----------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      _miseEnArrierePlan ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final depuis = _miseEnArrierePlan;
      _miseEnArrierePlan = null;
      if (etat == EtatConnexion.ouverte && depuis != null && DateTime.now().difference(depuis) >= delaiVerrouillage) {
        _changer(EtatConnexion.verrouillee);
      }
    }
  }

  /// Tests d'écran : une boutique ouverte, sans serveur.
  @visibleForTesting
  Future<void> ouvrirPourTests(Map<String, dynamic> boutiqueDeTest) async {
    _prefs = await SharedPreferences.getInstance();
    boutique = boutiqueDeTest;
    etat = EtatConnexion.ouverte;
  }

  // ---------- 10. Profil ----------

  /// Adresse du compte Google avec lequel la vendeuse se connecte.
  String? get compteConnexion {
    final email = _supabase.auth.currentUser?.email;
    return email == null || email.isEmpty ? null : email;
  }

  /// Modifie la boutique sur le serveur (réseau nécessaire), puis la garde en cache.
  Future<void> modifierBoutique(Map<String, dynamic> champs) async {
    try {
      final ligne = await _supabase.from('boutiques').update(champs).eq('id', boutiqueId).select().single();
      await _memoriserBoutique(ligne);
      notifyListeners();
    } on PostgrestException catch (e) {
      if (e.code == '23505' && e.message.contains('slug')) {
        throw const ErreurConnexion('Ce lien de menu est déjà pris.');
      }
      rethrow;
    }
  }

  /// Nouveau nom de boutique : le lien du menu suit, avec un chiffre s'il est déjà pris
  /// (« chez-afi-2 »). Si le nom ne donne pas de lien valable, le lien ne change pas.
  Future<void> renommerBoutique(String nom) async {
    final actuel = boutique!['slug'] as String;
    final base = lienDepuisNom(nom);
    var lien = base;
    if (base.length < 3) {
      lien = actuel;
    } else {
      final racine = base.length > 36 ? base.substring(0, 36).replaceAll(RegExp(r'-+$'), '') : base;
      for (var n = 2; lien != actuel && !await lienDisponible(lien); n++) {
        if (n > 50) throw const ErreurConnexion('Impossible de trouver un lien libre. Change un peu le nom.');
        lien = '$racine-$n';
      }
    }
    await modifierBoutique({'nom': nom, if (lien != actuel) 'slug': lien});
  }

  /// Faux si l'ancien PIN est mauvais.
  Future<bool> changerPin(String ancien, String nouveau) async {
    if (!await Coffre.pinCorrect(ancien)) return false;
    await Coffre.enregistrerPin(nouveau);
    return true;
  }

  /// Offre en cours et sa date de fin (fin nulle = Gratuit, sans échéance).
  /// La dernière réponse est gardée pour l'affichage hors ligne.
  Future<({String offre, DateTime? fin})> abonnement() async {
    try {
      final maintenant = DateTime.now().toUtc().toIso8601String();
      final ligne = await _supabase
          .from('abonnements')
          .select('offre, fin')
          .lte('debut', maintenant)
          .gte('fin', maintenant)
          .order('fin', ascending: false)
          .limit(1)
          .maybeSingle()
          // Réseau lent ou coupé : on garde l'offre connue plutôt que d'attendre sans fin.
          .timeout(const Duration(seconds: 10));
      await _prefs.setString('abonnement', jsonEncode(ligne ?? {'offre': 'gratuit'}));
    } catch (e) {
      debugPrint('Abonnement non lu : $e');
    }
    return abonnementConnu;
  }

  /// Dernier abonnement lu, sans réseau. Échu, il redevient Gratuit (cahier §10.4).
  ({String offre, DateTime? fin}) get abonnementConnu {
    final cache = jsonDecode(_prefs.getString('abonnement') ?? '{"offre":"gratuit"}') as Map<String, dynamic>;
    final fin = cache['fin'] == null ? null : DateTime.parse(cache['fin'] as String);
    if (fin != null && fin.isBefore(DateTime.now())) return (offre: 'gratuit', fin: null);
    return (offre: cache['offre'] as String, fin: fin);
  }

  /// Efface le compte, la boutique et toutes ses données (cahier §10.2).
  Future<void> supprimerCompte() async {
    final stockage = _supabase.storage.from(Photos.bucket);
    final fichiers = await stockage.list(path: boutiqueId);
    if (fichiers.isNotEmpty) {
      await stockage.remove([for (final f in fichiers) '$boutiqueId/${f.name}']);
    }
    await _supabase.rpc('supprimer_mon_compte');
    // Le compte n'existe plus sur le serveur : on ferme la session sur le téléphone seulement.
    await _supabase.auth.signOut(scope: SignOutScope.local);
  }

  // ---------- Déconnexion ----------

  /// Les changements non envoyés partent d'abord ; sans réseau, la déconnexion est bloquée (cahier §10.2).
  Future<void> deconnecter() async {
    if (!await Synchro.instance.toutEstEnvoye()) {
      throw const ErreurConnexion('Des changements ne sont pas encore envoyés. Reconnecte-toi à internet puis réessaie.');
    }
    // Avant la fin de la session : ce téléphone ne doit plus recevoir les commandes de la boutique.
    await Push.instance.desinscrire();
    await _supabase.auth.signOut();
  }

  Future<void> _oublierTout() async {
    // À la prochaine connexion, Google propose de nouveau le choix du compte.
    if (_googlePret) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (e) {
        debugPrint('Déconnexion Google : $e');
      }
    }
    await Coffre.effacerPin();
    await Coffre.effacer('biometrie');
    await _memoriserBoutique(null);
    await BaseLocale.instance.toutEffacer();
    await Photos.instance.toutEffacer();
    await Notifications.instance.toutEffacer();
    await Push.instance.oublierLocalement();
    await _prefs.remove('pin_oublie');
    await _prefs.remove('abonnement');
    _pinDefini = false;
    biometrieActive = false;
    _changer(_etatDeBase());
  }
}
