import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../shared/widgets/champ_code.dart';
import '../connexion/connexion.dart';

/// Cahier §10.2 — ancien PIN, puis le nouveau deux fois.
class ChangerPinPage extends StatefulWidget {
  const ChangerPinPage({super.key});

  @override
  State<ChangerPinPage> createState() => _ChangerPinPageState();
}

enum _Etape { ancien, nouveau, confirmation }

class _ChangerPinPageState extends State<ChangerPinPage> {
  final _code = TextEditingController();
  _Etape _etape = _Etape.ancien;
  String? _ancien;
  String? _nouveau;
  String? _erreur;
  bool _occupe = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _etapeSuivante(_Etape etape, {String? erreur}) {
    _code.clear();
    setState(() {
      _etape = etape;
      _erreur = erreur;
    });
  }

  Future<void> _saisi(String pin) async {
    switch (_etape) {
      case _Etape.ancien:
        _ancien = pin;
        _etapeSuivante(_Etape.nouveau);
      case _Etape.nouveau:
        if (pin == _ancien) {
          _code.clear();
          return setState(() => _erreur = 'Choisis un code différent de l\'ancien.');
        }
        _nouveau = pin;
        _etapeSuivante(_Etape.confirmation);
      case _Etape.confirmation:
        if (pin != _nouveau) {
          HapticFeedback.mediumImpact();
          return _etapeSuivante(_Etape.nouveau, erreur: 'Les deux codes ne sont pas pareils. Recommence.');
        }
        setState(() => _occupe = true);
        final ok = await Connexion.instance.changerPin(_ancien!, pin);
        if (!mounted) return;
        if (!ok) {
          setState(() => _occupe = false);
          HapticFeedback.mediumImpact();
          return _etapeSuivante(_Etape.ancien, erreur: 'L\'ancien code n\'est pas le bon.');
        }
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code PIN changé')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (titre, sousTitre) = switch (_etape) {
      _Etape.ancien => ('Ton code actuel', 'Pour vérifier que c\'est bien toi.'),
      _Etape.nouveau => ('Nouveau code', 'Choisis 4 chiffres faciles à retenir pour toi.'),
      _Etape.confirmation => ('Confirme le code', 'Tape encore le nouveau code.'),
    };
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.creme, surfaceTintColor: Colors.transparent),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.lock_reset_rounded, size: 44, color: AppColors.bissap),
              const SizedBox(height: 16),
              Text(titre, style: AppText.ecran.copyWith(fontSize: 26), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(sousTitre, style: AppText.corps.copyWith(color: AppColors.gris), textAlign: TextAlign.center),
              const SizedBox(height: 32),
              ChampCode(
                // Nouvelle clé à chaque étape pour remettre le clavier.
                key: ValueKey(_etape),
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
            ],
          ),
        ),
      ),
    );
  }
}
