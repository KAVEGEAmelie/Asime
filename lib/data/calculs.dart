import 'base_locale.dart';

/// Règles de gestion et calculs (cahier §11). Tous les montants sont calculés
/// à partir des commandes et des paiements, jamais saisis à la main.
/// Classe pure (sans base de données) pour pouvoir la tester.
class Comptes {
  Comptes({
    required List<Commande> commandes,
    required List<Paiement> paiements,
    required this.maintenant,
  })  : commandes = [for (final c in commandes) if (!c.supprime) c]..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
        paiements = [for (final p in paiements) if (!p.supprime) p] {
    _repartir();
  }

  final List<Commande> commandes;
  final List<Paiement> paiements;
  final DateTime maintenant;

  final _resteDu = <String, int>{};
  final _payeSur = <String, int>{};
  final _avance = <String, int>{};

  /// Répartit les paiements de chaque cliente :
  /// - un paiement lié à une commande va d'abord sur cette commande ;
  /// - les paiements sans commande, ceux des commandes annulées et les trop-perçus
  ///   soldent les commandes les plus anciennes d'abord ;
  /// - le surplus devient une avance, déduite des commandes suivantes.
  void _repartir() {
    final commandesParId = {for (final c in commandes) c.id: c};
    final paiementLie = <String, int>{};
    final reserve = <String?, int>{}; // par cliente

    for (final p in paiements) {
      final commande = commandesParId[p.commandeId];
      if (commande != null && commande.statut != 'annulee') {
        paiementLie[commande.id] = (paiementLie[commande.id] ?? 0) + p.montant;
      } else {
        final cliente = commande?.clienteId ?? p.clienteId;
        reserve[cliente] = (reserve[cliente] ?? 0) + p.montant;
      }
    }

    final actives = [for (final c in commandes) if (c.statut != 'annulee') c];
    for (final c in actives) {
      final lie = paiementLie[c.id] ?? 0;
      _resteDu[c.id] = c.total - lie;
      _payeSur[c.id] = lie;
      if (lie > c.total && c.clienteId != null) {
        reserve[c.clienteId] = (reserve[c.clienteId] ?? 0) + lie - c.total;
        _resteDu[c.id] = 0;
        _payeSur[c.id] = c.total;
      }
      if (_resteDu[c.id]! < 0) _resteDu[c.id] = 0;
    }

    for (final c in actives) {
      if (c.clienteId == null) continue;
      final dispo = reserve[c.clienteId] ?? 0;
      final pris = dispo < _resteDu[c.id]! ? dispo : _resteDu[c.id]!;
      if (pris == 0) continue;
      _resteDu[c.id] = _resteDu[c.id]! - pris;
      _payeSur[c.id] = _payeSur[c.id]! + pris;
      reserve[c.clienteId] = dispo - pris;
    }

    for (final MapEntry(key: cliente, value: reste) in reserve.entries) {
      if (cliente != null && reste > 0) _avance[cliente] = reste;
    }
  }

  // ---------- Commandes ----------

  /// Total − paiements affectés (jamais négatif). 0 pour une commande annulée.
  int resteDu(Commande c) => _resteDu[c.id] ?? 0;

  int paye(Commande c) => _payeSur[c.id] ?? 0;

  EtatPaiement etatPaiement(Commande c) {
    if (c.total > 0 && resteDu(c) == 0) return EtatPaiement.paye;
    if (paye(c) > 0) return EtatPaiement.partiel;
    return c.paiementPrevu == 'cash_livraison' ? EtatPaiement.cashLivraison : EtatPaiement.nonPaye;
  }

  /// Moyen du dernier paiement d'une commande (pour « Payé · Mixx »).
  String? moyenPaiement(Commande c) {
    final lies = [for (final p in paiements) if (p.commandeId == c.id) p]..sort((a, b) => a.payeLe.compareTo(b.payeLe));
    return lies.isEmpty ? null : lies.last.moyen;
  }

  // ---------- Clientes ----------

  /// Somme des restes dus de ses commandes non annulées.
  int solde(String clienteId) =>
      commandes.where((c) => c.clienteId == clienteId).fold(0, (total, c) => total + resteDu(c));

  /// Surplus payé, déduit de la prochaine commande.
  int avance(String clienteId) => _avance[clienteId] ?? 0;

  List<Commande> commandesDe(String clienteId) =>
      [for (final c in commandes) if (c.clienteId == clienteId && c.statut != 'annulee') c];

  /// Au moins 5 commandes sur les 60 derniers jours.
  bool estFidele(String clienteId) {
    final depuis = maintenant.subtract(const Duration(days: 60));
    return commandesDe(clienteId).where((c) => c.createdAt.isAfter(depuis)).length >= 5;
  }

  /// Au moins 3 commandes au total, et aucune depuis 21 jours.
  bool aRecontacter(String clienteId) {
    final liste = commandesDe(clienteId);
    if (liste.length < 3) return false;
    return liste.last.createdAt.isBefore(maintenant.subtract(const Duration(days: 21)));
  }

  /// Date de la plus ancienne commande encore due (pour « depuis lundi »).
  DateTime? detteDepuis(String clienteId) {
    for (final c in commandesDe(clienteId)) {
      if (resteDu(c) > 0) return c.createdAt;
    }
    return null;
  }

  /// Reste dû depuis plus de 7 jours.
  bool detteAncienne(String clienteId) {
    final depuis = detteDepuis(clienteId);
    return depuis != null && depuis.isBefore(maintenant.subtract(const Duration(days: 7)));
  }

  // ---------- Journée (00h00 à 23h59, heure de Lomé = UTC) ----------

  static bool memeJour(DateTime a, DateTime b) {
    final x = a.toUtc(), y = b.toUtc();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  /// Somme des paiements reçus ce jour-là (argent réellement reçu), tous moyens confondus.
  int caisse(DateTime jour, {DateTime? avant}) => paiements
      .where((p) => memeJour(p.payeLe, jour) && (avant == null || !p.payeLe.isAfter(avant)))
      .fold(0, (total, p) => total + p.montant);

  /// Commandes créées ce jour-là, hors annulées.
  List<Commande> ventes(DateTime jour) =>
      [for (final c in commandes) if (memeJour(c.createdAt, jour) && c.statut != 'annulee') c];

  /// Commandes du jour avec un reste dû.
  List<Commande> aEncaisser(DateTime jour) => [for (final c in ventes(jour)) if (resteDu(c) > 0) c];

  /// Évolution de la caisse vs hier à la même heure, en %. Null s'il n'y a rien eu hier.
  int? evolutionVsHier() {
    final hier = maintenant.subtract(const Duration(days: 1));
    final caisseHier = caisse(hier, avant: hier);
    if (caisseHier == 0) return null;
    return ((caisse(maintenant) - caisseHier) * 100 / caisseHier).round();
  }
}

enum EtatPaiement { paye, partiel, nonPaye, cashLivraison }
