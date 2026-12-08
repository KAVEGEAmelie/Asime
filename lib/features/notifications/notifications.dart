import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/router.dart';
import '../../data/calculs.dart';
import '../../data/donnees.dart';
import '../../data/synchro.dart';
import '../../shared/format.dart';
import '../commandes/import_menu.dart';
import '../connexion/connexion.dart';
import 'push.dart';

// ---------- Contenus et dates (fonctions pures, testées) ----------

/// « Aujourd'hui : 37 500 F · 4 commandes à encaisser » (cahier §10.3).
String texteResumeDuSoir(int caisse, int aEncaisser) {
  final fin = switch (aEncaisser) {
    0 => 'tout est encaissé',
    1 => '1 commande à encaisser',
    _ => '$aEncaisser commandes à encaisser',
  };
  return 'Aujourd\'hui : ${fcfa(caisse)} · $fin';
}

/// « 3 clientes te doivent depuis plus de 7 jours ».
String texteDettesAnciennes(int clientes) => clientes == 1
    ? '1 cliente te doit depuis plus de 7 jours'
    : '$clientes clientes te doivent depuis plus de 7 jours';

/// Prochain 20h00, heure de Lomé (UTC).
DateTime prochainSoir(DateTime maintenant) {
  final soir = DateTime.utc(maintenant.year, maintenant.month, maintenant.day, 20);
  return soir.isAfter(maintenant) ? soir : soir.add(const Duration(days: 1));
}

/// Prochain lundi à 9h00, heure de Lomé (UTC).
DateTime prochainLundi(DateTime maintenant) {
  var jour = DateTime.utc(maintenant.year, maintenant.month, maintenant.day, 9);
  while (jour.weekday != DateTime.monday || !jour.isAfter(maintenant)) {
    jour = jour.add(const Duration(days: 1));
  }
  return jour;
}

/// Nombre de clientes dont la dette aura plus de 7 jours à la date donnée.
int dettesAnciennesAu(Instantane d, DateTime date) {
  final comptes = Comptes(commandes: d.commandes, paiements: d.paiements, maintenant: date);
  return d.clientes.where((c) => comptes.detteAncienne(c.id)).length;
}

// ---------- Notifications du téléphone ----------

/// Cahier §10.3. Les notifications sont programmées sur le téléphone, à partir des données
/// locales : elles s'affichent même sans internet, et sont reprogrammées à chaque changement.
/// « Commande reçue du menu » arrive par Firebase, même appli fermée (push.dart) ;
/// sans Firebase, elle est vérifiée quand l'appli est ouverte.
class Notifications with WidgetsBindingObserver {
  Notifications._();
  static final instance = Notifications._();

  static const cleCommandes = 'notif_commandes';
  static const cleResume = 'notif_resume';
  static const cleDettes = 'notif_dettes';

  static const _idResume = 1, _idDettes = 2, _idFinBientot = 3, _idFinJour = 4, _idPanier = 100;

  /// Paniers du menu en attente d'import : compteur du bouton et de la cloche.
  final paniers = ValueNotifier<int>(0);

  final _plugin = FlutterLocalNotificationsPlugin();
  late SharedPreferences _prefs;
  bool _pret = false;
  Timer? _attente;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'asime_rappels',
      'Rappels Asime',
      channelDescription: 'Commandes reçues, résumé du soir, dettes anciennes, abonnement',
      importance: Importance.defaultImportance,
      icon: 'ic_notification',
      color: Color(0xFFA3195B),
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Canal à part pour les commandes : il sonne, et la vendeuse peut le régler seul.
  /// Même identifiant dans la fonction serveur notifier-commande et AndroidManifest.xml.
  static const _canalCommandes = AndroidNotificationChannel(
    'asime_commandes',
    'Nouvelles commandes',
    description: 'Commandes reçues sur ton menu',
    importance: Importance.high,
  );

