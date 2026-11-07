import 'package:asime/shared/format.dart';
import 'package:asime/shared/widgets/champ_telephone.dart';
import 'package:asime/features/connexion/connexion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('lienDepuisNom', () {
    test('exemple du cahier des charges', () {
      expect(lienDepuisNom('Les Crêpes d\'Afi'), 'crepes-afi');
    });
    test('accents, espaces et ponctuation', () {
      expect(lienDepuisNom('  Chez Ama — Jus & Bissap !! '), 'chez-ama-jus-bissap');
      expect(lienDepuisNom('Élégance Côte'), 'elegance-cote');
    });
    test('40 caractères maximum, sans tiret final', () {
      final lien = lienDepuisNom('a' * 39 + ' bcd');
      expect(lien.length, lessThanOrEqualTo(40));
      expect(lien.endsWith('-'), isFalse);
    });
  });

  group('SaisieTelephone', () {
    test('Togo : 8 chiffres exactement', () {
      expect(SaisieTelephone(numero: '9000000').valide, isFalse);
      expect(SaisieTelephone(numero: '90000000').valide, isTrue);
      expect(SaisieTelephone(numero: '90000000').complet, '+22890000000');
    });
    test('autre indicatif : 6 à 12 chiffres', () {
      expect(SaisieTelephone(indicatif: '+229', numero: '0190000000').valide, isTrue);
      expect(SaisieTelephone(indicatif: '229', numero: '0190000000').valide, isFalse);
    });
    test('découpe un numéro complet', () {
      final t = SaisieTelephone.depuis('+22890000000');
      expect((t.indicatif.text, t.numero.text), ('+228', '90000000'));
    });
  });

  test('message clair quand il n\'y a pas de réseau', () {
    const pasDeReseau = 'Pas de connexion internet. Réessaie quand tu as du réseau.';
    expect(messageErreur(Exception('ClientException with SocketException: Failed host lookup')), pasDeReseau);
    expect(messageErreur(const ErreurConnexion('Code incorrect.')), 'Code incorrect.');
  });
}
