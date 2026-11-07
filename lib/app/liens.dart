/// Liens externes de l'appli.
class Liens {
  static final conditions = Uri.parse('https://$domaineMenu/conditions');

  /// Numéro WhatsApp du support (ex. +22890000000). Vide : la ligne n'apparaît pas dans le Profil.
  static const supportWhatsApp = '';

  /// Domaine du menu public (à changer ici seulement si le domaine change).
  /// Provisoire : l'adresse Vercel, en attendant le domaine asime.tg.
  static const domaineMenu = 'asime-mocha.vercel.app';

  /// Lien du menu à afficher, ex. « asime.tg/crepes-afi ».
  static String menuAffiche(String slug) => '$domaineMenu/$slug';

  static Uri menu(String slug) => Uri.parse('https://$domaineMenu/$slug');

  /// WhatsApp avec un message prérempli ; sans numéro, la vendeuse choisit le contact.
  static Uri whatsapp(String message, {String? numero}) {
    final chiffres = numero?.replaceAll(RegExp(r'\D'), '') ?? '';
    return Uri.parse('https://wa.me/$chiffres?text=${Uri.encodeComponent(message)}');
  }
}
