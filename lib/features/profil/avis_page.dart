import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/theme.dart';
import '../../app/version.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../connexion/connexion.dart';

/// Profil > Aide > « Donner mon avis » : idées, problèmes, ce qui plaît.
/// Les avis arrivent dans la table `avis` de Supabase.
class AvisPage extends StatefulWidget {
  const AvisPage({super.key});

  @override
  State<AvisPage> createState() => _AvisPageState();
}

class _AvisPageState extends State<AvisPage> {
  static const _sujets = [
    ('idee', Icons.lightbulb_outline_rounded, 'Une idée'),
    ('probleme', Icons.bug_report_outlined, 'Un problème'),
    ('jaime', Icons.favorite_border_rounded, 'Ce que j\'aime'),
    ('autre', Icons.chat_bubble_outline_rounded, 'Autre chose'),
  ];

  static const _indices = {
    'idee': 'Ex. J\'aimerais pouvoir envoyer une facture à ma cliente…',
    'probleme': 'Ex. Quand j\'ajoute une photo, l\'appli se ferme…',
    'jaime': 'Ex. La relance WhatsApp me fait gagner du temps…',
    'autre': 'Écris ce que tu veux nous dire',
  };

  final _message = TextEditingController();
  String _sujet = 'idee';
  int? _note;
  bool _recontacter = true;
  bool _occupe = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  bool get _pret => _message.text.trim().length >= 3;

  Future<void> _envoyer() async {
    setState(() => _occupe = true);
    try {
      await Supabase.instance.client.from('avis').insert({
        'boutique_id': Connexion.instance.boutiqueId,
        'sujet': _sujet,
        'note': _note,
        'message': _message.text.trim(),
        'recontacter': _recontacter,
        'version_appli': versionAppli,
        'appareil': '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      });
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.favorite_rounded, color: AppColors.bissap, size: 40),
          title: const Text('Merci beaucoup !'),
          content: Text(
            _recontacter
                ? 'On lit chaque message. On te répondra sur WhatsApp si besoin.'
                : 'On lit chaque message, il nous aide à améliorer Asime.',
            textAlign: TextAlign.center,
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _occupe = false);
      final texte = e is PostgrestException && e.message.contains('trop_d_avis')
          ? 'Tu as envoyé beaucoup d\'avis. Réessaie dans une heure.'
          : messageErreur(e);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.creme,
        surfaceTintColor: Colors.transparent,
        title: const Text('Donner mon avis', style: AppText.section),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text('Une idée, un problème, un mot gentil ? Ton avis nous aide à rendre Asime meilleur pour toutes les vendeuses.',
              style: AppText.corps.copyWith(color: AppColors.gris)),
          const SizedBox(height: 20),
          const Text('C\'est à propos de…', style: AppText.fort),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.6,
            children: [
              for (final (cle, icone, libelle) in _sujets)
                _Sujet(
                  icone: icone,
                  libelle: libelle,
                  choisi: _sujet == cle,
                  onTap: () => setState(() => _sujet = cle),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const Text('Ton message', style: AppText.fort),
          const SizedBox(height: 10),
          TextField(
            controller: _message,
            minLines: 5,
            maxLines: 10,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: _indices[_sujet]),
            inputFormatters: [LengthLimitingTextInputFormatter(1000)],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          const Text('Tu aimes Asime ?', style: AppText.fort),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _note = _note == i ? null : i),
                  tooltip: '$i sur 5',
                  icon: Icon(
                    _note != null && i <= _note! ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 36,
                    color: AppColors.mangue,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Material(
            color: AppColors.blanc,
            borderRadius: BorderRadius.circular(16),
            child: CheckboxListTile(
              value: _recontacter,
              activeColor: AppColors.bissap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Tu peux me recontacter sur WhatsApp', style: AppText.fort),
              subtitle: const Text('Pour en savoir plus ou te dire quand c\'est corrigé.', style: AppText.petit),
              onChanged: (v) => setState(() => _recontacter = v ?? true),
            ),
          ),
          const SizedBox(height: 24),
          BoutonPrincipal(label: 'Envoyer', chargement: _occupe, onPressed: _pret ? _envoyer : null),
        ],
      ),
    );
  }
}

class _Sujet extends StatelessWidget {
  const _Sujet({required this.icone, required this.libelle, required this.choisi, required this.onTap});

  final IconData icone;
  final String libelle;
  final bool choisi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: choisi ? AppColors.bissap : AppColors.blanc,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icone, size: 22, color: choisi ? AppColors.blanc : AppColors.bissap),
              const SizedBox(width: 8),
              Expanded(
                child: Text(libelle,
                    style: AppText.bouton.copyWith(color: choisi ? AppColors.blanc : AppColors.encre),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
