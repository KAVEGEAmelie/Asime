import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Coffre sécurisé du téléphone (Keychain sur iOS, Keystore sur Android).
/// Contient la session Supabase et le code PIN (jamais en clair).
class Coffre {
  Coffre._();

  static const _stockage = FlutterSecureStorage();
  static const _clePin = 'pin';

  static Future<String?> lire(String cle) => _stockage.read(key: cle);
  static Future<void> ecrire(String cle, String valeur) => _stockage.write(key: cle, value: valeur);
  static Future<void> effacer(String cle) => _stockage.delete(key: cle);
  static Future<void> toutEffacer() => _stockage.deleteAll();

  /// Sur iOS, le Keychain survit à la désinstallation : on le vide au premier
  /// lancement d'une nouvelle installation pour ne pas réutiliser une ancienne session.
  static Future<void> preparer() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('installee') != true) {
      await toutEffacer();
      await prefs.setBool('installee', true);
    }
  }

  // ---------- Code PIN : stocké sous forme d'empreinte salée ----------

  static Future<bool> pinDefini() async => await lire(_clePin) != null;

  static Future<void> enregistrerPin(String pin) async {
    final sel = base64Url.encode(List.generate(16, (_) => Random.secure().nextInt(256)));
    await ecrire(_clePin, '$sel:${_empreinte(pin, sel)}');
  }

  static Future<bool> pinCorrect(String pin) async {
    final valeur = await lire(_clePin);
    if (valeur == null) return false;
    final [sel, empreinte] = valeur.split(':');
    return _empreinte(pin, sel) == empreinte;
  }

  static Future<void> effacerPin() => effacer(_clePin);

  static String _empreinte(String pin, String sel) => sha256.convert(utf8.encode('$sel:$pin')).toString();
}

/// Session Supabase rangée dans le coffre au lieu des préférences en clair (cahier §12.4).
class StockageSession extends LocalStorage {
  const StockageSession();

  static const _cle = 'session_supabase';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async => await Coffre.lire(_cle) != null;

  @override
  Future<String?> accessToken() => Coffre.lire(_cle);

  @override
  Future<void> removePersistedSession() => Coffre.effacer(_cle);

  @override
  Future<void> persistSession(String persistSessionString) => Coffre.ecrire(_cle, persistSessionString);
}
