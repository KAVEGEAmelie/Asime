import 'package:asime/features/clientes/clientes_depot.dart';
import 'package:asime/features/profil/export.dart';
import 'package:asime/shared/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CSV : BOM, point-virgule et cellules protégées', () {
    final texte = csv(['Nom', 'Note'], [
      ['Afi', 'livrer; au bureau'],
      ['Ama "la grande"', null],
    ]);
    expect(texte.startsWith('﻿'), isTrue);
    expect(texte.substring(1).split('\n'), ['Nom;Note', 'Afi;"livrer; au bureau"', '"Ama ""la grande""";', '']);
  });

  test('téléphone togolais espacé, autres numéros intacts', () {
    expect(telephone('+22890123456'), '+228 90 12 34 56');
    expect(telephone('+33612345678'), '+33612345678');
  });

  test('montant insécable', () {
    expect(fcfa(3000), '3 000 F');
  });

  test('message de relance : variables, numéro espacé, pas de double point', () {
    final message = ClientesDepot.remplirMessage(
      ClientesDepot.messageRelanceParDefaut,
      prenomCliente: 'Kossiwa',
      montant: 3000,
      date: '28 oct.',
      numero: '+22890000000',
      boutique: 'Afrikmodes',
    );
    expect(message, contains('Bonjour Kossiwa'));
    expect(message, contains('3\u00A0000 F'));
    expect(message, contains('du 28 oct. Tu peux'));
    expect(message, contains('+228 90 00 00 00'));
    expect(message, isNot(contains('[')));
  });

  test('adresse de livraison avec position GPS du menu', () {
    const adresse = 'Tokoin · https://maps.google.com/?q=6.137778,1.212222';
    expect(adresseLisible(adresse), 'Tokoin');
    expect(adresseLisible('Position GPS · https://maps.google.com/?q=6.1,1.2'), 'Position GPS');
    expect(lienCarte(adresse).toString(), 'https://maps.google.com/?q=6.137778,1.212222');
    expect(lienCarte('Bè, près du marché'), isNull);
    expect(adresseLisible('Bè, près du marché'), 'Bè, près du marché');
  });
}
