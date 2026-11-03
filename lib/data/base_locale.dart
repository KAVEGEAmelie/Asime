import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';

part 'base_locale.g.dart';

/// Base SQLite du téléphone (cahier §12.2) : tout est écrit ici d'abord,
/// puis envoyé à Supabase par la synchronisation.
/// Les tables reprennent les colonnes de supabase/schema.sql.

/// Heure actuelle en UTC : toutes les dates sont rangées au même format que Supabase
/// (à Lomé, l'heure locale est aussi UTC+0).
DateTime maintenant() => DateTime.now().toUtc();

/// Colonnes communes à toutes les tables synchronisées.
mixin ColonnesSynchro on Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get boutiqueId => text()();
  BoolColumn get supprime => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().clientDefault(maintenant)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(maintenant)();

  /// Modifié sur le téléphone et pas encore envoyé (colonne locale uniquement).
  BoolColumn get aEnvoyer => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

class Produits extends Table with ColonnesSynchro {
  TextColumn get nom => text()();
  TextColumn get description => text().nullable()();
  IntColumn get prix => integer()();
  TextColumn get categorie => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  BoolColumn get disponible => boolean().withDefault(const Constant(true))();
  IntColumn get position => integer().withDefault(const Constant(0))();
}

class Clientes extends Table with ColonnesSynchro {
  TextColumn get nom => text()();
  TextColumn get telephone => text().nullable()();
  TextColumn get note => text().nullable()();
}

class Commandes extends Table with ColonnesSynchro {
  TextColumn get clienteId => text().nullable()();
  TextColumn get statut => text().withDefault(const Constant('en_attente'))(); // en_attente, prete, livree, annulee
  TextColumn get remise => text().withDefault(const Constant('retrait'))(); // retrait, livraison, sur_place
  TextColumn get adresse => text().nullable()();
  IntColumn get total => integer().withDefault(const Constant(0))();
  TextColumn get numero => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get fraisLivraison => integer().withDefault(const Constant(0))();
  TextColumn get paiementPrevu => text().withDefault(const Constant('plus_tard'))(); // deja_paye, plus_tard, cash_livraison
}

class LignesCommande extends Table with ColonnesSynchro {
  TextColumn get commandeId => text()();
  TextColumn get produitId => text().nullable()();
  TextColumn get nomProduit => text()();
  IntColumn get quantite => integer()();
  IntColumn get prixUnitaire => integer()();
}

class Paiements extends Table with ColonnesSynchro {
  TextColumn get commandeId => text().nullable()();
  TextColumn get clienteId => text().nullable()();
  IntColumn get montant => integer()();
  TextColumn get moyen => text()(); // cash, mixx, moov, virement
  DateTimeColumn get payeLe => dateTime().clientDefault(maintenant)();
}

class Relances extends Table with ColonnesSynchro {
  TextColumn get clienteId => text()();
  DateTimeColumn get envoyeeLe => dateTime().clientDefault(maintenant)();
}

/// Date du dernier changement reçu du serveur, par table.
class EtatsSynchro extends Table {
  TextColumn get nomTable => text()();
  DateTimeColumn get dernierRecu => dateTime()();

  @override
  Set<Column> get primaryKey => {nomTable};
}

@DriftDatabase(tables: [Produits, Clientes, Commandes, LignesCommande, Paiements, Relances, EtatsSynchro])
class BaseLocale extends _$BaseLocale {
  BaseLocale([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'asime'));

  /// Remplaçable par une base en mémoire dans les tests d'écran.
  static BaseLocale instance = BaseLocale();

  @override
  int get schemaVersion => 1;

  /// Efface tout (déconnexion).
  Future<void> toutEffacer() => transaction(() async {
        for (final table in allTables) {
          await delete(table).go();
        }
      });
}
