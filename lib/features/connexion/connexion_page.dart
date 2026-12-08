import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/liens.dart';
import '../../app/theme.dart';
import '../../shared/widgets/bouton_principal.dart';
import 'connexion.dart';

/// Écran 4.2 — connexion avec le compte Google du téléphone (gratuit, sans SMS).
/// Sert aussi après « Code oublié » (écran 4.5) : même compte, puis nouveau PIN.
class ConnexionPage extends StatefulWidget {
  const ConnexionPage({super.key});

  @override
  State<ConnexionPage> createState() => _ConnexionPageState();
}

class _ConnexionPageState extends State<ConnexionPage> {
  late final _lienConditions = TapGestureRecognizer()..onTap = () => launchUrl(Liens.conditions);
  bool _conditionsAcceptees = false;
  bool _envoi = false;
  String? _erreur;

  Connexion get _session => Connexion.instance;
  bool get _pinOublie => _session.etat == EtatConnexion.pinOublie;

  @override
  void dispose() {
    _lienConditions.dispose();
    super.dispose();
  }

  Future<void> _continuer() async {
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      await _session.connecterAvecGoogle();
      // Le routeur ouvre l'écran suivant.
    } on ConnexionAnnulee {
      // Fenêtre Google fermée : on reste ici, sans message.
    } catch (e) {
      if (mounted) setState(() => _erreur = messageErreur(e));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Après « Code oublié », les conditions ont déjà été acceptées.
    final pret = _pinOublie || _conditionsAcceptees;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Text(_pinOublie ? 'Code PIN oublié' : 'Connecte-toi', style: AppText.ecran),
            const SizedBox(height: 8),
            Text(
              _pinOublie
                  ? 'Reconnecte-toi avec le même compte Google, puis choisis un nouveau code PIN.'
                  : 'Avec le compte Google de ton téléphone, en un geste. Pas de mot de passe, pas de code à attendre.',
              style: AppText.corps.copyWith(color: AppColors.gris),
            ),
            const SizedBox(height: 28),
            if (!_pinOublie)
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
            BoutonPrincipal(label: 'Continuer avec Google', onPressed: pret ? _continuer : null, chargement: _envoi),
          ],
        ),
      ),
    );
  }
}
