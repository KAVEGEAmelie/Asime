import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/liens.dart';
import '../../app/theme.dart';
import '../../shared/format.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../../shared/widgets/champ_telephone.dart';
import 'connexion.dart';

/// Écran 4.4 — créer ma boutique (nouveau compte uniquement).
class CreerBoutiquePage extends StatefulWidget {
  const CreerBoutiquePage({super.key});

  @override
  State<CreerBoutiquePage> createState() => _CreerBoutiquePageState();
}

enum _EtatLien { vide, invalide, verification, disponible, pris, horsLigne }

class _CreerBoutiquePageState extends State<CreerBoutiquePage> {
  static const _activites = {
    'nourriture': 'Nourriture',
    'boissons': 'Boissons',
    'cosmetique': 'Cosmétique',
    'bijoux': 'Bijoux',
    'mode': 'Mode',
    'revente': 'Revente',
    'savons_bien_etre': 'Savons et bien-être',
    'services': 'Services',
    'autre': 'Autre',
  };

  final _prenom = TextEditingController();
  final _nom = TextEditingController();
  final _lien = TextEditingController();
  final _ville = TextEditingController();
  final _zones = TextEditingController();
  final _horaires = TextEditingController();
  final _activiteAutre = TextEditingController();
  late final _whatsapp = SaisieTelephone.depuis(Connexion.instance.telephone);

  String? _activite;
  bool _lienModifieALaMain = false;
  _EtatLien _etatLien = _EtatLien.vide;
  Timer? _attenteVerification;
  bool _creation = false;
  String? _erreur;

  @override
  void dispose() {
    for (final c in [_prenom, _nom, _lien, _ville, _zones, _horaires, _activiteAutre]) {
      c.dispose();
    }
    _whatsapp.dispose();
    _attenteVerification?.cancel();
    super.dispose();
  }

  static bool _lienValide(String lien) => RegExp(r'^[a-z0-9-]{3,40}$').hasMatch(lien);

  void _nomChange(String nom) {
    if (!_lienModifieALaMain) {
      _lien.text = lienDepuisNom(nom);
      _verifierLien();
    }
    setState(() {});
  }

  void _verifierLien() {
    _attenteVerification?.cancel();
    final lien = _lien.text;
    if (lien.isEmpty) return setState(() => _etatLien = _EtatLien.vide);
    if (!_lienValide(lien)) return setState(() => _etatLien = _EtatLien.invalide);
    setState(() => _etatLien = _EtatLien.verification);
    _attenteVerification = Timer(const Duration(milliseconds: 400), () async {
      _EtatLien resultat;
      try {
        resultat = await Connexion.instance.lienDisponible(lien) ? _EtatLien.disponible : _EtatLien.pris;
      } catch (_) {
        resultat = _EtatLien.horsLigne;
      }
      if (mounted && _lien.text == lien) setState(() => _etatLien = resultat);
    });
  }

  bool get _pret =>
      _nom.text.trim().length >= 2 &&
      _etatLien == _EtatLien.disponible &&
      _activite != null &&
      (_activite != 'autre' || _activiteAutre.text.trim().length >= 2) &&
      _whatsapp.valide;