  static const _detailsCommande = NotificationDetails(
    android: AndroidNotificationDetails(
      'asime_commandes',
      'Nouvelles commandes',
      channelDescription: 'Commandes reçues sur ton menu',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_notification',
      color: Color(0xFFA3195B),
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> demarrer() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        // Toucher une alerte de commande ouvre l'onglet Commandes.
        onDidReceiveNotificationResponse: (reponse) {
          if (reponse.payload == 'commandes') appRouter.go('/commandes');
        },
      );
      // Créé tout de suite : les alertes Firebase l'utilisent même appli fermée.
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_canalCommandes);
      _pret = true;
    } catch (e) {
      debugPrint('Notifications indisponibles : $e');
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    Donnees.instance.addListener(_donneesChangees);
    _donneesChangees();
    // Les commandes du menu sont créées par le serveur : appli ouverte, on les ramène
    // toutes les 2 minutes (la synchronisation vérifie ensuite les nouvelles commandes).
    Timer.periodic(const Duration(minutes: 2), (_) => Synchro.instance.synchroniser());
    unawaited(verifierPaniers());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(Synchro.instance.synchroniser());
  }

  /// Demande l'autorisation une seule fois, après la visite guidée.
  Future<void> demanderAutorisation() async {
    if (!_pret || _prefs.getBool('notif_demandee') == true) return;
    await _prefs.setBool('notif_demandee', true);
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('Autorisation des notifications : $e');
    }
    await planifier();
  }

  bool active(String cle) => !_pret || (_prefs.getBool(cle) ?? true);

  Future<void> changer(String cle, bool valeur) async {
    if (!_pret) return;
    await _prefs.setBool(cle, valeur);
    await planifier();
  }

  /// Les données changent souvent d'un coup (synchronisation) : on regroupe.
  void _donneesChangees() {
    _attente?.cancel();
    _attente = Timer(const Duration(seconds: 3), planifier);
  }

  Future<void> _programmer(int id, DateTime quand, String titre, String texte) => _plugin.zonedSchedule(
        id: id,
        scheduledDate: tz.TZDateTime.utc(quand.year, quand.month, quand.day, quand.hour),
        title: titre,
        body: texte,
        notificationDetails: _details,
        // Pas d'alarme exacte : Android l'envoie à quelques minutes près, sans autorisation spéciale.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );

  /// Reprogramme le résumé du soir, les dettes du lundi et la fin d'abonnement.
  Future<void> planifier() async {
    if (!_pret || Connexion.instance.boutique == null || !Donnees.instance.charge) return;
    final n = DateTime.now().toUtc();
    final d = Donnees.instance.actuel;
    final comptes = d.comptes;
    try {
      for (final id in [_idResume, _idDettes, _idFinBientot, _idFinJour]) {
        await _plugin.cancel(id: id);
      }

      if (active(cleResume) && d.commandes.isNotEmpty) {
        final soir = prochainSoir(n);
        final aujourdhui = soir.day == n.day;
        await _programmer(
          _idResume,
          soir,
          'Ta journée sur Asime',
          aujourdhui
              ? texteResumeDuSoir(comptes.caisse(n), comptes.aEncaisser(n).length)
              : 'Ouvre Asime pour voir ta caisse du jour.',
        );
      }

      if (active(cleDettes)) {
        final lundi = prochainLundi(n);
        final nombre = dettesAnciennesAu(d, lundi);
        if (nombre > 0) await _programmer(_idDettes, lundi, 'À relancer', texteDettesAnciennes(nombre));
      }

      // Fin d'abonnement : toujours activée (cahier §10.3).
      final fin = Connexion.instance.abonnementConnu.fin?.toUtc();
      if (fin != null) {
        final jour = DateTime.utc(fin.year, fin.month, fin.day, 9);
        final avant = jour.subtract(const Duration(days: 3));
        if (avant.isAfter(n)) {
          await _programmer(_idFinBientot, avant, 'Ton abonnement', 'Ton offre se termine dans 3 jours.');
        }
        if (jour.isAfter(n)) {
          await _programmer(_idFinJour, jour, 'Ton abonnement', 'Ton offre se termine aujourd\'hui.');
        }
      }
    } catch (e) {
      debugPrint('Notifications non programmées : $e');
    }
  }

  /// Signale les commandes reçues du menu depuis la dernière vérification, et compte
  /// les anciens paniers restés à importer. Sans réseau, rien ne change.
  Future<void> verifierPaniers() async {
    if (!_pret || Connexion.instance.boutique == null) return;
    final List<PanierMenu> liste;
    try {
      // Depuis supabase/008, chaque panier devient aussitôt une commande : on regarde les récents.
      final depuis = DateTime.now().toUtc().subtract(const Duration(days: 2)).toIso8601String();
      final lignes = await Supabase.instance.client
          .from('paniers_menu')
          .select()
          .gte('created_at', depuis)
          .order('created_at', ascending: false)
          .limit(50);
      liste = [for (final l in lignes) PanierMenu.depuis(l)];
      paniers.value = (await paniersAImporter()).length;
    } catch (e) {
      debugPrint('Paniers non vérifiés : $e');
      return;
    }

    // Premier passage : les paniers déjà là ne sont pas « nouveaux ».
    final premiereFois = !_prefs.containsKey('paniers_vus');
    final vus = {...?_prefs.getStringList('paniers_vus')};
    final nouveaux = [for (final p in liste) if (!vus.contains(p.id)) p];
    if (nouveaux.isEmpty && !premiereFois) return;
    await _prefs.setStringList('paniers_vus', [for (final p in liste) p.id]);
    // Avec Firebase, l'alerte est déjà arrivée (même appli fermée) : pas de doublon.
    if (premiereFois || !active(cleCommandes) || Push.instance.actif) return;
    for (final p in nouveaux) {
      await _montrerCommande('Nouvelle commande', 'Nouvelle commande de ${p.prenom} · ${fcfa(p.total)}', p.id);
    }
  }

  /// Alerte Firebase reçue appli ouverte (Android ne l'affiche pas lui-même dans ce cas).
  Future<void> afficherCommande({required String titre, required String texte, String? panierId}) async {
    if (!_pret) return;
    if (panierId != null) {
      final vus = {...?_prefs.getStringList('paniers_vus'), panierId};
      await _prefs.setStringList('paniers_vus', vus.toList());
    }
    if (!active(cleCommandes)) return;
    await _montrerCommande(titre, texte, panierId ?? texte);
  }

  Future<void> _montrerCommande(String titre, String texte, String cle) async {
    try {
      await _plugin.show(
        id: _idPanier + cle.hashCode.abs() % 100000,
        title: titre,
        body: texte,
        notificationDetails: _detailsCommande,
        payload: 'commandes',
      );
    } catch (e) {
      debugPrint('Notification de commande : $e');
    }
  }

  /// À la déconnexion : plus aucun rappel pour cette boutique.
  Future<void> toutEffacer() async {
    paniers.value = 0;
    if (!_pret) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('Notifications non annulées : $e');
    }
    await _prefs.remove('paniers_vus');
  }
}
