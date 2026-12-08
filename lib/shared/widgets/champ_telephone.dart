import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

/// Valeur d'un champ téléphone : indicatif (+228 par défaut, modifiable) + numéro.
class SaisieTelephone {
  SaisieTelephone({String indicatif = '+228', String numero = ''})
      : indicatif = TextEditingController(text: indicatif),
        numero = TextEditingController(text: numero);

  /// Découpe un numéro complet (ex. +22890000000) en indicatif + numéro.
  factory SaisieTelephone.depuis(String? complet) {
    if (complet == null || complet.length < 9) return SaisieTelephone();
    final coupure = complet.startsWith('+228') ? 4 : complet.length - 8;
    return SaisieTelephone(indicatif: complet.substring(0, coupure), numero: complet.substring(coupure));
  }

  final TextEditingController indicatif;
  final TextEditingController numero;

  /// 8 chiffres pour le Togo, 6 à 12 ailleurs.
  bool get valide {
    if (!RegExp(r'^\+\d{1,4}$').hasMatch(indicatif.text)) return false;
    final n = numero.text.length;
    return indicatif.text == '+228' ? n == 8 : n >= 6 && n <= 12;
  }

  /// Format international, ex. +22890000000.
  String get complet => '${indicatif.text}${numero.text}';

  void dispose() {
    indicatif.dispose();
    numero.dispose();
  }
}

class ChampTelephone extends StatelessWidget {
  const ChampTelephone({super.key, required this.saisie, this.onChanged, this.autofocus = false});

  final SaisieTelephone saisie;
  final VoidCallback? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 84,
          child: TextField(
            controller: saisie.indicatif,
            keyboardType: TextInputType.phone,
            style: AppText.fort,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[+\d]')), LengthLimitingTextInputFormatter(5)],
            onChanged: (_) => onChanged?.call(),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: saisie.numero,
            autofocus: autofocus,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            style: AppText.fort,
            decoration: const InputDecoration(hintText: '90 00 00 00'),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(12)],
            onChanged: (_) => onChanged?.call(),
          ),
        ),
      ],
    );
  }
}
