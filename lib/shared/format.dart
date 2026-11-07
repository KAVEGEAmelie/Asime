import 'package:intl/intl.dart';

final _milliers = NumberFormat.decimalPattern('fr');

/// 1500 → « 1 500 » (séparateur de milliers, cahier §3).
/// Espace insécable : un montant ne se coupe jamais en fin de ligne.
String milliers(int montant) => _milliers.format(montant).replaceAll('\u202F', '\u00A0').replaceAll(' ', '\u00A0');

/// 1500 → « 1 500 F ».
String fcfa(int montant) => '${milliers(montant)}\u00A0F';

/// « +22890123456 » → « +228 90 12 34 56 » ; un autre format reste tel quel.
String telephone(String numero) {
  final m = RegExp(r'^\+228(\d{2})(\d{2})(\d{2})(\d{2})$').firstMatch(numero);
  return m == null ? numero : '+228 ${m[1]} ${m[2]} ${m[3]} ${m[4]}';
}

String _majuscule(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// « Mercredi 28 octobre ».
String dateLongue(DateTime d) => _majuscule(DateFormat('EEEE d MMMM', 'fr').format(d.toLocal()));

/// « 28 oct. ».
String dateCourte(DateTime d) => DateFormat('d MMM', 'fr').format(d.toLocal());

/// « 14:05 ».
String heure(DateTime d) => DateFormat('HH:mm', 'fr').format(d.toLocal());

/// Date relative : « aujourd'hui », « hier », « lundi » (cette semaine), sinon « 28 oct. ».
String jourRelatif(DateTime d, {DateTime? maintenant}) {
  final n = (maintenant ?? DateTime.now()).toLocal();
  final jour = DateTime(d.toLocal().year, d.toLocal().month, d.toLocal().day);
  final ecart = DateTime(n.year, n.month, n.day).difference(jour).inDays;
  if (ecart == 0) return 'aujourd\'hui';
  if (ecart == 1) return 'hier';
  if (ecart < 7) return DateFormat('EEEE', 'fr').format(d.toLocal());
  return dateCourte(d);
}

/// « il y a 12 min », « il y a 2 h », sinon l'heure ou le jour.
String ilYa(DateTime d, {DateTime? maintenant}) {
  final n = maintenant ?? DateTime.now();
  final ecart = n.difference(d);
  if (ecart.inMinutes < 1) return 'à l\'instant';
  if (ecart.inMinutes < 60) return 'il y a ${ecart.inMinutes} min';
  if (ecart.inHours < 6) return 'il y a ${ecart.inHours} h';
  final jour = jourRelatif(d, maintenant: n);
  return jour == 'aujourd\'hui' ? heure(d) : jour;
}

/// « Kossiwa Ameyo » → « Kossiwa ».
String prenom(String nom) => nom.trim().split(RegExp(r'\s+')).first;

/// Initiale pour l'avatar.
String initiale(String nom) => nom.trim().isEmpty ? '?' : nom.trim()[0].toUpperCase();

/// « Les Crêpes d'Afi » → « crepes-afi ».
String lienDepuisNom(String nom) {
  const accents = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
    'î': 'i', 'ï': 'i', 'í': 'i', 'ô': 'o', 'ö': 'o', 'ó': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u', //
    'ú': 'u', 'ÿ': 'y', 'ñ': 'n', 'œ': 'oe', 'æ': 'ae', 'ɛ': 'e', 'ɔ': 'o',
  };
  const motsIgnores = {'le', 'la', 'les', 'l', 'd', 'de', 'des', 'du'};
  final sansAccents = nom.toLowerCase().split('').map((c) => accents[c] ?? c).join();
  final mots = sansAccents.split(RegExp(r'[^a-z0-9]+')).where((m) => m.isNotEmpty && !motsIgnores.contains(m));
  final lien = mots.join('-');
  return lien.length > 40 ? lien.substring(0, 40).replaceAll(RegExp(r'-+$'), '') : lien;
}

final _lien = RegExp(r'https?://\S+');

/// Lien de carte joint à une adresse de livraison par le menu public
/// (« Tokoin · https://maps.google.com/?q=… »), ou null.
Uri? lienCarte(String? adresse) {
  final trouve = _lien.firstMatch(adresse ?? '');
  return trouve == null ? null : Uri.tryParse(trouve[0]!);
}

/// L'adresse sans le lien de carte, pour l'affichage : « Tokoin · https://… » → « Tokoin ».
String adresseLisible(String adresse) {
  final texte = adresse.replaceAll(_lien, '').replaceAll(RegExp(r'[\s·]+$'), '').trim();
  return texte.isEmpty ? 'Position GPS' : texte;
}
