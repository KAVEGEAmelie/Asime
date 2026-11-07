import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'base_locale.dart';
import 'photos.dart';

/// Dates au format ISO pour Supabase.
const serialiseur = ValueSerializer.defaults(serializeDateTimeValuesAsString: true);

/// Une table synchronisée : la table locale et la façon de lire une ligne reçue.
class _TableSynchro<D extends DataClass> {
  const _TableSynchro(this.table, this.depuisJson);

  final TableInfo<Table, D> table;
  final D Function(Map<String, dynamic> json) depuisJson;

  String get nom => table.actualTableName;
  ColonnesSynchro get colonnes => table as ColonnesSynchro;
}

/// Synchronisation hors ligne (cahier §12.2) :
/// - les changements faits sur le téléphone (a_envoyer) sont envoyés ;
/// - seuls les changements reçus depuis la dernière fois (updated_at) sont téléchargés ;
/// - en cas de conflit, la modification la plus récente gagne.
class Synchro extends ChangeNotifier {
  Synchro._();
  static final instance = Synchro._();

  BaseLocale get _base => BaseLocale.instance;
  SupabaseClient get _supabase => Supabase.instance.client;

  /// Dans l'ordre des dépendances : une commande avant ses lignes, etc.
  late final List<_TableSynchro> _tables = [
    _TableSynchro(_base.clientes, (j) => Cliente.fromJson(j, serializer: serialiseur)),
    _TableSynchro(_base.produits, (j) => Produit.fromJson(j, serializer: serialiseur)),
    _TableSynchro(_base.commandes, (j) => Commande.fromJson(j, serializer: serialiseur)),
    _TableSynchro(_base.lignesCommande, (j) => LignesCommandeData.fromJson(j, serializer: serialiseur)),
    _TableSynchro(_base.paiements, (j) => Paiement.fromJson(j, serializer: serialiseur)),
    _TableSynchro(_base.relances, (j) => Relance.fromJson(j, serializer: serialiseur)),
  ];

  bool enCours = false;
  bool horsLigne = false;
  Timer? _attente;
  StreamSubscription? _reseau;
  bool _aRefaire = false;

  /// Appelé après chaque synchronisation réussie (vérification des paniers du menu).
  Future<void> Function()? apresSynchro;

  /// À appeler une fois connectée : synchronise maintenant et au retour du réseau.
  void demarrer() {
    _reseau ??= Connectivity().onConnectivityChanged.listen(_reseauChange);
    Connectivity().checkConnectivity().then(_reseauChange);
    synchroniser();
  }

  void _reseauChange(List<ConnectivityResult> etats) {
    final avant = horsLigne;
    horsLigne = etats.every((e) => e == ConnectivityResult.none);
    if (avant != horsLigne) notifyListeners();
    if (avant && !horsLigne) synchroniser();
  }

  /// Après une modification locale : on attend 2 s pour grouper les changements.
  void planifier() {
    _attente?.cancel();
    _attente = Timer(const Duration(seconds: 2), synchroniser);
  }

  Future<void> synchroniser() async {
    if (_supabase.auth.currentSession == null) return;
    if (enCours) {
      _aRefaire = true;
      return;
    }
    enCours = true;
    notifyListeners();
    try {
      do {
        _aRefaire = false;
        for (final t in _tables) {
          await _envoyer(t);
        }
        for (final t in _tables) {
          await _recevoir(t);
        }
      } while (_aRefaire);
      await Photos.instance.envoyer();
      await apresSynchro?.call();
    } catch (e) {
      // Pas de réseau ou serveur indisponible : on réessaiera plus tard.
      debugPrint('Synchro interrompue : $e');
    } finally {
      enCours = false;
      notifyListeners();
    }
  }

  Future<void> _envoyer(_TableSynchro t) async {
    final lignes = await (_base.select(t.table)..where((_) => t.colonnes.aEnvoyer)).get();
    if (lignes.isEmpty) return;

    final json = [
      for (final ligne in lignes) ligne.toJson(serializer: serialiseur)..remove('a_envoyer'),
    ];
    await _supabase.from(t.nom).upsert(json);

    // Une ligne modifiée pendant l'envoi (updated_at différent) reste à envoyer.
    await _base.transaction(() async {
      for (final j in json) {
        await _base.customUpdate(
          'UPDATE "${t.nom}" SET a_envoyer = 0 WHERE id = ? AND updated_at = ?',
          variables: [
            Variable.withString(j['id'] as String),
            Variable.withDateTime(DateTime.parse(j['updated_at'] as String)),
          ],
          updates: {t.table},
        );
      }
    });
  }

  Future<void> _recevoir(_TableSynchro t) async {
    final etat = await (_base.select(_base.etatsSynchro)..where((e) => e.nomTable.equals(t.nom))).getSingleOrNull();
    var depuis = etat?.dernierRecu;

    while (true) {
      var requete = _supabase.from(t.nom).select();
      if (depuis != null) requete = requete.gt('updated_at', depuis.toUtc().toIso8601String());
      final recues = await requete.order('updated_at').limit(500);
      if (recues.isEmpty) break;

      await _base.transaction(() async {
        for (final ligne in recues) {
          final distante = t.depuisJson({...ligne, 'a_envoyer': false});
          final locale = await (_base.select(t.table)..where((_) => t.colonnes.id.equals(ligne['id'] as String)))
              .getSingleOrNull();
          // Changement local pas encore envoyé et plus récent : il gagne.
          if (locale != null) {
            final json = locale.toJson(serializer: serialiseur);
            final localePlusRecente = json['a_envoyer'] == true &&
                DateTime.parse(json['updated_at'] as String).isAfter(DateTime.parse(ligne['updated_at'] as String));
            if (localePlusRecente) continue;
          }
          await _base.into(t.table).insertOnConflictUpdate(distante as Insertable<DataClass>);
        }
      });

      depuis = DateTime.parse(recues.last['updated_at'] as String);
      await _base.into(_base.etatsSynchro).insertOnConflictUpdate(
            EtatsSynchroCompanion.insert(nomTable: t.nom, dernierRecu: depuis),
          );
      if (recues.length < 500) break;
    }
  }

  /// Envoie ce qui reste avant une déconnexion. Faux s'il reste des changements non envoyés.
  Future<bool> toutEstEnvoye() async {
    await synchroniser();
    for (final t in _tables) {
      final reste = await (_base.select(t.table)..where((_) => t.colonnes.aEnvoyer)).get();
      if (reste.isNotEmpty) return false;
    }
    return !Photos.instance.resteAEnvoyer;
  }
}
