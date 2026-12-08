import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../../shared/widgets/champ_telephone.dart';
import '../../shared/widgets/elements.dart';
import 'clientes_depot.dart';

/// Écran 8.2 — ajouter ou modifier une cliente. Renvoie l'identifiant de la cliente.
class ClientePage extends StatefulWidget {
  const ClientePage({super.key, this.cliente, this.nomPropose});

  final Cliente? cliente;
  final String? nomPropose;

  @override
  State<ClientePage> createState() => _ClientePageState();
}

class _ClientePageState extends State<ClientePage> {
  late final _nom = TextEditingController(text: widget.cliente?.nom ?? widget.nomPropose);
  late final _note = TextEditingController(text: widget.cliente?.note);
  late var _telephone = _saisie(widget.cliente?.telephone);
  String? _erreur;
  bool _enregistrement = false;

  bool get _modification => widget.cliente != null;
  bool get _telephoneVide => _telephone.numero.text.isEmpty;
  bool get _pret => _nom.text.trim().isNotEmpty && (_telephoneVide || _telephone.valide);

  static SaisieTelephone _saisie(String? numero) => numero == null ? SaisieTelephone() : SaisieTelephone.depuis(numero);

  @override
  void dispose() {
    _nom.dispose();
    _note.dispose();
    _telephone.dispose();
    super.dispose();
  }

  /// « 90 00 00 00 », « 00228… », « +228… » → « +22890000000 ».
  static String? _normaliser(String? brut) {
    if (brut == null) return null;
    var n = brut.replaceAll(RegExp(r'[^\d+]'), '');
    if (n.startsWith('00')) n = '+${n.substring(2)}';
    if (!n.startsWith('+') && n.length == 8) n = '+228$n';
    return n.startsWith('+') ? n : null;
  }

  /// Choisir un contact du téléphone (l'accès est demandé seulement à ce moment).
  Future<void> _importer() async {
    try {
      final contact = await FlutterNativeContactPicker().selectPhoneNumber();
      if (contact == null) return;
      setState(() {
        if (contact.fullName != null) _nom.text = contact.fullName!;
        final numero = _normaliser(contact.selectedPhoneNumber ?? contact.phoneNumbers?.firstOrNull);
        if (numero != null) {
          _telephone.dispose();
          _telephone = SaisieTelephone.depuis(numero);
        }
      });
    } catch (_) {
      setState(() => _erreur = 'Impossible d\'ouvrir tes contacts.');
    }
  }

  Future<void> _enregistrer() async {
    setState(() {
      _enregistrement = true;
      _erreur = null;
    });
    final depot = ClientesDepot.instance;
    final telephone = _telephoneVide ? null : _telephone.complet;
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();

    if (telephone != null) {
      final doublon = await depot.parTelephone(telephone, sauf: widget.cliente?.id);
      if (doublon != null) {
        return setState(() {
          _enregistrement = false;
          _erreur = 'Cette cliente existe déjà : ${doublon.nom}.';
        });
      }
    }

    String id;
    if (_modification) {
      id = widget.cliente!.id;
      await depot.modifierCliente(
        id,
        ClientesCompanion(nom: Value(_nom.text.trim()), telephone: Value(telephone), note: Value(note)),
      );
    } else {
      id = await depot.ajouterCliente(nom: _nom.text.trim(), telephone: telephone, note: note);
    }
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.creme,
        surfaceTintColor: Colors.transparent,
        title: Text(_modification ? 'Modifier la cliente' : 'Nouvelle cliente', style: AppText.section),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          OutlinedButton.icon(
            onPressed: _importer,
            icon: const Icon(Icons.contacts_outlined),
            label: const Text('Importer depuis mes contacts'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.bissap,
              side: const BorderSide(color: AppColors.bissapDoux, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: AppText.bouton,
            ),
          ),
          const Etiquette('Nom *'),
          TextField(
            controller: _nom,
            autofocus: !_modification && widget.nomPropose == null,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Kossiwa'),
            inputFormatters: [LengthLimitingTextInputFormatter(60)],
            onChanged: (_) => setState(() {}),
          ),
          const Etiquette('Téléphone'),
          ChampTelephone(saisie: _telephone, onChanged: () => setState(() {})),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('Conseillé : pour WhatsApp, l\'appel et les relances.', style: AppText.petit),
          ),
          const Etiquette('Note'),
          TextField(
            controller: _note,
            maxLength: 200,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Ex. livrer au bureau'),
          ),
          if (_erreur != null) ...[
            const SizedBox(height: 8),
            Text(_erreur!, style: AppText.corps.copyWith(color: AppColors.piment)),
          ],
          const SizedBox(height: 20),
          BoutonPrincipal(label: 'Enregistrer', onPressed: _pret ? _enregistrer : null, chargement: _enregistrement),
        ],
      ),
    );
  }
}