  Future<void> _creer() async {
    setState(() {
      _creation = true;
      _erreur = null;
    });
    String? texte(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    try {
      await Connexion.instance.creerBoutique({
        'prenom': texte(_prenom),
        'nom': _nom.text.trim(),
        'slug': _lien.text,
        'activite': _activite,
        'activite_autre': _activite == 'autre' ? _activiteAutre.text.trim() : null,
        'whatsapp': _whatsapp.complet,
        'ville': texte(_ville),
        'zones': texte(_zones),
        'horaires': texte(_horaires),
      });
      // Le routeur ouvre l'écran du code PIN.
    } catch (e) {
      if (mounted) setState(() => _erreur = messageErreur(e));
    } finally {
      if (mounted) setState(() => _creation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            const Text('Créer ma boutique', style: AppText.ecran),
            const SizedBox(height: 8),
            Text('Ces informations apparaissent sur ton menu. Tu pourras les changer plus tard.',
                style: AppText.corps.copyWith(color: AppColors.gris)),
            const SizedBox(height: 24),
            const _Etiquette('Ton prénom'),
            TextField(
              controller: _prenom,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Afi'),
              inputFormatters: [LengthLimitingTextInputFormatter(40)],
            ),
            const _Etiquette('Nom de la boutique *'),
            TextField(
              controller: _nom,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Les Crêpes d\'Afi'),
              inputFormatters: [LengthLimitingTextInputFormatter(60)],
              onChanged: _nomChange,
            ),
            const _Etiquette('Lien du menu *'),
            TextField(
              controller: _lien,
              autocorrect: false,
              decoration: InputDecoration(
                prefixText: '${Liens.domaineMenu}/',
                prefixStyle: AppText.corps.copyWith(color: AppColors.gris),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-z0-9-]')),
                LengthLimitingTextInputFormatter(40),
              ],
              onChanged: (_) {
                _lienModifieALaMain = true;
                _verifierLien();
              },
            ),
            _MessageLien(_etatLien),
            const _Etiquette('Ce que je vends *'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(key: cle, value: label) in _activites.entries)
                  ChoiceChip(
                    label: Text(label),
                    selected: _activite == cle,
                    showCheckmark: false,
                    selectedColor: AppColors.bissap,
                    backgroundColor: AppColors.blanc,
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    labelStyle: AppText.bouton.copyWith(color: _activite == cle ? AppColors.blanc : AppColors.encre),
                    onSelected: (_) => setState(() => _activite = cle),
                  ),
              ],
            ),
            if (_activite == 'autre') ...[
              const SizedBox(height: 10),
              TextField(
                controller: _activiteAutre,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Ex. légumes, pagnes, téléphones'),
                inputFormatters: [LengthLimitingTextInputFormatter(40)],
                onChanged: (_) => setState(() {}),
              ),
            ],
            const _Etiquette('Numéro WhatsApp de la boutique *'),
            ChampTelephone(saisie: _whatsapp, onChanged: () => setState(() {})),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Les commandes de ton menu arrivent sur ce numéro.', style: AppText.petit),
            ),
            const _Etiquette('Ville'),
            TextField(
              controller: _ville,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Lomé'),
            ),
            const _Etiquette('Quartiers livrés'),
            TextField(
              controller: _zones,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Bè, Tokoin'),
            ),
            const _Etiquette('Horaires'),
            TextField(
              controller: _horaires,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Ouvert jusqu\'à 20h'),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 16),
              Text(_erreur!, style: AppText.corps.copyWith(color: AppColors.piment)),
            ],
            const SizedBox(height: 28),
            BoutonPrincipal(label: 'Créer ma boutique', onPressed: _pret ? _creer : null, chargement: _creation),
          ],
        ),
      ),
    );
  }
}

class _Etiquette extends StatelessWidget {
  const _Etiquette(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(texte, style: AppText.fort),
    );
  }
}

class _MessageLien extends StatelessWidget {
  const _MessageLien(this.etat);
  final _EtatLien etat;

  @override
  Widget build(BuildContext context) {
    final (texte, couleur) = switch (etat) {
      _EtatLien.vide => (null, AppColors.gris),
      _EtatLien.invalide => ('3 caractères minimum : lettres minuscules, chiffres et tirets.', AppColors.piment),
      _EtatLien.verification => ('Vérification…', AppColors.gris),
      _EtatLien.disponible => ('Disponible', AppColors.feuille),
      _EtatLien.pris => ('Déjà pris', AppColors.piment),
      _EtatLien.horsLigne => ('Pas de connexion internet pour vérifier le lien.', AppColors.piment),
    };
    if (texte == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(texte, style: AppText.petit.copyWith(color: couleur, fontWeight: FontWeight.w700)),
    );
  }
}
