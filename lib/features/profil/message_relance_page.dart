import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../clientes/clientes_depot.dart';
import '../connexion/connexion.dart';

/// Cahier §10.1 — modifier le message envoyé quand on relance une cliente.
class MessageRelancePage extends StatefulWidget {
  const MessageRelancePage({super.key});

  @override
  State<MessageRelancePage> createState() => _MessageRelancePageState();
}

class _MessageRelancePageState extends State<MessageRelancePage> {
  static const _variables = ['[prénom]', '[montant]', '[date]', '[numéro]', '[boutique]'];
  static const _defaut = ClientesDepot.messageRelanceParDefaut;

  late final _message = TextEditingController(
    text: Connexion.instance.boutique?['message_relance'] as String? ?? _defaut,
  );
  bool _occupe = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  /// Insère la variable là où se trouve le curseur.
  void _inserer(String variable) {
    final texte = _message.text;
    final sel = _message.selection;
    final debut = sel.isValid ? sel.start : texte.length;
    final fin = sel.isValid ? sel.end : texte.length;
    _message.value = TextEditingValue(
      text: texte.replaceRange(debut, fin, variable),
      selection: TextSelection.collapsed(offset: debut + variable.length),
    );
    setState(() {});
  }

  Future<void> _enregistrer() async {
    setState(() => _occupe = true);
    final texte = _message.text.trim();
    try {
      // Le message par défaut n'est pas recopié : il pourra évoluer avec l'appli.
      await Connexion.instance.modifierBoutique({'message_relance': texte == _defaut ? null : texte});
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message enregistré')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _occupe = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreur(e))));
    }
  }

  String get _apercu {
    final boutique = Connexion.instance.boutique ?? {};
    final numero = [boutique['numero_mixx'], boutique['numero_moov'], boutique['whatsapp']]
        .firstWhere((n) => n != null && (n as String).isNotEmpty, orElse: () => '+228 90 00 00 00') as String;
    return ClientesDepot.remplirMessage(
      _message.text,
      prenomCliente: 'Kossiwa',
      montant: 3000,
      date: '28 oct.',
      numero: numero,
      boutique: (boutique['nom'] as String?) ?? 'Ma boutique',
    );
  }

  @override
  Widget build(BuildContext context) {
    final texte = _message.text.trim();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.creme,
        surfaceTintColor: Colors.transparent,
        title: const Text('Message de relance', style: AppText.section),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('Il s\'ouvre dans WhatsApp quand tu relances une cliente. Touche une variable pour l\'ajouter.',
              style: AppText.corps.copyWith(color: AppColors.gris)),
          const SizedBox(height: 14),
          TextField(
            controller: _message,
            minLines: 5,
            maxLines: 9,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in _variables)
                ActionChip(
                  label: Text(v, style: AppText.bouton.copyWith(color: AppColors.bissap)),
                  backgroundColor: AppColors.blanc,
                  side: const BorderSide(color: AppColors.bissapDoux),
                  shape: const StadiumBorder(),
                  onPressed: () => _inserer(v),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const Text('Aperçu', style: AppText.fort),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFDCF8C6), // bulle WhatsApp
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(_apercu, style: AppText.corps),
          ),
          const SizedBox(height: 10),
          if (texte != _defaut)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _message.text = _defaut),
                icon: const Icon(Icons.restart_alt_rounded, color: AppColors.bissap),
                label: Text('Revenir au message par défaut', style: AppText.bouton.copyWith(color: AppColors.bissap)),
              ),
            ),
          const SizedBox(height: 16),
          BoutonPrincipal(label: 'Enregistrer', chargement: _occupe, onPressed: texte.length < 10 ? null : _enregistrer),
        ],
      ),
    );
  }
}
