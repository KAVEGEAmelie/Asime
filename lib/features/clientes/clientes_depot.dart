import 'package:drift/drift.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/liens.dart';
import '../../data/base_locale.dart';
import '../../data/synchro.dart';
import '../../shared/format.dart';
import '../connexion/connexion.dart';

/// Clientes, paiements et relances dans la base locale (cahier §8).
class ClientesDepot {
  ClientesDepot._();
  static final instance = ClientesDepot._();

  BaseLocale get _base => BaseLocale.instance;
  String get _boutique => Connexion.instance.boutiqueId;

  static const messageRelanceParDefaut =
      'Bonjour [prénom], j\'espère que tu vas bien ! Petit rappel : il reste [montant] F pour ta commande du [date]. '
      'Tu peux payer par Mixx ou Moov au [numéro]. Merci beaucoup ! — [boutique]';

  /// Remplace les variables du message de relance (cahier §8.5).
  static String remplirMessage(
    String modele, {
    required String prenomCliente,
    required int montant,
    required String date,
    required String numero,
    required String boutique,
  }) {
    final num = numero.isEmpty ? '' : telephone(numero);
    return modele
        .replaceAll('[prénom]', prenomCliente)
        .replaceAll('[montant]', milliers(montant))
        .replaceAll('[date]', date)
        .replaceAll('[numéro de la boutique]', num)
        .replaceAll('[numéro]', num)
        .replaceAll('[boutique]', boutique)
        // « du 28 oct.. » : l'abréviation du mois finit déjà par un point.
        .replaceAll(RegExp(r'(?<!\.)\.\.(?!\.)'), '.');
  }

  // ---------- Clientes ----------

  /// Une autre cliente a-t-elle déjà ce numéro ? (doublon, cahier §8.2)
  Future<Cliente?> parTelephone(String telephone, {String? sauf}) {
    final requete = _base.select(_base.clientes)
      ..where((c) => c.telephone.equals(telephone) & c.supprime.not());
    if (sauf != null) requete.where((c) => c.id.equals(sauf).not());
    return requete.get().then((l) => l.firstOrNull);
  }

  Future<String> ajouterCliente({required String nom, String? telephone, String? note}) async {
    final cliente = await _base.into(_base.clientes).insertReturning(ClientesCompanion.insert(
          boutiqueId: _boutique,
          nom: nom,
          telephone: Value(telephone),
          note: Value(note),
        ));
    Synchro.instance.planifier();
    return cliente.id;
  }

  Future<void> modifierCliente(String id, ClientesCompanion changements) async {
    await (_base.update(_base.clientes)..where((c) => c.id.equals(id)))
        .write(changements.copyWith(updatedAt: Value(maintenant()), aEnvoyer: const Value(true)));
    Synchro.instance.planifier();
  }

  Future<void> supprimerCliente(String id) => modifierCliente(id, const ClientesCompanion(supprime: Value(true)));

  // ---------- Paiements (cahier §8.4) ----------

  Future<void> enregistrerPaiement({
    required int montant,
    required String moyen,
    String? clienteId,
    String? commandeId,
    DateTime? date,
  }) async {
    await _base.into(_base.paiements).insert(PaiementsCompanion.insert(
          boutiqueId: _boutique,
          montant: montant,
          moyen: moyen,
          clienteId: Value(clienteId),
          commandeId: Value(commandeId),
          payeLe: Value(date ?? maintenant()),
        ));
    Synchro.instance.planifier();
  }

  /// Suppression depuis l'historique : effet inverse sur la caisse et le solde.
  Future<void> supprimerPaiement(String id, {bool supprime = true}) async {
    await (_base.update(_base.paiements)..where((p) => p.id.equals(id))).write(PaiementsCompanion(
      supprime: Value(supprime),
      updatedAt: Value(maintenant()),
      aEnvoyer: const Value(true),
    ));
    Synchro.instance.planifier();
  }

  // ---------- Relances (cahier §8.5) ----------

  /// Ouvre WhatsApp avec le message de relance et compte la relance.
  Future<void> relancer(Cliente cliente, {required int montant, DateTime? depuis}) async {
    final boutique = Connexion.instance.boutique!;
    final numero = [boutique['numero_mixx'], boutique['numero_moov'], boutique['whatsapp']]
        .firstWhere((n) => n != null && (n as String).isNotEmpty, orElse: () => '') as String;
    final message = remplirMessage(
      (boutique['message_relance'] as String?) ?? messageRelanceParDefaut,
      prenomCliente: prenom(cliente.nom),
      montant: montant,
      date: depuis == null ? '' : dateCourte(depuis),
      numero: numero,
      boutique: boutique['nom'] as String,
    );

    await launchUrl(Liens.whatsapp(message, numero: cliente.telephone), mode: LaunchMode.externalApplication);
    await _base.into(_base.relances).insert(RelancesCompanion.insert(boutiqueId: _boutique, clienteId: cliente.id));
    Synchro.instance.planifier();
  }
}
