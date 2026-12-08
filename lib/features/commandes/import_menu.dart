import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/theme.dart';
import '../../data/donnees.dart';
import '../../data/synchro.dart';
import '../../shared/format.dart';
import '../../shared/widgets/elements.dart';
import '../abonnement/limites.dart';
import '../clientes/clientes_depot.dart';
import '../connexion/connexion.dart';
import '../notifications/notifications.dart';
import 'commande_detail_page.dart';
import 'commandes_depot.dart';

/// Panier envoyé depuis le menu public (cahier §9.3).
class PanierMenu {
  PanierMenu.depuis(Map<String, dynamic> j)
      : id = j['id'] as String,
        numero = j['numero'] as String,
        prenom = j['prenom'] as String,
        remise = j['remise'] as String,
        adresse = j['adresse'] as String?,
        note = j['note'] as String?,
        total = j['total'] as int,
        importe = j['commande_id'] != null,
        envoyeLe = DateTime.parse(j['created_at'] as String),
        articles = [
          for (final a in j['articles'] as List)
            Article(
              produitId: a['produit_id'] as String?,
              nom: a['nom'] as String,
              prix: a['prix_unitaire'] as int,
              quantite: a['quantite'] as int,
            ),
        ];

  final String id, numero, prenom, remise;
  final String? adresse, note;
  final int total;
  final bool importe;
  final DateTime envoyeLe;
  final List<Article> articles;
}

/// Paniers de ces 7 derniers jours pas encore dans l'appli. Lève une erreur sans réseau.
Future<List<PanierMenu>> paniersAImporter() async {
  final depuis = DateTime.now().toUtc().subtract(const Duration(days: 7)).toIso8601String();
  final lignes = await Supabase.instance.client
      .from('paniers_menu')
      .select()
      .isFilter('commande_id', null)
      .gte('created_at', depuis)
      .order('created_at', ascending: false)
      .limit(50);
  // Un panier importé garde son numéro : il n'est plus proposé, même si le serveur ne le sait pas encore.
  final deja = {for (final c in Donnees.instance.actuel.commandes) if (c.numero != null) c.numero!};
  return [for (final l in lignes) PanierMenu.depuis(l)]..removeWhere((p) => deja.contains(p.numero));
}

/// « Importer une commande du menu » : retrouve les paniers envoyés et crée la commande en un toucher.
Future<void> ouvrirImportMenu(BuildContext context) => showModalBottomSheet(
      context: context,
      useRootNavigator: true, // au-dessus de la barre d'onglets
      isScrollControlled: true,
      backgroundColor: AppColors.creme,
      showDragHandle: true,
      builder: (_) => const FractionallySizedBox(heightFactor: 0.88, child: _ImportMenu()),
    );

class _ImportMenu extends StatefulWidget {
  const _ImportMenu();

  @override
  State<_ImportMenu> createState() => _ImportMenuState();
}

class _ImportMenuState extends State<_ImportMenu> {
  final _code = TextEditingController();
  List<PanierMenu>? _paniers;
  String? _erreur;
  String? _enCours;

  SupabaseClient get _supabase => Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// Numéros des commandes déjà dans l'appli : un panier importé n'est plus proposé.
  Set<String> get _dejaImportes =>
      {for (final c in Donnees.instance.actuel.commandes) if (c.numero != null) c.numero!};

  Future<void> _charger() async {
    setState(() => _erreur = null);
    try {
      final paniers = await paniersAImporter();
      if (mounted) setState(() => _paniers = paniers);
    } catch (e) {
      debugPrint('Paniers non chargés : $e');
      if (mounted) setState(() => _erreur = 'Il faut internet pour retrouver les paniers du menu.');
    }
  }

  /// Recherche par code, y compris un panier plus ancien que 7 jours.
  Future<void> _chercher(String code) async {
    if (code.length != 4) return setState(() {});
    if (_paniers?.any((p) => p.numero == code) ?? false) return setState(() {});
    try {
      final ligne = await _supabase.from('paniers_menu').select().eq('numero', code).maybeSingle();
      if (!mounted) return;
      if (ligne == null) return setState(() => _erreur = 'Aucun panier avec le code $code.');
      final panier = PanierMenu.depuis(ligne);
      if (panier.importe || _dejaImportes.contains(code)) {
        return setState(() => _erreur = 'La commande $code est déjà dans l\'appli.');
      }
      setState(() {
        _erreur = null;
        _paniers = [panier, ...?_paniers];
      });
    } catch (e) {
      if (mounted) setState(() => _erreur = messageErreur(e));
    }
  }

