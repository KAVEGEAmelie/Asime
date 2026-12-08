import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../../shared/widgets/champ_telephone.dart';
import '../connexion/connexion.dart';

/// Feuille « Modifier » d'un champ du profil. [enregistrer] reçoit la nouvelle
/// valeur (null si le champ est vidé) ; ses erreurs s'affichent dans la feuille.
Future<void> modifierChamp(
  BuildContext context, {
  required String titre,
  required String? valeur,
  required Future<void> Function(String? valeur) enregistrer,
  String? indice,
  String? prefixe,
  String? avertissement,
  int max = 60,
  int lignes = 1,
  bool obligatoire = false,
  bool telephone = false,
  TextCapitalization majuscules = TextCapitalization.sentences,
  List<TextInputFormatter>? filtres,
  String? Function(String valeur)? verifier,
  String? Function(String valeur)? apercu,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.creme,
    showDragHandle: true,
    builder: (_) => _FeuilleChamp(
      titre: titre,
      valeur: valeur,
      enregistrer: enregistrer,
      indice: indice,
      prefixe: prefixe,
      avertissement: avertissement,
      max: max,
      lignes: lignes,
      obligatoire: obligatoire,
      telephone: telephone,
      majuscules: majuscules,
      filtres: filtres,
      verifier: verifier,
      apercu: apercu,
    ),
  );
}

class _FeuilleChamp extends StatefulWidget {
  const _FeuilleChamp({
    required this.titre,
    required this.valeur,
    required this.enregistrer,
    required this.indice,
    required this.prefixe,
    required this.avertissement,
    required this.max,
    required this.lignes,
    required this.obligatoire,
    required this.telephone,
    required this.majuscules,
    required this.filtres,
    required this.verifier,
    required this.apercu,
  });

  final String titre;
  final String? valeur;
  final Future<void> Function(String? valeur) enregistrer;
  final String? indice;
  final String? prefixe;
  final String? avertissement;
  final int max;
  final int lignes;
  final bool obligatoire;
  final bool telephone;
  final TextCapitalization majuscules;
  final List<TextInputFormatter>? filtres;
  final String? Function(String valeur)? verifier;

  /// Message qui suit la saisie (ex. le nouveau lien du menu).
  final String? Function(String valeur)? apercu;

  @override
  State<_FeuilleChamp> createState() => _FeuilleChampState();
}

class _FeuilleChampState extends State<_FeuilleChamp> {
  late final _texte = TextEditingController(text: widget.telephone ? null : widget.valeur);
  late final _numero = SaisieTelephone.depuis(widget.telephone ? widget.valeur : null);
  bool _occupe = false;
  String? _erreur;

  @override
  void dispose() {
    _texte.dispose();
    _numero.dispose();
    super.dispose();
  }

  String get _saisie => widget.telephone ? (_numero.numero.text.isEmpty ? '' : _numero.complet) : _texte.text.trim();

  bool get _pret {
    final v = _saisie;
    if (v.isEmpty) return !widget.obligatoire;
    if (widget.telephone && !_numero.valide) return false;
    return v != (widget.valeur ?? '');
  }

  Future<void> _valider() async {
    final v = _saisie;
    final probleme = v.isEmpty ? null : widget.verifier?.call(v);
    if (probleme != null) return setState(() => _erreur = probleme);
    setState(() {
      _occupe = true;
      _erreur = null;
    });
    try {
      await widget.enregistrer(v.isEmpty ? null : v);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _occupe = false;
          _erreur = messageErreur(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.titre, style: AppText.section),
          const SizedBox(height: 16),
          if (widget.telephone)
            ChampTelephone(saisie: _numero, autofocus: true, onChanged: () => setState(() {}))
          else
            TextField(
              controller: _texte,
              autofocus: true,
              minLines: widget.lignes,
              maxLines: widget.lignes,
              maxLength: widget.lignes > 1 ? widget.max : null,
              textCapitalization: widget.majuscules,
              inputFormatters: [LengthLimitingTextInputFormatter(widget.max), ...?widget.filtres],
              decoration: InputDecoration(
                hintText: widget.indice,
                prefixText: widget.prefixe,
                prefixStyle: AppText.corps.copyWith(color: AppColors.gris),
              ),
              onChanged: (_) => setState(() => _erreur = null),
              onSubmitted: (_) => _pret ? _valider() : null,
            ),
          if (widget.apercu?.call(_saisie) case final message?) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.link_rounded, size: 18, color: AppColors.pimentTexte),
                const SizedBox(width: 8),
                Expanded(child: Text(message, style: AppText.petit.copyWith(color: AppColors.pimentTexte))),
              ],
            ),
          ],
          if (widget.avertissement != null) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.pimentTexte),
                const SizedBox(width: 8),
                Expanded(child: Text(widget.avertissement!, style: AppText.petit.copyWith(color: AppColors.pimentTexte))),
              ],
            ),
          ],
          if (_erreur != null) ...[
            const SizedBox(height: 10),
            Text(_erreur!, style: AppText.fort.copyWith(color: AppColors.piment, fontSize: 14)),
          ],
          const SizedBox(height: 18),
          BoutonPrincipal(label: 'Enregistrer', chargement: _occupe, onPressed: _pret ? _valider : null),
        ],
      ),
    );
  }
}
