import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/base_locale.dart';
import '../../data/donnees.dart';
import '../../shared/format.dart';
import '../../shared/widgets/elements.dart';
import 'cliente_page.dart';

/// Résultat du choix : une cliente, ou « Sans nom » (vente rapide au stand).
class ChoixCliente {
  const ChoixCliente(this.cliente);
  final Cliente? cliente;
}

/// Recherche par nom ou numéro, clientes récentes en premier (cahier §6.3).
Future<ChoixCliente?> choisirCliente(BuildContext context, {bool sansNomPossible = false}) {
  return showModalBottomSheet<ChoixCliente>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: AppColors.creme,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.9,
      child: _ChoixCliente(sansNomPossible: sansNomPossible),
    ),
  );
}

class _ChoixCliente extends StatefulWidget {
  const _ChoixCliente({required this.sansNomPossible});
  final bool sansNomPossible;

  @override
  State<_ChoixCliente> createState() => _ChoixClienteState();
}

class _ChoixClienteState extends State<_ChoixCliente> {
  final _recherche = TextEditingController();

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  Future<void> _nouvelle() async {
    final saisi = _recherche.text.trim();
    final id = await Navigator.of(context).push<String>(MaterialPageRoute(
      builder: (_) => ClientePage(nomPropose: saisi.isEmpty || RegExp(r'^\d').hasMatch(saisi) ? null : saisi),
    ));
    if (id == null) return;
    final base = BaseLocale.instance;
    final cliente = await (base.select(base.clientes)..where((c) => c.id.equals(id))).getSingle();
    if (mounted) Navigator.pop(context, ChoixCliente(cliente));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Donnees.instance,
      builder: (context, _) {
        final donnees = Donnees.instance.actuel;
        final texte = _recherche.text.trim().toLowerCase();
        final chiffres = texte.replaceAll(RegExp(r'\D'), '');

        // Récentes d'abord : date de la dernière commande.
        final derniere = <String, DateTime>{};
        for (final c in donnees.commandes) {
          if (c.clienteId != null && (derniere[c.clienteId!]?.isBefore(c.createdAt) ?? true)) {
            derniere[c.clienteId!] = c.createdAt;
          }
        }
        final clientes = donnees.clientes.where((c) {
          if (texte.isEmpty) return true;
          return c.nom.toLowerCase().contains(texte) ||
              (chiffres.isNotEmpty && (c.telephone ?? '').contains(chiffres));
        }).toList()
          ..sort((a, b) => (derniere[b.id] ?? b.createdAt).compareTo(derniere[a.id] ?? a.createdAt));

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _recherche,
                autofocus: true,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Nom ou numéro'),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  _Ligne(
                    icone: Icons.person_add_alt_1_rounded,
                    titre: '+ Nouvelle cliente',
                    couleur: AppColors.bissap,
                    onTap: _nouvelle,
                  ),
                  if (widget.sansNomPossible)
                    _Ligne(
                      icone: Icons.storefront_rounded,
                      titre: 'Sans nom (vente rapide)',
                      couleur: AppColors.gris,
                      onTap: () => Navigator.pop(context, const ChoixCliente(null)),
                    ),
                  const SizedBox(height: 8),
                  for (final c in clientes)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: Avatar(nom: c.nom, taille: 40),
                      title: Text(c.nom, style: AppText.fort),
                      subtitle: c.telephone == null ? null : Text(telephone(c.telephone!), style: AppText.petit),
                      onTap: () => Navigator.pop(context, ChoixCliente(c)),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne({required this.icone, required this.titre, required this.couleur, required this.onTap});

  final IconData icone;
  final String titre;
  final Color couleur;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        leading: CircleAvatar(backgroundColor: couleur.withValues(alpha: 0.12), child: Icon(icone, color: couleur)),
        title: Text(titre, style: AppText.fort.copyWith(color: couleur)),
        onTap: onTap,
      );
}
