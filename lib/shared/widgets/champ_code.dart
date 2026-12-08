import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

/// Cases de saisie d'un code (SMS à 6 chiffres ou PIN à 4 chiffres).
/// Un seul vrai champ, invisible, pour garder le remplissage automatique du SMS.
class ChampCode extends StatefulWidget {
  const ChampCode({
    super.key,
    required this.longueur,
    required this.onComplet,
    this.masque = false,
    this.autofocus = true,
    this.erreur = false,
    this.actif = true,
    this.controller,
  });

  final int longueur;
  final ValueChanged<String> onComplet;
  final bool masque;
  final bool autofocus;
  final bool erreur;
  final bool actif;
  final TextEditingController? controller;

  @override
  State<ChampCode> createState() => _ChampCodeState();
}

class _ChampCodeState extends State<ChampCode> {
  late final _controller = widget.controller ?? TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changement);
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.removeListener(_changement);
    if (widget.controller == null) _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changement() {
    setState(() {});
    if (_controller.text.length == widget.longueur) widget.onComplet(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final texte = _controller.text;
    return GestureDetector(
      onTap: () => _focus.requestFocus(),
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.longueur; i++)
                _Case(
                  chiffre: i < texte.length ? (widget.masque ? '•' : texte[i]) : '',
                  courante: _focus.hasFocus && i == texte.length,
                  erreur: widget.erreur,
                ),
            ],
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                enabled: widget.actif,
                keyboardType: TextInputType.number,
                autofillHints: widget.masque ? null : const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.longueur),
                ],
                showCursor: false,
                enableInteractiveSelection: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Case extends StatelessWidget {
  const _Case({required this.chiffre, required this.courante, required this.erreur});

  final String chiffre;
  final bool courante;
  final bool erreur;

  @override
  Widget build(BuildContext context) {
    final bordure = erreur
        ? AppColors.piment
        : courante
            ? AppColors.bissap
            : AppColors.ligne;
    return Container(
      width: 44,
      height: 56,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.blanc,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: bordure, width: 2),
      ),
      child: Text(chiffre, style: AppText.montantM),
    );
  }
}
