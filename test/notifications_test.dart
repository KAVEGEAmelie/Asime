import 'package:asime/features/notifications/notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('résumé du soir', () {
    expect(texteResumeDuSoir(37500, 4), 'Aujourd\'hui : 37 500 F · 4 commandes à encaisser');
    expect(texteResumeDuSoir(1000, 1), contains('1 commande à encaisser'));
    expect(texteResumeDuSoir(1000, 0), contains('tout est encaissé'));
  });

  test('dettes anciennes : singulier et pluriel', () {
    expect(texteDettesAnciennes(1), '1 cliente te doit depuis plus de 7 jours');
    expect(texteDettesAnciennes(3), '3 clientes te doivent depuis plus de 7 jours');
  });

  test('prochain soir à 20h : aujourd\'hui, ou demain si 20h est passé', () {
    expect(prochainSoir(DateTime.utc(2026, 11, 4, 19, 59)), DateTime.utc(2026, 11, 4, 20));
    expect(prochainSoir(DateTime.utc(2026, 11, 4, 20)), DateTime.utc(2026, 11, 5, 20));
  });

  test('prochain lundi à 9h', () {
    // Le 2 novembre 2026 est un lundi.
    expect(prochainLundi(DateTime.utc(2026, 11, 2, 8)), DateTime.utc(2026, 11, 2, 9));
    expect(prochainLundi(DateTime.utc(2026, 11, 2, 9)), DateTime.utc(2026, 11, 9, 9));
    expect(prochainLundi(DateTime.utc(2026, 11, 4, 12)), DateTime.utc(2026, 11, 9, 9));
  });
}
