import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../shared/format.dart';
import '../../shared/widgets/bouton_principal.dart';
import '../connexion/connexion.dart';

// ---------- Échanges avec le serveur (supabase/functions/abonnement-pro) ----------

typedef Tarif = ({int dureeMois, int montant});

/// Tarifs de Pro, lus dans Supabase (table tarifs_pro, modifiable sans mettre à jour l'appli).
Future<List<Tarif>> lireTarifsPro() async {
  final lignes = await Supabase.instance.client.from('tarifs_pro').select('duree_mois, montant').order('duree_mois');
  return [for (final l in lignes) (dureeMois: l['duree_mois'] as int, montant: l['montant'] as int)];
}

/// Économie par rapport au prix d'un mois multiplié par la durée.
int economie(Tarif tarif, List<Tarif> tous) {
  final mensuel = tous.where((t) => t.dureeMois == 1).firstOrNull?.montant;
  if (mensuel == null || tarif.dureeMois == 1) return 0;
  return (mensuel * tarif.dureeMois - tarif.montant).clamp(0, 1 << 31);
}

const _clePaiement = 'paiement_pro_en_cours';

Future<Map<String, dynamic>> _appeler(Map<String, dynamic> corps) async {
  try {
    final reponse = await Supabase.instance.client.functions.invoke('abonnement-pro', body: corps);
    return Map<String, dynamic>.from(reponse.data as Map);
  } on FunctionException catch (e) {
    final code = (e.details is Map ? (e.details as Map)['erreur'] : null)?.toString();
    throw ErreurConnexion(switch (code) {
      'trop_de_paiements' => 'Trop de tentatives de paiement. Réessaie dans une heure.',
      'fedapay_indisponible' => 'Le service de paiement ne répond pas. Réessaie dans quelques minutes.',
      'duree_invalide' => 'Cette durée n\'est plus proposée.',
      _ => 'Le paiement n\'a pas pu démarrer. Réessaie.',
    });
  }
}

/// Crée le paiement chez FedaPay (par le serveur) et ouvre la page de paiement.
Future<void> payerPro(int dureeMois) async {
  final resultat = await _appeler({'action': 'payer', 'duree_mois': dureeMois});
  await (await SharedPreferences.getInstance()).setString(_clePaiement, resultat['paiement_id'] as String);
  await launchUrl(Uri.parse(resultat['url'] as String), mode: LaunchMode.externalApplication);
}

/// Demande au serveur où en est le dernier paiement. Null s'il n'y en a pas.
Future<({String statut, DateTime? fin})?> verifierPaiementPro() async {
  final prefs = await SharedPreferences.getInstance();
  final id = prefs.getString(_clePaiement);
  if (id == null) return null;
  final r = await _appeler({'action': 'verifier', 'paiement_id': id});
  final statut = r['statut'] as String;
  if (statut != 'en_attente') await prefs.remove(_clePaiement);
  if (statut == 'approuve') await Connexion.instance.abonnement();
  final fin = r['fin'] as String?;
  return (statut: statut, fin: fin == null ? null : DateTime.parse(fin));
}

// ---------- Fenêtre « Passer à Pro » ----------

Future<void> ouvrirPasserPro(BuildContext context) => showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.creme,
      showDragHandle: true,
      builder: (_) => const _PasserPro(),
    );

class _PasserPro extends StatefulWidget {
  const _PasserPro();

  @override
  State<_PasserPro> createState() => _PasserProState();
}

