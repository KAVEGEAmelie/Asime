import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../shared/widgets/champ_code.dart';
import 'connexion.dart';

/// Écran 4.5 — création du code PIN, ou déverrouillage à l'ouverture.
class PinPage extends StatefulWidget {
  const PinPage({super.key});

  @override
  State<PinPage> createState() => _PinPageState();
}

class _PinPageState extends State<PinPage> {
  final _code = TextEditingController();
  String? _premierPin; // création : PIN saisi une première fois, à confirmer
  String? _erreur;
  bool _occupe = false;

  Connexion get _session => Connexion.instance;
  bool get _creation => _session.etat == EtatConnexion.pinACreer;

  @override
  void initState() {
    super.initState();
    if (!_creation && _session.biometrieActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _session.deverrouillerParBiometrie());
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _saisi(String pin) async {
    _code.clear();
    if (_creation) return _etapeCreation(pin);

    setState(() => _occupe = true);
    try {
      if (!await _session.verifierPin(pin) && mounted) {
        final restants = _session.essaisPinRestants;
        setState(() => _erreur = 'Code incorrect · $restants essai${restants > 1 ? 's' : ''} restant${restants > 1 ? 's' : ''}');
      }
    } catch (e) {
      // Après 5 erreurs, l'envoi du SMS a pu échouer (pas de réseau).
      if (mounted) setState(() => _erreur = messageErreur(e));
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _etapeCreation(String pin) async {
    if (_premierPin == null) {
      return setState(() {
        _premierPin = pin;
        _erreur = null;
      });
    }
    if (pin != _premierPin) {
      return setState(() {
        _premierPin = null;
        _erreur = 'Les deux codes ne sont pas pareils. Recommence.';
      });
    }
    var biometrie = false;
    if (await _session.biometrieDisponible() && mounted) {
      biometrie = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Ouvrir avec ton empreinte ?'),
              content: const Text('Tu pourras ouvrir Asime avec ton empreinte digitale ou ton visage, sans taper ton code.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Plus tard')),
                FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Activer')),
              ],
            ),
          ) ??
          false;
    }
    await _session.creerPin(pin, biometrie: biometrie);
  }

  Future<void> _codeOublie() async {
    try {
      await _session.pinOublie();
    } catch (e) {
      // L'écran du code SMS s'ouvre quand même : la vendeuse pourra renvoyer le code.
    }
  }

  @override
  Widget build(BuildContext context) {
    final prenom = _session.boutique?['prenom'] as String?;
    final titre = _creation
        ? (_premierPin == null ? 'Choisis ton code PIN' : 'Confirme ton code PIN')
        : (prenom == null ? 'Bonjour' : 'Bonjour, $prenom');
    final sousTitre = _creation
        ? '4 chiffres, pour protéger ta boutique si quelqu\'un prend ton téléphone.'
        : 'Entre ton code PIN.';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
          children: [
            const Icon(Icons.lock_outline, size: 40, color: AppColors.bissap),
            const SizedBox(height: 16),
            Text(titre, style: AppText.ecran, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(sousTitre, style: AppText.corps.copyWith(color: AppColors.gris), textAlign: TextAlign.center),
            const SizedBox(height: 32),
            ChampCode(
              // Nouvelle clé à chaque étape pour remettre le clavier.
              key: ValueKey(_premierPin == null),
              longueur: 4,
              masque: true,
              controller: _code,
              erreur: _erreur != null,
              actif: !_occupe,
              onComplet: _saisi,
            ),
            const SizedBox(height: 16),
            if (_erreur != null)
              Text(_erreur!, style: AppText.fort.copyWith(color: AppColors.piment), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            if (!_creation) ...[
              if (_session.biometrieActive)
                TextButton.icon(
                  onPressed: _session.deverrouillerParBiometrie,
                  icon: const Icon(Icons.fingerprint, color: AppColors.bissap),
                  label: Text('Utiliser mon empreinte', style: AppText.bouton.copyWith(color: AppColors.bissap)),
                ),
              TextButton(
                onPressed: _codeOublie,
                child: Text('Code oublié', style: AppText.bouton.copyWith(color: AppColors.bissap)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
