/// Liens externes de l'appli.
class Liens {
  static final conditions = Uri.parse('https://$domaineMenu/conditions');

  static const supportWhatsApp = '';

  static const domaineMenu = 'asime-mocha.vercel.app';

  static String menuAffiche(String slug) => '$domaineMenu/$slug';

  static Uri menu(String slug) => Uri.parse('https://$domaineMenu/$slug');

  static Uri whatsapp(String message, {String? numero}) {
    final chiffres = numero?.replaceAll(RegExp(r'\D'), '') ?? '';
    return Uri.parse('https://wa.me/$chiffres?text=${Uri.encodeComponent(message)}');
  }
}
