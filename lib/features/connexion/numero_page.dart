import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/liens.dart';
import '../../app/theme.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../../shared/widgets/champ_telephone.dart';
import 'connexion.dart';

/// Écran 4.2 — numéro de téléphone.
class NumeroPage extends StatefulWidget {
  const NumeroPage({super.key});

  @override
  State<NumeroPage> createState() => _NumeroPageState();
}

class _NumeroPageState extends State<NumeroPage> {
  final _telephone = SaisieTelephone();
  late final _lienConditions = TapGestureRecognizer()..onTap = () => launchUrl(Liens.conditions);
  bool _conditionsAcceptees = false;
  bool _envoi = false;
  String? _erreur;

  @override
  void dispose() {
    _telephone.dispose();
    _lienConditions.dispose();
    super.dispose();
  }

  Future<void> _recevoirCode() async {
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      await Connexion.instance.envoyerCode(_telephone.complet);
      if (mounted) context.push('/connexion/code');
    } catch (e) {
      setState(() => _erreur = messageErreur(e));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pret = _telephone.valide && _conditionsAcceptees;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            const Text('Ton numéro', style: AppText.ecran),
            const SizedBox(height: 8),
            Text('On t\'envoie un code par SMS pour te connecter. Pas d\'e-mail, pas de mot de passe.',
                style: AppText.corps.copyWith(color: AppColors.gris)),
            const SizedBox(height: 28),
            ChampTelephone(saisie: _telephone, autofocus: true, onChanged: () => setState(() {})),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _conditionsAcceptees,
                  activeColor: AppColors.bissap,
                  onChanged: (v) => setState(() => _conditionsAcceptees = v ?? false),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text.rich(
                      TextSpan(
                        style: AppText.corps,
                        children: [
                          const TextSpan(text: 'J\'accepte les '),
                          TextSpan(
                            text: 'conditions d\'utilisation et la politique de confidentialité',
                            style: const TextStyle(color: AppColors.bissap, decoration: TextDecoration.underline),
                            recognizer: _lienConditions,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 12),
              Text(_erreur!, style: AppText.corps.copyWith(color: AppColors.piment)),
            ],
            const SizedBox(height: 24),
            BoutonPrincipal(label: 'Recevoir mon code', onPressed: pret ? _recevoirCode : null, chargement: _envoi),
          ],
        ),
      ),
    );
  }
}
