import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../shared/widgets/champ_code.dart';
import 'connexion.dart';

/// Écran 4.3 — code SMS. Sert aussi après « Code oublié » (écran 4.5).
class CodePage extends StatefulWidget {
  const CodePage({super.key});

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  static const _delaiRenvoi = 60;

  final _code = TextEditingController();
  Timer? _minuteur;
  int _secondes = _delaiRenvoi;
  bool _verification = false;
  String? _erreur;

  Connexion get _session => Connexion.instance;

  @override
  void initState() {
    super.initState();
    _lancerMinuteur();
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _lancerMinuteur() {
    _secondes = _delaiRenvoi;
    _minuteur?.cancel();
    _minuteur = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _secondes--);
      if (_secondes <= 0) t.cancel();
    });
  }

  Future<void> _verifier(String code) async {
    setState(() {
      _verification = true;
      _erreur = null;
    });
    try {
      await _session.verifierCode(code);
      // Le routeur ouvre l'écran suivant.
    } catch (e) {
      _code.clear();
      if (mounted) setState(() => _erreur = messageErreur(e));
    } finally {
      if (mounted) setState(() => _verification = false);
    }
  }

  Future<void> _renvoyer() async {
    setState(() => _erreur = null);
    try {
      await _session.envoyerCode(_session.telephone!);
      _lancerMinuteur();
    } catch (e) {
      setState(() => _erreur = messageErreur(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloque = _session.codeBloqueJusqua != null;
    final pinOublie = _session.etat == EtatConnexion.pinOublie;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Text(pinOublie ? 'Nouveau code PIN' : 'Code reçu par SMS', style: AppText.ecran),
            const SizedBox(height: 8),
            Text('Entre le code à 6 chiffres envoyé au ${_session.telephone ?? ''}.',
                style: AppText.corps.copyWith(color: AppColors.gris)),
            const SizedBox(height: 28),
            ChampCode(
              longueur: 6,
              controller: _code,
              erreur: _erreur != null,
              actif: !bloque && !_verification,
              onComplet: _verifier,
            ),
            const SizedBox(height: 16),
            if (_verification)
              const Center(child: CircularProgressIndicator(color: AppColors.bissap))
            else if (_erreur != null)
              Text(_erreur!, style: AppText.fort.copyWith(color: AppColors.piment), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            TextButton(
              onPressed: _secondes > 0 || bloque ? null : _renvoyer,
              child: Text(
                _secondes > 0 ? 'Renvoyer le code dans $_secondes s' : 'Renvoyer le code',
                style: AppText.bouton.copyWith(color: _secondes > 0 ? AppColors.gris : AppColors.bissap),
              ),
            ),
            if (!pinOublie)
              TextButton(
                onPressed: () => context.pop(),
                child: Text('Changer de numéro', style: AppText.bouton.copyWith(color: AppColors.bissap)),
              ),
          ],
        ),
      ),
    );
  }
}