  Future<void> _importer(PanierMenu panier) async {
    if (!await Limites.commandePossible(context) || !mounted) return;
    setState(() => _enCours = panier.id);
    try {
      final clienteId = await _cliente(panier.prenom);
      final produits = {for (final p in Donnees.instance.actuel.produits) p.id};
      final id = await CommandesDepot.instance.creer(
        clienteId: clienteId,
        // Un produit supprimé depuis devient un article libre, au prix du panier.
        articles: [
          for (final a in panier.articles)
            Article(
              produitId: produits.contains(a.produitId) ? a.produitId : null,
              nom: a.nom,
              prix: a.prix,
              quantite: a.quantite,
            ),
        ],
        remise: panier.remise,
        adresse: panier.adresse,
        note: panier.note,
        paiementPrevu: 'plus_tard',
        numero: panier.numero,
      );
      _marquerImporte(panier, id);
      if (!mounted) return;
      final messager = ScaffoldMessenger.of(context);
      final navigateur = Navigator.of(context);
      navigateur.pop();
      ouvrirCommande(navigateur.context, id);
      messager.showSnackBar(SnackBar(content: Text('Commande ${panier.numero} importée')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _enCours = null);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreur(e))));
    }
  }

  /// La cliente du même prénom si elle est la seule, sinon une nouvelle fiche.
  Future<String> _cliente(String prenom) async {
    final cle = prenom.trim().toLowerCase();
    final memes = Donnees.instance.actuel.clientes.where((c) => c.nom.trim().toLowerCase() == cle).toList();
    if (memes.length == 1) return memes.single.id;
    return ClientesDepot.instance.ajouterCliente(nom: prenom.trim());
  }

  /// Côté serveur, le panier pointe vers la commande une fois celle-ci envoyée.
  Future<void> _marquerImporte(PanierMenu panier, String commandeId) async {
    try {
      await Synchro.instance.synchroniser();
      await _supabase.from('paniers_menu').update({'commande_id': commandeId}).eq('id', panier.id);
    } catch (e) {
      // Sans réseau : le panier reste masqué grâce au numéro de la commande.
      debugPrint('Panier non marqué : $e');
    }
    await Notifications.instance.verifierPaniers();
  }

  @override
  Widget build(BuildContext context) {
    final code = _code.text;
    final paniers = _paniers?.where((p) => code.length != 4 || p.numero == code).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Importer une commande du menu', style: AppText.section),
          const SizedBox(height: 4),
          Text('Les paniers envoyés par tes clientes ces 7 derniers jours.',
              style: AppText.petit.copyWith(color: AppColors.gris)),
          const SizedBox(height: 14),
          TextField(
            controller: _code,
            textCapitalization: TextCapitalization.characters,
            style: AppText.fort.copyWith(letterSpacing: 4),
            inputFormatters: [
              TextInputFormatter.withFunction((_, nouveau) => nouveau.copyWith(text: nouveau.text.toUpperCase())),
              FilteringTextInputFormatter.allow(RegExp('[A-HJ-NP-Z2-9]')),
              LengthLimitingTextInputFormatter(4),
            ],
            decoration: InputDecoration(
              hintText: 'Code de la commande (ex. A7K2)',
              hintStyle: AppText.corps.copyWith(color: AppColors.gris, letterSpacing: 0),
              prefixIcon: const Icon(Icons.tag_rounded, color: AppColors.gris),
            ),
            onChanged: (v) {
              setState(() => _erreur = null);
              _chercher(v);
            },
          ),
          if (_erreur != null) ...[
            const SizedBox(height: 10),
            Text(_erreur!, style: AppText.fort.copyWith(color: AppColors.piment, fontSize: 14)),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: paniers == null
                ? Center(
                    child: _erreur == null
                        ? const CircularProgressIndicator(color: AppColors.bissap)
                        : TextButton(onPressed: _charger, child: const Text('Réessayer')),
                  )
                : paniers.isEmpty
                    ? const EtatVide(icone: Icons.shopping_basket_outlined, texte: 'Aucun panier à importer')
                    : RefreshIndicator(
                        color: AppColors.bissap,
                        onRefresh: _charger,
                        child: ListView.separated(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: paniers.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) => _CartePanier(
                            panier: paniers[i],
                            enCours: _enCours == paniers[i].id,
                            onImporter: _enCours == null ? () => _importer(paniers[i]) : null,
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _CartePanier extends StatelessWidget {
  const _CartePanier({required this.panier, required this.enCours, required this.onImporter});

  final PanierMenu panier;
  final bool enCours;
  final VoidCallback? onImporter;

  @override
  Widget build(BuildContext context) {
    final remise = panier.remise == 'livraison'
        ? 'Livraison${panier.adresse == null ? '' : ' à ${adresseLisible(panier.adresse!)}'}'
        : 'Retrait';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.blanc, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Avatar(nom: panier.prenom),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(panier.prenom, style: AppText.fort, overflow: TextOverflow.ellipsis),
                    Text('${ilYa(panier.envoyeLe)} · $remise', style: AppText.petit, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Pastille(texte: panier.numero, fond: AppColors.bissapDoux, couleur: AppColors.bissapFonce, point: false),
            ],
          ),
          const SizedBox(height: 12),
          for (final a in panier.articles)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Text('${a.quantite}×', style: AppText.fort.copyWith(color: AppColors.bissap, fontSize: 14)),
                  ),
                  Expanded(child: Text(a.nom, style: AppText.corps, overflow: TextOverflow.ellipsis)),
                  Text(milliers(a.quantite * a.prix), style: AppText.corps.copyWith(color: AppColors.gris)),
                ],
              ),
            ),
          if (panier.note != null) ...[
            const SizedBox(height: 6),
            Text('« ${panier.note} »', style: AppText.petit.copyWith(fontStyle: FontStyle.italic)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(fcfa(panier.total), style: AppText.montantM)),
              FilledButton(
                onPressed: enCours ? null : onImporter,
                child: enCours
                    ? const SizedBox.square(
                        dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.blanc))
                    : const Text('Importer'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