class _PasserProState extends State<_PasserPro> with WidgetsBindingObserver {
  late final _tarifs = lireTarifsPro();
  int _duree = 1;
  bool _occupe = false;
  bool _enAttente = false; // page de paiement ouverte
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Retour dans l'appli après la page de paiement : on vérifie tout de suite.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _enAttente && !_occupe) _verifier();
  }

  Future<void> _payer() async {
    setState(() {
      _occupe = true;
      _message = null;
    });
    try {
      await payerPro(_duree);
      if (mounted) setState(() => _enAttente = true);
    } catch (e) {
      if (mounted) setState(() => _message = messageErreur(e));
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _verifier() async {
    setState(() {
      _occupe = true;
      _message = null;
    });
    try {
      final r = await verifierPaiementPro();
      if (!mounted) return;
      switch (r?.statut) {
        case 'approuve':
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                r!.fin == null ? 'Pro est activé, merci !' : 'Pro est activé jusqu\'au ${dateCourte(r.fin!)}. Merci !'),
          ));
          return;
        case 'refuse' || 'annule':
          setState(() {
            _enAttente = false;
            _message = 'Le paiement n\'a pas abouti. Tu peux réessayer.';
          });
        default:
          setState(() => _message =
              'Paiement pas encore confirmé. Si tu as validé sur ton téléphone, attends un peu puis vérifie.');
      }
    } catch (e) {
      if (mounted) setState(() => _message = messageErreur(e));
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Passer à Pro', style: AppText.section),
            const SizedBox(height: 4),
            Text('Produits et commandes illimités, image de statut, export, menu sans mention Asime.',
                style: AppText.corps.copyWith(color: AppColors.gris)),
            const SizedBox(height: 16),
            FutureBuilder(
              future: _tarifs,
              builder: (context, instantane) {
                if (instantane.hasError) {
                  return Text('Il faut internet pour voir les prix.',
                      style: AppText.fort.copyWith(color: AppColors.piment));
                }
                final tarifs = instantane.data;
                if (tarifs == null) {
                  return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
                }
                return RadioGroup<int>(
                  groupValue: _duree,
                  onChanged: (v) => setState(() => _duree = v!),
                  child: Column(
                    children: [
                      for (final t in tarifs)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: _duree == t.dureeMois ? AppColors.bissapDoux : AppColors.blanc,
                            borderRadius: BorderRadius.circular(18),
                            child: RadioListTile<int>(
                              value: t.dureeMois,
                              enabled: !_enAttente,
                              activeColor: AppColors.bissap,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              title: Text(t.dureeMois == 1 ? '1 mois' : '${t.dureeMois} mois', style: AppText.fort),
                              subtitle: economie(t, tarifs) > 0
                                  ? Text('Tu économises ${fcfa(economie(t, tarifs))}',
                                      style: AppText.petit.copyWith(color: AppColors.feuille))
                                  : null,
                              secondary: Text(fcfa(t.montant), style: AppText.montantS),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            if (_message != null) ...[
              const SizedBox(height: 6),
              Text(_message!, style: AppText.fort.copyWith(color: AppColors.pimentTexte, fontSize: 14)),
            ],
            const SizedBox(height: 14),
            if (!_enAttente)
              BoutonPrincipal(label: 'Payer avec Mixx ou Moov', chargement: _occupe, onPressed: _payer)
            else ...[
              Text('Valide le paiement sur la page FedaPay, puis reviens ici.',
                  style: AppText.corps.copyWith(color: AppColors.gris), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              BoutonPrincipal(label: 'J\'ai payé : vérifier', chargement: _occupe, onPressed: _verifier),
              TextButton(
                onPressed: _occupe ? null : () => setState(() => _enAttente = false),
                child: Text('Changer de durée', style: AppText.bouton.copyWith(color: AppColors.gris)),
              ),
            ],
            const SizedBox(height: 6),
            Text('Paiement sécurisé par FedaPay. Pro s\'active dès que le paiement est confirmé.',
                style: AppText.petit, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ---------- Historique (cahier §10.4) ----------

class HistoriquePaiementsPage extends StatelessWidget {
  const HistoriquePaiementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final paiements = Supabase.instance.client
        .from('paiements_abonnement')
        .select('duree_mois, montant, statut, created_at')
        .neq('statut', 'en_attente')
        .order('created_at', ascending: false);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.creme,
        surfaceTintColor: Colors.transparent,
        title: const Text('Paiements de l\'abonnement', style: AppText.section),
      ),
      body: FutureBuilder(
        future: paiements,
        builder: (context, instantane) {
          if (instantane.hasError) return const Center(child: Text('Il faut internet pour voir tes paiements.'));
          final lignes = instantane.data;
          if (lignes == null) return const Center(child: CircularProgressIndicator());
          if (lignes.isEmpty) return const Center(child: Text('Aucun paiement pour l\'instant.'));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              for (final l in lignes)
                Card(
                  child: ListTile(
                    title: Text('Pro · ${l['duree_mois']} mois', style: AppText.fort),
                    subtitle: Text(dateLongue(DateTime.parse(l['created_at'] as String)), style: AppText.petit),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(fcfa(l['montant'] as int), style: AppText.fort),
                        Text(
                          switch (l['statut']) { 'approuve' => 'Payé', 'refuse' => 'Refusé', _ => 'Annulé' },
                          style: AppText.petit.copyWith(
                            color: l['statut'] == 'approuve' ? AppColors.feuille : AppColors.piment,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
