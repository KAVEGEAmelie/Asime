import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/calculs.dart';
import '../../data/donnees.dart';
import '../../shared/format.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../../shared/widgets/champ_montant.dart';
import '../../shared/widgets/elements.dart';
import 'choisir_cliente.dart';
import 'clientes_depot.dart';

/// Fenêtre 8.4 « Enregistrer un paiement ». La cliente et la commande sont
/// préremplies quand on vient d'une fiche ou d'une commande.
Future<void> ouvrirEncaisser(BuildContext context, {Cliente? cliente, Commande? commande}) async {
  final enregistre = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: AppColors.creme,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: _Encaisser(cliente: cliente, commande: commande),
    ),
  );
  if (enregistre == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Paiement enregistré')));
  }
}

class _Encaisser extends StatefulWidget {
  const _Encaisser({this.cliente, this.commande});

  final Cliente? cliente;
  final Commande? commande;

  @override
  State<_Encaisser> createState() => _EncaisserState();
}

class _EncaisserState extends State<_Encaisser> {
  final _montant = TextEditingController();
  late Cliente? _cliente = widget.cliente ?? Donnees.instance.actuel.cliente(widget.commande?.clienteId);
  late Commande? _commande = widget.commande;
  String _moyen = 'cash';
  DateTime _date = maintenant();
  bool _enregistrement = false;

  @override
  void initState() {
    super.initState();
    _preremplir();
  }

  @override
  void dispose() {
    _montant.dispose();
    super.dispose();
  }

  /// Montant prérempli avec le reste dû (commande) ou le solde (cliente).
  void _preremplir() {
    final comptes = Donnees.instance.actuel.comptes;
    final du = _commande != null
        ? comptes.resteDu(_commande!)
        : (_cliente != null ? comptes.solde(_cliente!.id) : 0);
    _montant.text = du > 0 ? ChampMontant.texte(du) : '';
  }

  Future<void> _choisirCliente() async {
    final choix = await choisirCliente(context);
    if (choix?.cliente == null) return;
    setState(() {
      _cliente = choix!.cliente;
      _commande = null;
      _preremplir();
    });
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date.toLocal(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      locale: const Locale('fr'),
    );
    if (date == null) return;
    final n = DateTime.now();
    setState(() => _date = DateTime(date.year, date.month, date.day, n.hour, n.minute).toUtc());
  }

  Future<void> _enregistrer() async {
    setState(() => _enregistrement = true);
    await ClientesDepot.instance.enregistrerPaiement(
      montant: ChampMontant.valeur(_montant)!,
      moyen: _moyen,
      clienteId: _cliente?.id,
      commandeId: _commande?.id,
      date: _date,
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final donnees = Donnees.instance.actuel;
    final dues = _cliente == null
        ? const <Commande>[]
        : [for (final c in donnees.comptes.commandesDe(_cliente!.id)) if (donnees.comptes.resteDu(c) > 0) c];
    final montant = ChampMontant.valeur(_montant) ?? 0;
    final pret = montant > 0 && (_cliente != null || _commande != null);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Encaisser', style: AppText.ecran),
          const Etiquette('Cliente'),
          Material(
            color: AppColors.blanc,
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: _cliente == null
                  ? const Icon(Icons.person_search_rounded, color: AppColors.bissap)
                  : Avatar(nom: _cliente!.nom, taille: 36),
              title: Text(_cliente?.nom ?? (_commande != null ? 'Sans nom' : 'Choisir la cliente'), style: AppText.fort),
              trailing: widget.commande == null ? const Icon(Icons.expand_more_rounded) : null,
              onTap: widget.commande == null ? _choisirCliente : null,
            ),
          ),
          const Etiquette('Montant'),
          ChampMontant(controller: _montant, autofocus: _montant.text.isEmpty, onChanged: (_) => setState(() {})),
          const Etiquette('Moyen'),
          Wrap(
            spacing: 8,
            children: [
              for (final MapEntry(key: cle, value: label) in moyensPaiement.entries)
                PuceFiltre(label: label, active: _moyen == cle, onTap: () => setState(() => _moyen = cle)),
            ],
          ),
          if (widget.commande == null && dues.isNotEmpty) ...[
            const Etiquette('Commande concernée'),
            DropdownButtonFormField<String?>(
              initialValue: _commande?.id,
              isExpanded: true,
              items: [
                const DropdownMenuItem(value: null, child: Text('Aucune · les plus anciennes d\'abord')),
                for (final c in dues)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text('${jourRelatif(c.createdAt)} · reste ${fcfa(donnees.comptes.resteDu(c))}'),
                  ),
              ],
              onChanged: (id) => setState(() {
                _commande = dues.where((c) => c.id == id).firstOrNull;
                _preremplir();
              }),
            ),
          ],
          const Etiquette('Date'),
          Material(
            color: AppColors.blanc,
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              leading: const Icon(Icons.event_rounded, color: AppColors.gris),
              title: Text(Comptes.memeJour(_date, maintenant()) ? 'Aujourd\'hui' : dateLongue(_date), style: AppText.fort),
              onTap: _choisirDate,
            ),
          ),
          const SizedBox(height: 24),
          BoutonPrincipal(
            label: montant > 0 ? 'Enregistrer le paiement · ${fcfa(montant)}' : 'Enregistrer le paiement',
            onPressed: pret ? _enregistrer : null,
            chargement: _enregistrement,
          ),
        ],
      ),
    );
  }
}
