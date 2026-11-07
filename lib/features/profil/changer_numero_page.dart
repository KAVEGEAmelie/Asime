import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../shared/format.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../../shared/widgets/champ_code.dart';
import '../../shared/widgets/champ_telephone.dart';
import '../connexion/connexion.dart';

/// Cahier §10.2 — nouveau numéro de connexion, confirmé par un code SMS.
/// Le numéro WhatsApp de la boutique ne change pas (il se modifie à part).
class ChangerNumeroPage extends StatefulWidget {
  const ChangerNumeroPage({super.key});

  @override
  State<ChangerNumeroPage> createState() => _ChangerNumeroPageState();
}

class _ChangerNumeroPageState extends State<ChangerNumeroPage> {
  final _saisie = SaisieTelephone();
  final _code = TextEditingController();
  String? _numero; // renseigné une fois le SMS envoyé
  String? _erreur;
  bool _occupe = false;

  @override
  void dispose() {
    _saisie.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    setState(() {
      _occupe = true;
      _erreur = null;
    });
    try {
      await Connexion.instance.demanderChangementNumero(_saisie.complet);
      if (mounted) setState(() => _numero = _saisie.complet);
    } catch (e) {
      if (mounted) setState(() => _erreur = messageErreur(e));
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _confirmer(String code) async {
    setState(() {
      _occupe = true;
      _erreur = null;
    });
    try {
      await Connexion.instance.confirmerChangementNumero(_numero!, code);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Numéro de connexion changé')));
    } catch (e) {
      if (!mounted) return;
      _code.clear();
      setState(() {
        _occupe = false;
        _erreur = messageErreur(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final numero = _numero;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.creme,
        surfaceTintColor: Colors.transparent,
        title: const Text('Numéro de connexion', style: AppText.section),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (numero == null) ...[
            Text('Ton nouveau numéro recevra un code par SMS. Tes données ne changent pas.',
                style: AppText.corps.copyWith(color: AppColors.gris)),
            const SizedBox(height: 18),
            ChampTelephone(saisie: _saisie, autofocus: true, onChanged: () => setState(() {})),
            const SizedBox(height: 18),
            BoutonPrincipal(
              label: 'Recevoir mon code',
              chargement: _occupe,
              onPressed: _saisie.valide ? _envoyer : null,
            ),
          ] else ...[
            Text('Entre le code à 6 chiffres envoyé au ${telephone(numero)}.',
                style: AppText.corps.copyWith(color: AppColors.gris)),
            const SizedBox(height: 24),
            ChampCode(
              longueur: 6,
              controller: _code,
              erreur: _erreur != null,
              actif: !_occupe,
              onComplet: _confirmer,
            ),
          ],
          if (_erreur != null) ...[
            const SizedBox(height: 14),
            Text(_erreur!, style: AppText.fort.copyWith(color: AppColors.piment), textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
