import 'package:asime/data/base_locale.dart';
import 'package:asime/data/calculs.dart';
import 'package:asime/features/abonnement/limites.dart';
import 'package:asime/features/abonnement/passer_pro.dart';
import 'package:flutter_test/flutter_test.dart';

final _maintenant = DateTime.utc(2026, 10, 28, 15);
var _n = 0;

Commande _commande(int total, {String? cliente = 'k', int ilYaJours = 0, String statut = 'en_attente', String prevu = 'plus_tard'}) {
  final date = _maintenant.subtract(Duration(days: ilYaJours, minutes: 100 - _n));
  return Commande(
    id: 'c${_n++}', boutiqueId: 'b', supprime: false, createdAt: date, updatedAt: date, aEnvoyer: false,
    clienteId: cliente, statut: statut, remise: 'retrait', total: total, fraisLivraison: 0, paiementPrevu: prevu,
  );
}

Paiement _paiement(int montant, {Commande? pour, String? cliente = 'k', int ilYaJours = 0, int ilYaHeures = 0, String moyen = 'cash'}) {
  final date = _maintenant.subtract(Duration(days: ilYaJours, hours: ilYaHeures));
  return Paiement(
    id: 'p${_n++}', boutiqueId: 'b', supprime: false, createdAt: date, updatedAt: date, aEnvoyer: false,
    commandeId: pour?.id, clienteId: cliente, montant: montant, moyen: moyen, payeLe: date,
  );
}

Comptes _comptes(List<Commande> c, List<Paiement> p) => Comptes(commandes: c, paiements: p, maintenant: _maintenant);

void main() {
  test('paiement partiel : reste dû et pastille', () {
    final c = _commande(1500);
    final comptes = _comptes([c], [_paiement(1000, pour: c)]);
    expect(comptes.resteDu(c), 500);
    expect(comptes.etatPaiement(c), EtatPaiement.partiel);
    expect(comptes.solde('k'), 500);
  });

  test('pastilles sans paiement : non payé ou cash à la livraison', () {
    final a = _commande(1000);
    final b = _commande(1000, prevu: 'cash_livraison');
    final comptes = _comptes([a, b], []);
    expect(comptes.etatPaiement(a), EtatPaiement.nonPaye);
    expect(comptes.etatPaiement(b), EtatPaiement.cashLivraison);
  });

  test('paiement sans commande : solde les plus anciennes d\'abord', () {
    final ancienne = _commande(1000, ilYaJours: 3);
    final recente = _commande(2000, ilYaJours: 1);
    final comptes = _comptes([recente, ancienne], [_paiement(1500)]);
    expect(comptes.resteDu(ancienne), 0);
    expect(comptes.resteDu(recente), 1500);
    expect(comptes.etatPaiement(ancienne), EtatPaiement.paye);
    expect(comptes.solde('k'), 1500);
  });

  test('surplus = avance, déduite de la prochaine commande', () {
    final c = _commande(1000);
    expect(_comptes([c], [_paiement(1500)]).avance('k'), 500);

    final suivante = _commande(800);
    final comptes = _comptes([c, suivante], [_paiement(1500)]);
    expect(comptes.avance('k'), 0);
    expect(comptes.resteDu(suivante), 300);
  });

  test('trop-perçu sur une commande : devient une avance', () {
    final c = _commande(1000);
    final comptes = _comptes([c], [_paiement(1200, pour: c)]);
    expect(comptes.resteDu(c), 0);
    expect(comptes.avance('k'), 200);
  });

  test('commande annulée : exclue des totaux, ses paiements deviennent une avance', () {
    final annulee = _commande(1000, statut: 'annulee');
    final comptes = _comptes([annulee], [_paiement(1000, pour: annulee)]);
    expect(comptes.solde('k'), 0);
    expect(comptes.avance('k'), 1000);
    expect(comptes.ventes(_maintenant), isEmpty);
  });

  test('caisse du jour = paiements reçus aujourd\'hui, ventes et à encaisser', () {
    final a = _commande(1500);
    final b = _commande(2600);
    final hier = _commande(5000, ilYaJours: 1);
    final comptes = _comptes([a, b, hier], [
      _paiement(1500, pour: a, moyen: 'mixx'),
      _paiement(5000, pour: hier, ilYaJours: 1),
    ]);
    expect(comptes.caisse(_maintenant), 1500);
    expect(comptes.ventes(_maintenant).length, 2);
    expect(comptes.aEncaisser(_maintenant).map((c) => c.id), [b.id]);
    expect(comptes.moyenPaiement(a), 'mixx');
  });

  test('évolution vs hier à la même heure', () {
    final comptes = _comptes([], [
      _paiement(1000, ilYaJours: 1, ilYaHeures: 2), // hier, avant cette heure
      _paiement(9000, ilYaJours: 1, ilYaHeures: -3), // hier, après cette heure : ignoré
      _paiement(1180),
    ]);
    expect(comptes.evolutionVsHier(), 18);
    expect(_comptes([], [_paiement(500)]).evolutionVsHier(), isNull);
  });

  test('cliente fidèle et à recontacter', () {
    final fidele = [for (var i = 0; i < 5; i++) _commande(100, cliente: 'f', ilYaJours: i * 10)];
    final partie = [for (var i = 0; i < 3; i++) _commande(100, cliente: 'r', ilYaJours: 30 + i)];
    final comptes = _comptes([...fidele, ...partie], []);
    expect(comptes.estFidele('f'), isTrue);
    expect(comptes.aRecontacter('f'), isFalse);
    expect(comptes.aRecontacter('r'), isTrue);
    expect(comptes.estFidele('r'), isFalse);
  });

  test('dette ancienne : reste dû depuis plus de 7 jours', () {
    final comptes = _comptes([_commande(1000, ilYaJours: 9), _commande(500, cliente: 'y', ilYaJours: 2)], []);
    expect(comptes.detteAncienne('k'), isTrue);
    expect(comptes.detteAncienne('y'), isFalse);
  });

  test('offre Gratuite : commandes du mois, hors annulées et mois précédent', () {
    final commandes = [
      _commande(1000),
      _commande(1000, ilYaJours: 27), // 1er octobre : compte
      _commande(1000, ilYaJours: 28), // 30 septembre : ne compte pas
      _commande(1000, statut: 'annulee'),
    ];
    expect(Limites.commandesDuMois(commandes, _maintenant), 2);
  });

  test('offre Pro : économie sur 3 et 12 mois', () {
    const tarifs = [(dureeMois: 1, montant: 1500), (dureeMois: 3, montant: 4000), (dureeMois: 12, montant: 15000)];
    expect(economie(tarifs[0], tarifs), 0);
    expect(economie(tarifs[1], tarifs), 500);
    expect(economie(tarifs[2], tarifs), 3000);
  });
}
