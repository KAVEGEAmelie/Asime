import 'dart:math';

import 'package:drift/drift.dart';

import '../../data/base_locale.dart';
import '../../data/synchro.dart';
import '../connexion/connexion.dart';

/// Un article d'une commande en cours de saisie.
class Article {
  Article({this.produitId, required this.nom, required this.prix, this.quantite = 1});

  final String? produitId; // null = article libre (hors catalogue)
  final String nom;
  final int prix; // prix copié au moment de la commande (cahier §11)
  int quantite;
}

/// Paiement saisi en même temps que la commande (« Déjà payé »).
class PaiementImmediat {
  const PaiementImmediat({required this.moyen, required this.montant});
  final String moyen;
  final int montant;
}

/// Statuts dans l'ordre : En attente → Prête → Livrée (cahier §11).
const statutsCommande = ['en_attente', 'prete', 'livree'];
const libellesStatut = {'en_attente': 'En attente', 'prete': 'Prête', 'livree': 'Livrée', 'annulee': 'Annulée'};
const libellesRemise = {'retrait': 'Retrait', 'livraison': 'Livraison', 'sur_place': 'Sur place'};

/// Commandes et leurs lignes dans la base locale (cahier §6).
class CommandesDepot {
  CommandesDepot._();
  static final instance = CommandesDepot._();

  BaseLocale get _base => BaseLocale.instance;
  String get _boutique => Connexion.instance.boutiqueId;

  /// Numéro court de 4 caractères, sans O, 0, I, 1, unique dans la boutique.
  /// Numéro court unique. [souhaite] (celui d'un panier du menu) est gardé s'il est libre.
  Future<String> _nouveauNumero({String? souhaite}) async {
    if (souhaite != null && await numeroPris(souhaite) == null) return souhaite;
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final hasard = Random.secure();
    while (true) {
      final numero = String.fromCharCodes(List.generate(4, (_) => alphabet.codeUnitAt(hasard.nextInt(alphabet.length))));
      if (await numeroPris(numero) == null) return numero;
    }
  }

  /// La commande qui porte déjà ce numéro, s'il y en a une.
  Future<Commande?> numeroPris(String numero) =>
      (_base.select(_base.commandes)..where((c) => c.numero.equals(numero))).get().then((l) => l.firstOrNull);

  static int total(List<Article> articles, int frais) =>
      articles.fold(frais, (somme, a) => somme + a.prix * a.quantite);

  Future<String> creer({
    required String? clienteId,
    required List<Article> articles,
    required String remise,
    String? adresse,
    int frais = 0,
    required String paiementPrevu,
    PaiementImmediat? paiement,
    String? note,
    String? numero,
  }) async {
    numero = await _nouveauNumero(souhaite: numero);
    final id = await _base.transaction(() async {
      final commande = await _base.into(_base.commandes).insertReturning(CommandesCompanion.insert(
            boutiqueId: _boutique,
            clienteId: Value(clienteId),
            remise: Value(remise),
            adresse: Value(adresse),
            fraisLivraison: Value(frais),
            total: Value(total(articles, frais)),
            paiementPrevu: Value(paiementPrevu),
            numero: Value(numero),
            note: Value(note),
          ));
      await _insererLignes(commande.id, articles);
      if (paiement != null && paiement.montant > 0) {
        await _base.into(_base.paiements).insert(PaiementsCompanion.insert(
              boutiqueId: _boutique,
              commandeId: Value(commande.id),
              clienteId: Value(clienteId),
              montant: paiement.montant,
              moyen: paiement.moyen,
            ));
      }
      return commande.id;
    });
    Synchro.instance.planifier();
    return id;
  }

  Future<void> modifier(
    Commande commande, {
    required String? clienteId,
    required List<Article> articles,
    required String remise,
    String? adresse,
    int frais = 0,
    required String paiementPrevu,
    String? note,
  }) async {
    await _base.transaction(() async {
      await _ecrire(commande.id, CommandesCompanion(
        clienteId: Value(clienteId),
        remise: Value(remise),
        adresse: Value(adresse),
        fraisLivraison: Value(frais),
        total: Value(total(articles, frais)),
        paiementPrevu: Value(paiementPrevu),
        note: Value(note),
      ));
      // Les anciennes lignes sont supprimées (suppression douce) puis remplacées.
      await (_base.update(_base.lignesCommande)..where((l) => l.commandeId.equals(commande.id) & l.supprime.not()))
          .write(LignesCommandeCompanion(supprime: const Value(true), updatedAt: Value(maintenant()), aEnvoyer: const Value(true)));
      await _insererLignes(commande.id, articles);
    });
    Synchro.instance.planifier();
  }

  Future<void> _insererLignes(String commandeId, List<Article> articles) async {
    for (final a in articles.where((a) => a.quantite > 0)) {
      await _base.into(_base.lignesCommande).insert(LignesCommandeCompanion.insert(
            boutiqueId: _boutique,
            commandeId: commandeId,
            produitId: Value(a.produitId),
            nomProduit: a.nom,
            quantite: a.quantite,
            prixUnitaire: a.prix,
          ));
    }
  }

  Future<void> _ecrire(String id, CommandesCompanion changements) =>
      (_base.update(_base.commandes)..where((c) => c.id.equals(id)))
          .write(changements.copyWith(updatedAt: Value(maintenant()), aEnvoyer: const Value(true)));

  Future<void> changerStatut(Commande commande, String statut) async {
    await _ecrire(commande.id, CommandesCompanion(statut: Value(statut)));
    Synchro.instance.planifier();
  }

  /// Statut suivant (« Marquer prête », « Marquer livrée »), ou null si déjà livrée.
  static String? statutSuivant(String statut) {
    final i = statutsCommande.indexOf(statut);
    return i >= 0 && i < statutsCommande.length - 1 ? statutsCommande[i + 1] : null;
  }

  Future<String> dupliquer(Commande commande, List<LignesCommandeData> lignes) => creer(
        clienteId: commande.clienteId,
        articles: [
          for (final l in lignes) Article(produitId: l.produitId, nom: l.nomProduit, prix: l.prixUnitaire, quantite: l.quantite),
        ],
        remise: commande.remise,
        adresse: commande.adresse,
        frais: commande.fraisLivraison,
        paiementPrevu: commande.paiementPrevu == 'deja_paye' ? 'plus_tard' : commande.paiementPrevu,
        note: commande.note,
      );
}
