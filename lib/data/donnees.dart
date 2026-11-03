import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'base_locale.dart';
import 'calculs.dart';

/// Toutes les données de la boutique à un instant, avec les comptes calculés.
class Instantane {
  Instantane({
    required this.clientes,
    required this.commandes,
    required this.lignes,
    required this.paiements,
    required this.relances,
    required this.produits,
  }) : comptes = Comptes(commandes: commandes, paiements: paiements, maintenant: maintenant());

  final List<Cliente> clientes;
  final List<Commande> commandes;
  final List<LignesCommandeData> lignes;
  final List<Paiement> paiements;
  final List<Relance> relances;
  final List<Produit> produits;
  final Comptes comptes;

  late final _clientesParId = {for (final c in clientes) c.id: c};
  late final _lignesParCommande = () {
    final parCommande = <String, List<LignesCommandeData>>{};
    for (final l in lignes) {
      (parCommande[l.commandeId] ??= []).add(l);
    }
    return parCommande;
  }();

  Cliente? cliente(String? id) => id == null ? null : _clientesParId[id];
  List<LignesCommandeData> lignesDe(String commandeId) => _lignesParCommande[commandeId] ?? const [];
  List<Relance> relancesDe(String clienteId) =>
      [for (final r in relances) if (r.clienteId == clienteId) r]..sort((a, b) => b.envoyeeLe.compareTo(a.envoyeeLe));

  static final vide = Instantane(
      clientes: const [], commandes: const [], lignes: const [], paiements: const [], relances: const [], produits: const []);
}

/// Données de la boutique, rechargées à chaque changement de la base locale.
/// Les écrans l'écoutent avec ListenableBuilder.
class Donnees extends ChangeNotifier {
  Donnees._();
  static final instance = Donnees._();

  Instantane _actuel = Instantane.vide;
  StreamSubscription? _abonnement;
  bool _charge = false;

  BaseLocale get _base => BaseLocale.instance;

  /// Faux tant que le premier chargement n'est pas fini (pour ne pas afficher d'état vide trop tôt).
  bool get charge {
    _demarrer();
    return _charge;
  }

  Instantane get actuel {
    _demarrer();
    return _actuel;
  }

  void _demarrer() {
    if (_abonnement != null) return;
    _abonnement = _base
        .tableUpdates(TableUpdateQuery.onAllTables(
            [_base.clientes, _base.commandes, _base.lignesCommande, _base.paiements, _base.relances, _base.produits]))
        .listen((_) => _recharger());
    _recharger();
  }

  Future<void> _recharger() async {
    final clientes = await (_base.select(_base.clientes)
          ..where((c) => c.supprime.not())
          ..orderBy([(c) => OrderingTerm(expression: c.nom.collate(Collate.noCase))]))
        .get();
    final commandes = await (_base.select(_base.commandes)..where((c) => c.supprime.not())).get();
    final lignes = await (_base.select(_base.lignesCommande)..where((l) => l.supprime.not())).get();
    final paiements = await (_base.select(_base.paiements)..where((p) => p.supprime.not())).get();
    final relances = await (_base.select(_base.relances)..where((r) => r.supprime.not())).get();
    final produits = await (_base.select(_base.produits)..where((p) => p.supprime.not())).get();
    _actuel = Instantane(
      clientes: clientes,
      commandes: commandes,
      lignes: lignes,
      paiements: paiements,
      relances: relances,
      produits: produits,
    );
    _charge = true;
    notifyListeners();
  }
}
