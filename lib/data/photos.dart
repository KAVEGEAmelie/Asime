import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// Photos des produits (cahier §7.3, §12.2).
///
/// Une photo est d'abord écrite sur le téléphone, puis envoyée dans le stockage
/// Supabase (« `photos/boutique/id.webp` ») dès qu'il y a du réseau. Le chemin
/// est enregistré tout de suite dans le produit : l'appli affiche le fichier local,
/// le menu public l'affichera une fois envoyé.
class Photos {
  Photos._();
  static final instance = Photos._();

  static const bucket = 'photos';

  late Directory _dossier;
  late Directory _aEnvoyer;
  bool _envoiEnCours = false;

  Future<void> preparer() async {
    final base = await getApplicationSupportDirectory();
    _dossier = Directory('${base.path}/photos');
    _aEnvoyer = Directory('${_dossier.path}/a_envoyer');
    await _aEnvoyer.create(recursive: true);
  }

  File _fichier(String chemin) => File('${_dossier.path}/${chemin.split('/').last}');

  /// Le fichier sur le téléphone, s'il y est.
  File? locale(String chemin) {
    final f = _fichier(chemin);
    return f.existsSync() ? f : null;
  }

  String url(String chemin) => Supabase.instance.client.storage.from(bucket).getPublicUrl(chemin);

  /// Garde la photo sur le téléphone, la met en file d'attente et renvoie son chemin.
  Future<String> enregistrer(Uint8List webp, {required String boutiqueId}) async {
    final nom = '${const Uuid().v4()}.webp';
    final chemin = '$boutiqueId/$nom';
    await _fichier(chemin).writeAsBytes(webp, flush: true);
    await File('${_aEnvoyer.path}/$nom').writeAsString(chemin, flush: true);
    return chemin;
  }

  bool get resteAEnvoyer => _aEnvoyer.listSync().isNotEmpty;

  /// Envoie les photos en attente. Une photo qui échoue reste dans la file.
  Future<void> envoyer() async {
    if (_envoiEnCours) return;
    _envoiEnCours = true;
    try {
      final storage = Supabase.instance.client.storage.from(bucket);
      for (final marque in _aEnvoyer.listSync().whereType<File>()) {
        final chemin = await marque.readAsString();
        final fichier = locale(chemin);
        if (fichier != null) {
          try {
            await storage.uploadBinary(
              chemin,
              await fichier.readAsBytes(),
              fileOptions: const FileOptions(contentType: 'image/webp', cacheControl: '31536000'),
            );
          } on StorageException catch (e) {
            // Déjà envoyée (envoi précédent coupé avant la fin) : c'est bon.
            if (e.statusCode != '409' && !e.message.contains('exists')) rethrow;
          }
        }
        await marque.delete();
      }
    } catch (e) {
      debugPrint('Envoi des photos interrompu : $e');
    } finally {
      _envoiEnCours = false;
    }
  }

  /// À la déconnexion : les photos de cette boutique n'ont plus rien à faire ici.
  Future<void> toutEffacer() async {
    if (await _dossier.exists()) await _dossier.delete(recursive: true);
    await _aEnvoyer.create(recursive: true);
  }
}
