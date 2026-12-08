import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/router.dart';
import '../../data/synchro.dart';
import '../connexion/connexion.dart';
import 'notifications.dart';

/// Projet Firebase (console Firebase > Paramètres du projet > Vos applications > Android).
/// Lancer avec : flutter run --dart-define-from-file=env.json
const _firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
const _firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
const _firebaseSenderId = String.fromEnvironment('FIREBASE_SENDER_ID');
const _firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

/// « Nouvelle commande » même appli fermée (cahier §10.3), avec Firebase Cloud Messaging (gratuit).
///
/// Une commande du menu crée une ligne dans paniers_menu ; le serveur appelle alors la fonction
/// notifier-commande (supabase/009), qui envoie l'alerte aux téléphones de la boutique.
/// Appli fermée ou en arrière-plan, Android l'affiche lui-même ; appli ouverte, on l'affiche ici.
/// Sans configuration Firebase, l'appli garde la vérification toutes les 2 minutes (appli ouverte).
class Push {
  Push._();
  static final instance = Push._();

  /// Vrai quand ce téléphone est inscrit : la vérification des paniers n'affiche plus rien
  /// elle-même, pour ne pas montrer deux fois la même commande.
  bool get actif => _inscritPour != null;

  bool _pret = false;
  String? _inscritPour;
  String? _jeton;

  static bool get configure =>
      _firebaseApiKey.isNotEmpty && _firebaseAppId.isNotEmpty && _firebaseSenderId.isNotEmpty && _firebaseProjectId.isNotEmpty;

  Future<void> demarrer() async {
    if (!configure) {
      debugPrint('Alertes Firebase non configurées : vérification des commandes appli ouverte seulement.');
      return;
    }
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: _firebaseApiKey,
          appId: _firebaseAppId,
          messagingSenderId: _firebaseSenderId,
          projectId: _firebaseProjectId,
        ),
      );
      _pret = true;
    } catch (e) {
      debugPrint('Firebase indisponible : $e');
      return;
    }

    final fcm = FirebaseMessaging.instance;
    FirebaseMessaging.onMessage.listen(_alerteAppliOuverte);
    FirebaseMessaging.onMessageOpenedApp.listen(_ouvrirDepuisAlerte);
    // Identifiant d'installation Firebase (FID) : l'adresse de ce téléphone pour les alertes.
    // Il arrive ici après register(), et de nouveau s'il change.
    fcm.onRegistered.listen((fid) {
      _jeton = fid;
      _inscritPour = null;
      unawaited(_inscrire());
    });
    final depart = await fcm.getInitialMessage();
    if (depart != null) _ouvrirDepuisAlerte(depart);

    // Inscription dès qu'une boutique est ouverte (connexion, création, démarrage).
    Connexion.instance.addListener(() => unawaited(_inscrire()));
    await _demanderIdentifiant();
  }

  Future<void> _demanderIdentifiant() async {
    try {
      await FirebaseMessaging.instance.register();
    } catch (e) {
      // Sans réseau : nouvel essai au prochain changement de connexion.
      debugPrint('Inscription Firebase : $e');
    }
  }

  /// Relie ce téléphone à la boutique, côté serveur (une fois par boutique).
  Future<void> _inscrire() async {
    final boutique = Connexion.instance.boutique;
    if (!_pret || boutique == null || Supabase.instance.client.auth.currentSession == null) return;
    final boutiqueId = boutique['id'] as String;
    if (_inscritPour == boutiqueId) return;
    if (_jeton == null) {
      // onRegistered rappellera _inscrire quand l'identifiant sera là.
      await _demanderIdentifiant();
      return;
    }
    try {
      await Supabase.instance.client.rpc('enregistrer_appareil', params: {
        'p_jeton': _jeton,
        'p_plateforme': Platform.isIOS ? 'ios' : 'android',
      });
      _inscritPour = boutiqueId;
    } catch (e) {
      // Sans réseau : nouvel essai au prochain changement ou au prochain lancement.
      debugPrint('Alertes non activées : $e');
    }
  }

  /// À la déconnexion (session encore ouverte) : ce téléphone ne reçoit plus les commandes.
  Future<void> desinscrire() async {
    if (!_pret || _jeton == null) return;
    try {
      await Supabase.instance.client.rpc('oublier_appareil', params: {'p_jeton': _jeton});
    } catch (e) {
      debugPrint('Désinscription des alertes : $e');
    }
    await oublierLocalement();
  }

  /// Ce téléphone sort de Firebase : plus aucune alerte, même si le serveur garde l'ancienne adresse.
  /// Le prochain compte connecté refera register().
  Future<void> oublierLocalement() async {
    _inscritPour = null;
    if (!_pret) return;
    _jeton = null;
    try {
      await FirebaseMessaging.instance.unregister();
    } catch (e) {
      debugPrint('Désinscription Firebase : $e');
    }
  }

  void _alerteAppliOuverte(RemoteMessage message) {
    final alerte = message.notification;
    if (alerte != null) {
      unawaited(Notifications.instance.afficherCommande(
        titre: alerte.title ?? 'Nouvelle commande',
        texte: alerte.body ?? '',
        panierId: message.data['panier_id'] as String?,
      ));
    }
    unawaited(Synchro.instance.synchroniser());
  }

  void _ouvrirDepuisAlerte(RemoteMessage message) {
    if (message.data['type'] == 'commande') appRouter.go('/commandes');
  }
}
