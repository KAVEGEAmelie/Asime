import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/liens.dart';
import '../../app/theme.dart';
import '../../app/version.dart';
import '../../data/photos.dart';
import '../../shared/format.dart';
import '../../shared/widgets/elements.dart';
import '../catalogue/choisir_photo.dart';
import '../abonnement/passer_pro.dart';
import '../connexion/connexion.dart';
import '../notifications/notifications.dart';
import '../visite/visite_guidee.dart';
import 'avis_page.dart';
import 'changer_numero_page.dart';
import 'changer_pin_page.dart';
import 'export.dart';
import 'questions_page.dart';
import 'logo_boutique.dart';
import 'message_relance_page.dart';
import 'modifier_champ.dart';

Future<void> ouvrirProfil(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(builder: (_) => const ProfilPage()));

const _libellesOffre = {'essai': 'Essai gratuit', 'gratuit': 'Gratuit', 'pro': 'Pro'};

/// Écran 10 — profil, paramètres et abonnement.
class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  late var _abonnement = Connexion.instance.abonnement();
  late final _biometrieDisponible = Connexion.instance.biometrieDisponible();
  bool _logoEnCours = false;

  Connexion get _connexion => Connexion.instance;

  void _message(String texte) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texte)));

  /// Enregistre un champ de la boutique (null = vidé).
  Future<void> Function(String?) _champ(String colonne) =>
      (valeur) => _connexion.modifierBoutique({colonne: valeur});

  Future<void> _changerLogo() async {
    final choix = await choisirPhoto(context, retirable: _connexion.boutique?['logo_path'] != null);
    if (choix == null || !mounted) return;
    setState(() => _logoEnCours = true);
    try {
      switch (choix) {
        case PhotoChoisie(:final webp):
          final chemin = await Photos.instance.enregistrer(webp, boutiqueId: _connexion.boutiqueId);
          await _connexion.modifierBoutique({'logo_path': chemin});
          Photos.instance.envoyer();
        case PhotoRetiree():
          await _connexion.modifierBoutique({'logo_path': null});
      }
    } catch (e) {
      if (mounted) _message(messageErreur(e));
    } finally {
      if (mounted) setState(() => _logoEnCours = false);
    }
  }

  void _modifierLien(String actuel) => modifierChamp(
        context,
        titre: 'Lien du menu',
        valeur: actuel,
        prefixe: '${Liens.domaineMenu}/',
        max: 40,
        majuscules: TextCapitalization.none,
        filtres: [
          TextInputFormatter.withFunction((ancien, nouveau) => nouveau.copyWith(text: nouveau.text.toLowerCase())),
          FilteringTextInputFormatter.allow(RegExp('[a-z0-9-]')),
        ],
        avertissement: 'L\'ancien lien ne marchera plus. Pense à repartager le nouveau à tes clientes.',
        obligatoire: true,
        verifier: (v) => RegExp(r'^[a-z0-9-]{3,40}$').hasMatch(v)
            ? null
            : 'Entre 3 et 40 caractères : lettres sans accent, chiffres et tirets.',
        enregistrer: _champ('slug'),
      );

  Future<void> _exporter(String offre) async {
    if (offre == 'gratuit') {
      return _message('L\'export fait partie de l\'offre Pro.');
    }
    try {
      await exporterDonnees(nomBoutique: _connexion.boutique!['nom'] as String);
    } catch (e) {
      if (mounted) _message(messageErreur(e));
    }
  }

  /// Ferme le profil, revient à l'Accueil et relance la visite guidée.
  Future<void> _revoirGuide() async {
    final routeur = GoRouter.of(context);
    Navigator.pop(context);
    routeur.go('/accueil');
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final racine = routeur.routerDelegate.navigatorKey.currentContext;
    if (racine != null && racine.mounted) await lancerVisite(racine);
  }

  Future<void> _deconnecter() async {
    final ok = await confirmer(
      context,
      titre: 'Se déconnecter ?',
      texte: 'Tes données restent enregistrées sur le serveur. Tu pourras te reconnecter avec ton numéro.',
      action: 'Se déconnecter',
    );
    if (!ok || !mounted) return;
    try {
      await _connexion.deconnecter();
    } catch (e) {
      if (mounted) _message(messageErreur(e));
    }
  }

  Future<void> _supprimerCompte() async {
    final ok = await showDialog<bool>(context: context, builder: (_) => const _ConfirmationSuppression());
    if (ok != true || !mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: AppColors.blanc)),
    );
    try {
      await _connexion.supprimerCompte();
      // La déconnexion ramène à l'écran d'accueil : le profil se ferme avec elle.
      if (mounted) Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      _message(messageErreur(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _connexion,
      builder: (context, _) {
        final boutique = _connexion.boutique;
        if (boutique == null) return const Scaffold();
        String? texte(String colonne) {
          final v = boutique[colonne] as String?;
          return v == null || v.isEmpty ? null : v;
        }

        final slug = boutique['slug'] as String;
        final numeroConnexion = _connexion.numeroConnexion;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.creme,
            surfaceTintColor: Colors.transparent,
            title: const Text('Profil', style: AppText.section),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: [
              Center(
                child: GestureDetector(
                  onTap: _logoEnCours ? null : _changerLogo,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const LogoBoutique(taille: 96),
                      if (_logoEnCours)
                        const Positioned.fill(
                          child: Center(child: CircularProgressIndicator(color: AppColors.bissap)),
                        ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: AppColors.bissap,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.creme, width: 3),
                          ),
                          child: const Icon(Icons.photo_camera_rounded, size: 16, color: AppColors.blanc),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(boutique['nom'] as String, style: AppText.ecran.copyWith(fontSize: 24), textAlign: TextAlign.center),
              Text(Liens.menuAffiche(slug), style: AppText.petit, textAlign: TextAlign.center),
              const SizedBox(height: 22),

              // ---------- 10.1 Ma boutique ----------
              const _Titre('Ma boutique'),
              _Carte([
                _Ligne(
                  icone: Icons.storefront_outlined,
                  titre: 'Nom de la boutique',
                  valeur: boutique['nom'] as String,
                  onTap: () => modifierChamp(context,
                      titre: 'Nom de la boutique',
                      valeur: boutique['nom'] as String,
                      obligatoire: true,
                      verifier: (v) => v.length < 2 ? 'Au moins 2 caractères.' : null,
                      apercu: (v) {
                        final lien = lienDepuisNom(v);
                        if (lien.length < 3 || lien == slug) return null;
                        return 'Ton lien deviendra ${Liens.domaineMenu}/$lien (avec un chiffre s\'il est déjà pris). '
                            'L\'ancien lien ne marchera plus : pense à repartager le nouveau.';
                      },
                      enregistrer: (v) => _connexion.renommerBoutique(v!)),
                ),
                _Ligne(
                  icone: Icons.link_rounded,
                  titre: 'Lien du menu',
                  valeur: Liens.menuAffiche(slug),
                  onTap: () => _modifierLien(slug),
                ),
                _Ligne(
                  icone: Icons.chat_bubble_outline_rounded,
                  titre: 'WhatsApp des commandes',
                  valeur: telephone(boutique['whatsapp'] as String),
                  onTap: () => modifierChamp(context,
                      titre: 'WhatsApp des commandes',
                      valeur: boutique['whatsapp'] as String,
                      telephone: true,
                      obligatoire: true,
                      enregistrer: _champ('whatsapp')),
                ),
                _Ligne(
                  icone: Icons.location_city_rounded,
                  titre: 'Ville',
                  champ: true,
                  valeur: texte('ville'),
                  onTap: () => modifierChamp(context,
                      titre: 'Ville', valeur: texte('ville'), indice: 'Lomé', max: 40, enregistrer: _champ('ville')),
                ),
                _Ligne(
                  icone: Icons.place_outlined,
                  titre: 'Quartiers de livraison',
                  champ: true,
                  valeur: texte('zones'),
                  onTap: () => modifierChamp(context,
                      titre: 'Quartiers de livraison',
                      valeur: texte('zones'),
                      indice: 'Bè, Tokoin, Adidogomé',
                      max: 120,
                      enregistrer: _champ('zones')),
                ),
                _Ligne(
                  icone: Icons.schedule_rounded,
                  titre: 'Horaires',
                  champ: true,
                  valeur: texte('horaires'),
                  onTap: () => modifierChamp(context,
                      titre: 'Horaires',
                      valeur: texte('horaires'),
                      indice: 'Du lundi au samedi, 8h – 20h',
                      max: 80,
                      enregistrer: _champ('horaires')),
                ),
                _Ligne(
                  icone: Icons.notes_rounded,
                  titre: 'Description',
                  champ: true,
                  valeur: texte('description'),
                  onTap: () => modifierChamp(context,
                      titre: 'Description',
                      valeur: texte('description'),
                      indice: 'Crêpes et jus frais faits maison',
                      max: 140,
                      lignes: 3,
                      enregistrer: _champ('description')),
                ),
              ]),

              // ---------- Paiement et relances ----------
              const _Titre('Paiement et relances'),
              _Carte([
                _Ligne(
                  icone: Icons.phone_android_rounded,
                  titre: 'Numéro Mixx by Yas',
                  champ: true,
                  valeur: texte('numero_mixx') == null ? null : telephone(texte('numero_mixx')!),
                  onTap: () => modifierChamp(context,
                      titre: 'Numéro Mixx by Yas',
                      valeur: texte('numero_mixx'),
                      telephone: true,
                      enregistrer: _champ('numero_mixx')),
                ),
                _Ligne(
                  icone: Icons.phone_android_rounded,
                  titre: 'Numéro Moov Money',
                  champ: true,
                  valeur: texte('numero_moov') == null ? null : telephone(texte('numero_moov')!),
                  onTap: () => modifierChamp(context,
                      titre: 'Numéro Moov Money',
                      valeur: texte('numero_moov'),
                      telephone: true,
                      enregistrer: _champ('numero_moov')),
                ),
                _Ligne(
                  icone: Icons.campaign_outlined,
                  titre: 'Message de relance',
                  champ: true,
                  valeur: texte('message_relance') == null ? 'Message par défaut' : 'Message personnalisé',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessageRelancePage())),
                ),
              ]),

              // ---------- 10.2 Mon compte et sécurité ----------
              const _Titre('Mon compte et sécurité'),
              FutureBuilder(
                future: _abonnement,
                // L'offre connue s'affiche tout de suite ; internet la met à jour ensuite.
                initialData: Connexion.instance.abonnementConnu,
                builder: (context, abonnement) => _Carte([
                  _Ligne(
                    icone: Icons.person_outline_rounded,
                    titre: 'Prénom',
                    champ: true,
                    valeur: texte('prenom'),
                    onTap: () => modifierChamp(context,
                        titre: 'Ton prénom',
                        valeur: texte('prenom'),
                        indice: 'Afi',
                        max: 40,
                        majuscules: TextCapitalization.words,
                        enregistrer: _champ('prenom')),
                  ),
                  if (numeroConnexion != null)
                    _Ligne(
                      icone: Icons.sim_card_outlined,
                      titre: 'Numéro de connexion',
                      valeur: telephone(numeroConnexion),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangerNumeroPage())),
                    ),
                  _Ligne(
                    icone: Icons.pin_outlined,
                    titre: 'Changer mon code PIN',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangerPinPage())),
                  ),
                  FutureBuilder(
                    future: _biometrieDisponible,
                    builder: (context, dispo) => dispo.data != true
                        ? const SizedBox.shrink()
                        : SwitchListTile(
                            value: _connexion.biometrieActive,
                            activeTrackColor: AppColors.feuille,
                            secondary: const Icon(Icons.fingerprint_rounded, color: AppColors.gris),
                            title: const Text('Empreinte / Face ID', style: AppText.fort),
                            subtitle: const Text('Ouvrir Asime sans taper le code', style: AppText.petit),
                            onChanged: (v) async {
                              await _connexion.activerBiometrie(v);
                              setState(() {});
                            },
                          ),
                  ),
                  _Ligne(
                    icone: Icons.file_download_outlined,
                    titre: 'Exporter mes données',
                    valeur: 'Commandes, clientes et paiements (CSV)',
                    onTap: abonnement.data == null ? null : () => _exporter(abonnement.data!.offre),
                  ),
                ]),
              ),

              // ---------- 10.3 Notifications ----------
              const _Titre('Notifications'),
              _Carte([
                for (final (cle, titre, detail) in const [
                  (Notifications.cleCommandes, 'Commande reçue du menu', 'Quand une cliente envoie son panier'),
                  (Notifications.cleResume, 'Résumé du soir', 'À 20h : ta caisse et ce qu\'il reste à encaisser'),
                  (Notifications.cleDettes, 'Dettes anciennes', 'Le lundi : qui te doit depuis plus de 7 jours'),
                ])
                  SwitchListTile(
                    value: Notifications.instance.active(cle),
                    activeTrackColor: AppColors.feuille,
                    title: Text(titre, style: AppText.fort),
                    subtitle: Text(detail, style: AppText.petit),
                    onChanged: (v) async {
                      await Notifications.instance.changer(cle, v);
                      setState(() {});
                    },
                  ),
              ]),

              // ---------- 10.4 Abonnement ----------
              const _Titre('Abonnement'),
              FutureBuilder(
                future: _abonnement,
                // L'offre connue s'affiche tout de suite ; internet la met à jour ensuite.
                initialData: Connexion.instance.abonnementConnu,
                builder: (context, abonnement) {
                  final a = abonnement.data;
                  return _Carte([
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: a == null
                          ? const Center(child: CircularProgressIndicator(color: AppColors.bissap))
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Pastille(
                                      texte: _libellesOffre[a.offre] ?? a.offre,
                                      fond: a.offre == 'gratuit' ? AppColors.creme : AppColors.mangueDoux,
                                      couleur: a.offre == 'gratuit' ? AppColors.encre : AppColors.mangueTexte,
                                      point: false,
                                    ),
                                    const SizedBox(width: 10),
                                    if (a.fin != null)
                                      Expanded(child: Text('jusqu\'au ${dateCourte(a.fin!)}', style: AppText.corps)),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  a.offre == 'gratuit'
                                      ? '15 produits et 30 commandes par mois. Passe à Pro pour tout débloquer.'
                                      : a.offre == 'essai'
                                          ? 'Toutes les fonctions sont ouvertes pendant l\'essai.'
                                          : 'Produits et commandes illimités, image de statut et export.',
                                  style: AppText.petit,
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.mangue,
                                      foregroundColor: AppColors.encre,
                                    ),
                                    onPressed: () async {
                                      await ouvrirPasserPro(context);
                                      // Offre peut-être changée : on relit l'abonnement.
                                      if (mounted) setState(() => _abonnement = Connexion.instance.abonnement());
                                    },
                                    child: Text(a.offre == 'pro' ? 'Renouveler' : 'Passer à Pro'),
                                  ),
                                ),
                                Center(
                                  child: TextButton(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const HistoriquePaiementsPage()),
                                    ),
                                    child: Text('Historique des paiements',
                                        style: AppText.bouton.copyWith(color: AppColors.bissap)),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ]);
                },
              ),

              // ---------- 10.5 Aide ----------
              const _Titre('Aide'),
              _Carte([
                _Ligne(
                  icone: Icons.rate_review_outlined,
                  titre: 'Donner mon avis',
                  valeur: 'Une idée, un problème, ce que tu aimes',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AvisPage())),
                ),
                if (Liens.supportWhatsApp.isNotEmpty)
                  _Ligne(
                    icone: Icons.support_agent_rounded,
                    titre: 'Contacter le support',
                    onTap: () => launchUrl(
                      Liens.whatsapp('Bonjour ! J\'ai besoin d\'aide avec Asime.', numero: Liens.supportWhatsApp),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                _Ligne(
                  icone: Icons.help_outline_rounded,
                  titre: 'Questions fréquentes',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuestionsPage())),
                ),
                _Ligne(icone: Icons.explore_outlined, titre: 'Revoir le guide de l\'appli', onTap: _revoirGuide),
                _Ligne(
                  icone: Icons.description_outlined,
                  titre: 'Conditions et confidentialité',
                  onTap: () => launchUrl(Liens.conditions, mode: LaunchMode.externalApplication),
                ),
                const _Ligne(icone: Icons.info_outline_rounded, titre: 'Version', valeur: versionAppli),
              ]),
              const SizedBox(height: 8),
              _Carte([
                _Ligne(icone: Icons.logout_rounded, titre: 'Se déconnecter', couleur: AppColors.piment, onTap: _deconnecter),
              ]),
              Center(
                child: TextButton(
                  onPressed: _supprimerCompte,
                  child: Text('Supprimer mon compte', style: AppText.petit.copyWith(color: AppColors.piment)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Titre extends StatelessWidget {
  const _Titre(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8, top: 6),
        child: Text(texte, style: AppText.fort),
      );
}

class _Carte extends StatelessWidget {
  const _Carte(this.enfants);
  final List<Widget> enfants;

  @override
  // Material (et non Container) : l'effet du toucher des lignes reste visible.
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Material(
          color: AppColors.blanc,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: Column(children: enfants),
        ),
      );
}

class _Ligne extends StatelessWidget {
  const _Ligne({required this.icone, required this.titre, this.valeur, this.onTap, this.couleur, this.champ = false});

  final IconData icone;
  final String titre;
  final String? valeur;

  /// Information de la boutique : vide, elle affiche « Ajouter ».
  final bool champ;
  final VoidCallback? onTap;
  final Color? couleur;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icone, color: couleur ?? AppColors.gris),
        title: Text(titre, style: AppText.fort.copyWith(color: couleur)),
        subtitle: valeur == null && !champ
            ? null
            : Text(valeur ?? 'Ajouter',
                style: AppText.petit.copyWith(color: valeur == null ? AppColors.bissap : null),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
        trailing: onTap == null || couleur != null ? null : const Icon(Icons.chevron_right_rounded, color: AppColors.grisClair),
        onTap: onTap,
      );
}

/// Double confirmation : il faut taper « SUPPRIMER » (cahier §10.2).
class _ConfirmationSuppression extends StatefulWidget {
  const _ConfirmationSuppression();

  @override
  State<_ConfirmationSuppression> createState() => _ConfirmationSuppressionState();
}

class _ConfirmationSuppressionState extends State<_ConfirmationSuppression> {
  final _saisie = TextEditingController();

  @override
  void dispose() {
    _saisie.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ok = _saisie.text.trim() == 'SUPPRIMER';
    return AlertDialog(
      title: const Text('Supprimer ton compte ?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ta boutique, ton catalogue, tes clientes, tes commandes et tes paiements seront effacés '
            'définitivement. Ton menu ne marchera plus. Cette action ne peut pas être annulée.',
          ),
          const SizedBox(height: 16),
          const Text('Pour confirmer, tape SUPPRIMER :', style: AppText.fort),
          const SizedBox(height: 8),
          TextField(
            controller: _saisie,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'SUPPRIMER'),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Garder mon compte')),
        TextButton(
          onPressed: ok ? () => Navigator.pop(context, true) : null,
          child: Text('Supprimer', style: TextStyle(color: ok ? AppColors.piment : AppColors.grisClair)),
        ),
      ],
    );
  }
}
