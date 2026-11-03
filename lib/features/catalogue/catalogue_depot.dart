import 'package:drift/drift.dart';

import '../../data/base_locale.dart';
import '../../data/synchro.dart';
import '../connexion/connexion.dart';

/// Lecture et écriture des produits dans la base locale (cahier §7).
class CatalogueDepot {
  CatalogueDepot._();
  static final instance = CatalogueDepot._();

  BaseLocale get _base => BaseLocale.instance;
  String get _boutique => Connexion.instance.boutiqueId;

  /// Produits dans l'ordre du catalogue (même ordre que le menu public).
  Stream<List<Produit>> produits() => (_base.select(_base.produits)
        ..where((p) => p.boutiqueId.equals(_boutique) & p.supprime.not())
        ..orderBy([(p) => OrderingTerm(expression: p.position), (p) => OrderingTerm(expression: p.createdAt)]))
      .watch();

  Future<void> ajouter({
    required String nom,
    required int prix,
    String? description,
    String? categorie,
    String? photoPath,
    bool disponible = true,
  }) async {
    final max = _base.produits.position.max();
    final derniere = await (_base.selectOnly(_base.produits)
          ..addColumns([max])
          ..where(_base.produits.boutiqueId.equals(_boutique)))
        .map((r) => r.read(max))
        .getSingle();
    await _base.into(_base.produits).insert(ProduitsCompanion.insert(
          boutiqueId: _boutique,
          nom: nom,
          prix: prix,
          description: Value(description),
          categorie: Value(categorie),
          photoPath: Value(photoPath),
          disponible: Value(disponible),
          position: Value((derniere ?? -1) + 1),
        ));
    Synchro.instance.planifier();
  }

  Future<void> modifier(String id, ProduitsCompanion changements) async {
    await (_base.update(_base.produits)..where((p) => p.id.equals(id)))
        .write(changements.copyWith(updatedAt: Value(maintenant()), aEnvoyer: const Value(true)));
    Synchro.instance.planifier();
  }

  Future<void> changerDisponible(Produit produit, bool disponible) =>
      modifier(produit.id, ProduitsCompanion(disponible: Value(disponible)));

  /// Suppression douce : les anciennes commandes gardent le nom et le prix copiés.
  Future<void> supprimer(Produit produit) => modifier(produit.id, const ProduitsCompanion(supprime: Value(true)));

  Future<void> restaurer(Produit produit) => modifier(produit.id, const ProduitsCompanion(supprime: Value(false)));

  Future<void> reordonner(List<Produit> ordre) async {
    await _base.transaction(() async {
      for (var i = 0; i < ordre.length; i++) {
        if (ordre[i].position != i) {
          await (_base.update(_base.produits)..where((p) => p.id.equals(ordre[i].id))).write(ProduitsCompanion(
            position: Value(i),
            updatedAt: Value(maintenant()),
            aEnvoyer: const Value(true),
          ));
        }
      }
    });
    Synchro.instance.planifier();
  }
}
