import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../format.dart';

/// Champ de montant (cahier §3) : clavier numérique, séparateur de milliers
/// automatique (1 500) et suffixe « F ».
class ChampMontant extends StatelessWidget {
  const ChampMontant({super.key, required this.controller, this.onChanged, this.autofocus = false, this.hint = '0'});

  final TextEditingController controller;
  final ValueChanged<int?>? onChanged;
  final bool autofocus;
  final String hint;

  /// Montant saisi, ou null si le champ est vide.
  static int? valeur(TextEditingController c) => int.tryParse(c.text.replaceAll(RegExp(r'\D'), ''));

  /// Texte à mettre dans le champ pour un montant donné.
  static String texte(int? montant) => montant == null ? '' : milliers(montant);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      style: AppText.montantS,
      decoration: InputDecoration(
        hintText: hint,
        suffixText: 'F',
        suffixStyle: AppText.montantS.copyWith(color: AppColors.gris),
      ),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9), _Milliers()],
      onChanged: (_) => onChanged?.call(valeur(controller)),
    );
  }
}

class _Milliers extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue ancien, TextEditingValue nouveau) {
    final chiffres = nouveau.text.replaceAll(RegExp(r'\D'), '');
    if (chiffres.isEmpty) return const TextEditingValue();
    final texte = milliers(int.parse(chiffres));
    return TextEditingValue(text: texte, selection: TextSelection.collapsed(offset: texte.length));
  }
}
