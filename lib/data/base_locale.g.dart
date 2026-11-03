// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_locale.dart';

// ignore_for_file: type=lint
class $ProduitsTable extends Produits with TableInfo<$ProduitsTable, Produit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProduitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _boutiqueIdMeta =
      const VerificationMeta('boutiqueId');
  @override
  late final GeneratedColumn<String> boutiqueId = GeneratedColumn<String>(
      'boutique_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supprimeMeta =
      const VerificationMeta('supprime');
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
      'supprime', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("supprime" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _aEnvoyerMeta =
      const VerificationMeta('aEnvoyer');
  @override
  late final GeneratedColumn<bool> aEnvoyer = GeneratedColumn<bool>(
      'a_envoyer', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("a_envoyer" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _prixMeta = const VerificationMeta('prix');
  @override
  late final GeneratedColumn<int> prix = GeneratedColumn<int>(
      'prix', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _categorieMeta =
      const VerificationMeta('categorie');
  @override
  late final GeneratedColumn<String> categorie = GeneratedColumn<String>(
      'categorie', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _photoPathMeta =
      const VerificationMeta('photoPath');
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
      'photo_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _disponibleMeta =
      const VerificationMeta('disponible');
  @override
  late final GeneratedColumn<bool> disponible = GeneratedColumn<bool>(
      'disponible', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("disponible" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        boutiqueId,
        supprime,
        createdAt,
        updatedAt,
        aEnvoyer,
        nom,
        description,
        prix,
        categorie,
        photoPath,
        disponible,
        position
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'produits';
  @override
  VerificationContext validateIntegrity(Insertable<Produit> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('boutique_id')) {
      context.handle(
          _boutiqueIdMeta,
          boutiqueId.isAcceptableOrUnknown(
              data['boutique_id']!, _boutiqueIdMeta));
    } else if (isInserting) {
      context.missing(_boutiqueIdMeta);
    }
    if (data.containsKey('supprime')) {
      context.handle(_supprimeMeta,
          supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('a_envoyer')) {
      context.handle(_aEnvoyerMeta,
          aEnvoyer.isAcceptableOrUnknown(data['a_envoyer']!, _aEnvoyerMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('prix')) {
      context.handle(
          _prixMeta, prix.isAcceptableOrUnknown(data['prix']!, _prixMeta));
    } else if (isInserting) {
      context.missing(_prixMeta);
    }
    if (data.containsKey('categorie')) {
      context.handle(_categorieMeta,
          categorie.isAcceptableOrUnknown(data['categorie']!, _categorieMeta));
    }
    if (data.containsKey('photo_path')) {
      context.handle(_photoPathMeta,
          photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta));
    }
    if (data.containsKey('disponible')) {
      context.handle(
          _disponibleMeta,
          disponible.isAcceptableOrUnknown(
              data['disponible']!, _disponibleMeta));
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Produit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Produit(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      boutiqueId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}boutique_id'])!,
      supprime: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}supprime'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      aEnvoyer: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}a_envoyer'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      prix: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}prix'])!,
      categorie: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}categorie']),
      photoPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}photo_path']),
      disponible: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}disponible'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
    );
  }

  @override
  $ProduitsTable createAlias(String alias) {
    return $ProduitsTable(attachedDatabase, alias);
  }
}

class Produit extends DataClass implements Insertable<Produit> {
  final String id;
  final String boutiqueId;
  final bool supprime;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Modifié sur le téléphone et pas encore envoyé (colonne locale uniquement).
  final bool aEnvoyer;
  final String nom;
  final String? description;
  final int prix;
  final String? categorie;
  final String? photoPath;
  final bool disponible;
  final int position;
  const Produit(
      {required this.id,
      required this.boutiqueId,
      required this.supprime,
      required this.createdAt,
      required this.updatedAt,
      required this.aEnvoyer,
      required this.nom,
      this.description,
      required this.prix,
      this.categorie,
      this.photoPath,
      required this.disponible,
      required this.position});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['boutique_id'] = Variable<String>(boutiqueId);
    map['supprime'] = Variable<bool>(supprime);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['a_envoyer'] = Variable<bool>(aEnvoyer);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['prix'] = Variable<int>(prix);
    if (!nullToAbsent || categorie != null) {
      map['categorie'] = Variable<String>(categorie);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['disponible'] = Variable<bool>(disponible);
    map['position'] = Variable<int>(position);
    return map;
  }

  ProduitsCompanion toCompanion(bool nullToAbsent) {
    return ProduitsCompanion(
      id: Value(id),
      boutiqueId: Value(boutiqueId),
      supprime: Value(supprime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      aEnvoyer: Value(aEnvoyer),
      nom: Value(nom),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      prix: Value(prix),
      categorie: categorie == null && nullToAbsent
          ? const Value.absent()
          : Value(categorie),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      disponible: Value(disponible),
      position: Value(position),
    );
  }

  factory Produit.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Produit(
      id: serializer.fromJson<String>(json['id']),
      boutiqueId: serializer.fromJson<String>(json['boutique_id']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
      aEnvoyer: serializer.fromJson<bool>(json['a_envoyer']),
      nom: serializer.fromJson<String>(json['nom']),
      description: serializer.fromJson<String?>(json['description']),
      prix: serializer.fromJson<int>(json['prix']),
      categorie: serializer.fromJson<String?>(json['categorie']),
      photoPath: serializer.fromJson<String?>(json['photo_path']),
      disponible: serializer.fromJson<bool>(json['disponible']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'boutique_id': serializer.toJson<String>(boutiqueId),
      'supprime': serializer.toJson<bool>(supprime),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
      'a_envoyer': serializer.toJson<bool>(aEnvoyer),
      'nom': serializer.toJson<String>(nom),
      'description': serializer.toJson<String?>(description),
      'prix': serializer.toJson<int>(prix),
      'categorie': serializer.toJson<String?>(categorie),
      'photo_path': serializer.toJson<String?>(photoPath),
      'disponible': serializer.toJson<bool>(disponible),
      'position': serializer.toJson<int>(position),
    };
  }

  Produit copyWith(
          {String? id,
          String? boutiqueId,
          bool? supprime,
          DateTime? createdAt,
          DateTime? updatedAt,
          bool? aEnvoyer,
          String? nom,
          Value<String?> description = const Value.absent(),
          int? prix,
          Value<String?> categorie = const Value.absent(),
          Value<String?> photoPath = const Value.absent(),
          bool? disponible,
          int? position}) =>
      Produit(
        id: id ?? this.id,
        boutiqueId: boutiqueId ?? this.boutiqueId,
        supprime: supprime ?? this.supprime,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        aEnvoyer: aEnvoyer ?? this.aEnvoyer,
        nom: nom ?? this.nom,
        description: description.present ? description.value : this.description,
        prix: prix ?? this.prix,
        categorie: categorie.present ? categorie.value : this.categorie,
        photoPath: photoPath.present ? photoPath.value : this.photoPath,
        disponible: disponible ?? this.disponible,
        position: position ?? this.position,
      );
  Produit copyWithCompanion(ProduitsCompanion data) {
    return Produit(
      id: data.id.present ? data.id.value : this.id,
      boutiqueId:
          data.boutiqueId.present ? data.boutiqueId.value : this.boutiqueId,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      aEnvoyer: data.aEnvoyer.present ? data.aEnvoyer.value : this.aEnvoyer,
      nom: data.nom.present ? data.nom.value : this.nom,
      description:
          data.description.present ? data.description.value : this.description,
      prix: data.prix.present ? data.prix.value : this.prix,
      categorie: data.categorie.present ? data.categorie.value : this.categorie,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      disponible:
          data.disponible.present ? data.disponible.value : this.disponible,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Produit(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('nom: $nom, ')
          ..write('description: $description, ')
          ..write('prix: $prix, ')
          ..write('categorie: $categorie, ')
          ..write('photoPath: $photoPath, ')
          ..write('disponible: $disponible, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      boutiqueId,
      supprime,
      createdAt,
      updatedAt,
      aEnvoyer,
      nom,
      description,
      prix,
      categorie,
      photoPath,
      disponible,
      position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Produit &&
          other.id == this.id &&
          other.boutiqueId == this.boutiqueId &&
          other.supprime == this.supprime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.aEnvoyer == this.aEnvoyer &&
          other.nom == this.nom &&
          other.description == this.description &&
          other.prix == this.prix &&
          other.categorie == this.categorie &&
          other.photoPath == this.photoPath &&
          other.disponible == this.disponible &&
          other.position == this.position);
}

class ProduitsCompanion extends UpdateCompanion<Produit> {
  final Value<String> id;
  final Value<String> boutiqueId;
  final Value<bool> supprime;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> aEnvoyer;
  final Value<String> nom;
  final Value<String?> description;
  final Value<int> prix;
  final Value<String?> categorie;
  final Value<String?> photoPath;
  final Value<bool> disponible;
  final Value<int> position;
  final Value<int> rowid;
  const ProduitsCompanion({
    this.id = const Value.absent(),
    this.boutiqueId = const Value.absent(),
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    this.nom = const Value.absent(),
    this.description = const Value.absent(),
    this.prix = const Value.absent(),
    this.categorie = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.disponible = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProduitsCompanion.insert({
    this.id = const Value.absent(),
    required String boutiqueId,
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    required String nom,
    this.description = const Value.absent(),
    required int prix,
    this.categorie = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.disponible = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : boutiqueId = Value(boutiqueId),
        nom = Value(nom),
        prix = Value(prix);
  static Insertable<Produit> custom({
    Expression<String>? id,
    Expression<String>? boutiqueId,
    Expression<bool>? supprime,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? aEnvoyer,
    Expression<String>? nom,
    Expression<String>? description,
    Expression<int>? prix,
    Expression<String>? categorie,
    Expression<String>? photoPath,
    Expression<bool>? disponible,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boutiqueId != null) 'boutique_id': boutiqueId,
      if (supprime != null) 'supprime': supprime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (aEnvoyer != null) 'a_envoyer': aEnvoyer,
      if (nom != null) 'nom': nom,
      if (description != null) 'description': description,
      if (prix != null) 'prix': prix,
      if (categorie != null) 'categorie': categorie,
      if (photoPath != null) 'photo_path': photoPath,
      if (disponible != null) 'disponible': disponible,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProduitsCompanion copyWith(
      {Value<String>? id,
      Value<String>? boutiqueId,
      Value<bool>? supprime,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<bool>? aEnvoyer,
      Value<String>? nom,
      Value<String?>? description,
      Value<int>? prix,
      Value<String?>? categorie,
      Value<String?>? photoPath,
      Value<bool>? disponible,
      Value<int>? position,
      Value<int>? rowid}) {
    return ProduitsCompanion(
      id: id ?? this.id,
      boutiqueId: boutiqueId ?? this.boutiqueId,
      supprime: supprime ?? this.supprime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      aEnvoyer: aEnvoyer ?? this.aEnvoyer,
      nom: nom ?? this.nom,
      description: description ?? this.description,
      prix: prix ?? this.prix,
      categorie: categorie ?? this.categorie,
      photoPath: photoPath ?? this.photoPath,
      disponible: disponible ?? this.disponible,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (boutiqueId.present) {
      map['boutique_id'] = Variable<String>(boutiqueId.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (aEnvoyer.present) {
      map['a_envoyer'] = Variable<bool>(aEnvoyer.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (prix.present) {
      map['prix'] = Variable<int>(prix.value);
    }
    if (categorie.present) {
      map['categorie'] = Variable<String>(categorie.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (disponible.present) {
      map['disponible'] = Variable<bool>(disponible.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProduitsCompanion(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('nom: $nom, ')
          ..write('description: $description, ')
          ..write('prix: $prix, ')
          ..write('categorie: $categorie, ')
          ..write('photoPath: $photoPath, ')
          ..write('disponible: $disponible, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClientesTable extends Clientes with TableInfo<$ClientesTable, Cliente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _boutiqueIdMeta =
      const VerificationMeta('boutiqueId');
  @override
  late final GeneratedColumn<String> boutiqueId = GeneratedColumn<String>(
      'boutique_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supprimeMeta =
      const VerificationMeta('supprime');
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
      'supprime', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("supprime" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _aEnvoyerMeta =
      const VerificationMeta('aEnvoyer');
  @override
  late final GeneratedColumn<bool> aEnvoyer = GeneratedColumn<bool>(
      'a_envoyer', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("a_envoyer" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _telephoneMeta =
      const VerificationMeta('telephone');
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
      'telephone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        boutiqueId,
        supprime,
        createdAt,
        updatedAt,
        aEnvoyer,
        nom,
        telephone,
        note
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clientes';
  @override
  VerificationContext validateIntegrity(Insertable<Cliente> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('boutique_id')) {
      context.handle(
          _boutiqueIdMeta,
          boutiqueId.isAcceptableOrUnknown(
              data['boutique_id']!, _boutiqueIdMeta));
    } else if (isInserting) {
      context.missing(_boutiqueIdMeta);
    }
    if (data.containsKey('supprime')) {
      context.handle(_supprimeMeta,
          supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('a_envoyer')) {
      context.handle(_aEnvoyerMeta,
          aEnvoyer.isAcceptableOrUnknown(data['a_envoyer']!, _aEnvoyerMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('telephone')) {
      context.handle(_telephoneMeta,
          telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cliente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cliente(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      boutiqueId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}boutique_id'])!,
      supprime: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}supprime'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      aEnvoyer: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}a_envoyer'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      telephone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}telephone']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
    );
  }

  @override
  $ClientesTable createAlias(String alias) {
    return $ClientesTable(attachedDatabase, alias);
  }
}

class Cliente extends DataClass implements Insertable<Cliente> {
  final String id;
  final String boutiqueId;
  final bool supprime;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Modifié sur le téléphone et pas encore envoyé (colonne locale uniquement).
  final bool aEnvoyer;
  final String nom;
  final String? telephone;
  final String? note;
  const Cliente(
      {required this.id,
      required this.boutiqueId,
      required this.supprime,
      required this.createdAt,
      required this.updatedAt,
      required this.aEnvoyer,
      required this.nom,
      this.telephone,
      this.note});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['boutique_id'] = Variable<String>(boutiqueId);
    map['supprime'] = Variable<bool>(supprime);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['a_envoyer'] = Variable<bool>(aEnvoyer);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  ClientesCompanion toCompanion(bool nullToAbsent) {
    return ClientesCompanion(
      id: Value(id),
      boutiqueId: Value(boutiqueId),
      supprime: Value(supprime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      aEnvoyer: Value(aEnvoyer),
      nom: Value(nom),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory Cliente.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cliente(
      id: serializer.fromJson<String>(json['id']),
      boutiqueId: serializer.fromJson<String>(json['boutique_id']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
      aEnvoyer: serializer.fromJson<bool>(json['a_envoyer']),
      nom: serializer.fromJson<String>(json['nom']),
      telephone: serializer.fromJson<String?>(json['telephone']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'boutique_id': serializer.toJson<String>(boutiqueId),
      'supprime': serializer.toJson<bool>(supprime),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
      'a_envoyer': serializer.toJson<bool>(aEnvoyer),
      'nom': serializer.toJson<String>(nom),
      'telephone': serializer.toJson<String?>(telephone),
      'note': serializer.toJson<String?>(note),
    };
  }

  Cliente copyWith(
          {String? id,
          String? boutiqueId,
          bool? supprime,
          DateTime? createdAt,
          DateTime? updatedAt,
          bool? aEnvoyer,
          String? nom,
          Value<String?> telephone = const Value.absent(),
          Value<String?> note = const Value.absent()}) =>
      Cliente(
        id: id ?? this.id,
        boutiqueId: boutiqueId ?? this.boutiqueId,
        supprime: supprime ?? this.supprime,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        aEnvoyer: aEnvoyer ?? this.aEnvoyer,
        nom: nom ?? this.nom,
        telephone: telephone.present ? telephone.value : this.telephone,
        note: note.present ? note.value : this.note,
      );
  Cliente copyWithCompanion(ClientesCompanion data) {
    return Cliente(
      id: data.id.present ? data.id.value : this.id,
      boutiqueId:
          data.boutiqueId.present ? data.boutiqueId.value : this.boutiqueId,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      aEnvoyer: data.aEnvoyer.present ? data.aEnvoyer.value : this.aEnvoyer,
      nom: data.nom.present ? data.nom.value : this.nom,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cliente(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('nom: $nom, ')
          ..write('telephone: $telephone, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, boutiqueId, supprime, createdAt,
      updatedAt, aEnvoyer, nom, telephone, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cliente &&
          other.id == this.id &&
          other.boutiqueId == this.boutiqueId &&
          other.supprime == this.supprime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.aEnvoyer == this.aEnvoyer &&
          other.nom == this.nom &&
          other.telephone == this.telephone &&
          other.note == this.note);
}

class ClientesCompanion extends UpdateCompanion<Cliente> {
  final Value<String> id;
  final Value<String> boutiqueId;
  final Value<bool> supprime;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> aEnvoyer;
  final Value<String> nom;
  final Value<String?> telephone;
  final Value<String?> note;
  final Value<int> rowid;
  const ClientesCompanion({
    this.id = const Value.absent(),
    this.boutiqueId = const Value.absent(),
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    this.nom = const Value.absent(),
    this.telephone = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientesCompanion.insert({
    this.id = const Value.absent(),
    required String boutiqueId,
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    required String nom,
    this.telephone = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : boutiqueId = Value(boutiqueId),
        nom = Value(nom);
  static Insertable<Cliente> custom({
    Expression<String>? id,
    Expression<String>? boutiqueId,
    Expression<bool>? supprime,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? aEnvoyer,
    Expression<String>? nom,
    Expression<String>? telephone,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boutiqueId != null) 'boutique_id': boutiqueId,
      if (supprime != null) 'supprime': supprime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (aEnvoyer != null) 'a_envoyer': aEnvoyer,
      if (nom != null) 'nom': nom,
      if (telephone != null) 'telephone': telephone,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientesCompanion copyWith(
      {Value<String>? id,
      Value<String>? boutiqueId,
      Value<bool>? supprime,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<bool>? aEnvoyer,
      Value<String>? nom,
      Value<String?>? telephone,
      Value<String?>? note,
      Value<int>? rowid}) {
    return ClientesCompanion(
      id: id ?? this.id,
      boutiqueId: boutiqueId ?? this.boutiqueId,
      supprime: supprime ?? this.supprime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      aEnvoyer: aEnvoyer ?? this.aEnvoyer,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (boutiqueId.present) {
      map['boutique_id'] = Variable<String>(boutiqueId.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (aEnvoyer.present) {
      map['a_envoyer'] = Variable<bool>(aEnvoyer.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientesCompanion(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('nom: $nom, ')
          ..write('telephone: $telephone, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommandesTable extends Commandes
    with TableInfo<$CommandesTable, Commande> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommandesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _boutiqueIdMeta =
      const VerificationMeta('boutiqueId');
  @override
  late final GeneratedColumn<String> boutiqueId = GeneratedColumn<String>(
      'boutique_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supprimeMeta =
      const VerificationMeta('supprime');
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
      'supprime', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("supprime" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _aEnvoyerMeta =
      const VerificationMeta('aEnvoyer');
  @override
  late final GeneratedColumn<bool> aEnvoyer = GeneratedColumn<bool>(
      'a_envoyer', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("a_envoyer" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _clienteIdMeta =
      const VerificationMeta('clienteId');
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
      'cliente_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
      'statut', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('en_attente'));
  static const VerificationMeta _remiseMeta = const VerificationMeta('remise');
  @override
  late final GeneratedColumn<String> remise = GeneratedColumn<String>(
      'remise', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('retrait'));
  static const VerificationMeta _adresseMeta =
      const VerificationMeta('adresse');
  @override
  late final GeneratedColumn<String> adresse = GeneratedColumn<String>(
      'adresse', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
      'total', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<String> numero = GeneratedColumn<String>(
      'numero', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fraisLivraisonMeta =
      const VerificationMeta('fraisLivraison');
  @override
  late final GeneratedColumn<int> fraisLivraison = GeneratedColumn<int>(
      'frais_livraison', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _paiementPrevuMeta =
      const VerificationMeta('paiementPrevu');
  @override
  late final GeneratedColumn<String> paiementPrevu = GeneratedColumn<String>(
      'paiement_prevu', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('plus_tard'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        boutiqueId,
        supprime,
        createdAt,
        updatedAt,
        aEnvoyer,
        clienteId,
        statut,
        remise,
        adresse,
        total,
        numero,
        note,
        fraisLivraison,
        paiementPrevu
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commandes';
  @override
  VerificationContext validateIntegrity(Insertable<Commande> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('boutique_id')) {
      context.handle(
          _boutiqueIdMeta,
          boutiqueId.isAcceptableOrUnknown(
              data['boutique_id']!, _boutiqueIdMeta));
    } else if (isInserting) {
      context.missing(_boutiqueIdMeta);
    }
    if (data.containsKey('supprime')) {
      context.handle(_supprimeMeta,
          supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('a_envoyer')) {
      context.handle(_aEnvoyerMeta,
          aEnvoyer.isAcceptableOrUnknown(data['a_envoyer']!, _aEnvoyerMeta));
    }
    if (data.containsKey('cliente_id')) {
      context.handle(_clienteIdMeta,
          clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta));
    }
    if (data.containsKey('statut')) {
      context.handle(_statutMeta,
          statut.isAcceptableOrUnknown(data['statut']!, _statutMeta));
    }
    if (data.containsKey('remise')) {
      context.handle(_remiseMeta,
          remise.isAcceptableOrUnknown(data['remise']!, _remiseMeta));
    }
    if (data.containsKey('adresse')) {
      context.handle(_adresseMeta,
          adresse.isAcceptableOrUnknown(data['adresse']!, _adresseMeta));
    }
    if (data.containsKey('total')) {
      context.handle(
          _totalMeta, total.isAcceptableOrUnknown(data['total']!, _totalMeta));
    }
    if (data.containsKey('numero')) {
      context.handle(_numeroMeta,
          numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('frais_livraison')) {
      context.handle(
          _fraisLivraisonMeta,
          fraisLivraison.isAcceptableOrUnknown(
              data['frais_livraison']!, _fraisLivraisonMeta));
    }
    if (data.containsKey('paiement_prevu')) {
      context.handle(
          _paiementPrevuMeta,
          paiementPrevu.isAcceptableOrUnknown(
              data['paiement_prevu']!, _paiementPrevuMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Commande map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Commande(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      boutiqueId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}boutique_id'])!,
      supprime: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}supprime'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      aEnvoyer: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}a_envoyer'])!,
      clienteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cliente_id']),
      statut: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}statut'])!,
      remise: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remise'])!,
      adresse: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}adresse']),
      total: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total'])!,
      numero: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}numero']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      fraisLivraison: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}frais_livraison'])!,
      paiementPrevu: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}paiement_prevu'])!,
    );
  }

  @override
  $CommandesTable createAlias(String alias) {
    return $CommandesTable(attachedDatabase, alias);
  }
}

class Commande extends DataClass implements Insertable<Commande> {
  final String id;
  final String boutiqueId;
  final bool supprime;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Modifié sur le téléphone et pas encore envoyé (colonne locale uniquement).
  final bool aEnvoyer;
  final String? clienteId;
  final String statut;
  final String remise;
  final String? adresse;
  final int total;
  final String? numero;
  final String? note;
  final int fraisLivraison;
  final String paiementPrevu;
  const Commande(
      {required this.id,
      required this.boutiqueId,
      required this.supprime,
      required this.createdAt,
      required this.updatedAt,
      required this.aEnvoyer,
      this.clienteId,
      required this.statut,
      required this.remise,
      this.adresse,
      required this.total,
      this.numero,
      this.note,
      required this.fraisLivraison,
      required this.paiementPrevu});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['boutique_id'] = Variable<String>(boutiqueId);
    map['supprime'] = Variable<bool>(supprime);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['a_envoyer'] = Variable<bool>(aEnvoyer);
    if (!nullToAbsent || clienteId != null) {
      map['cliente_id'] = Variable<String>(clienteId);
    }
    map['statut'] = Variable<String>(statut);
    map['remise'] = Variable<String>(remise);
    if (!nullToAbsent || adresse != null) {
      map['adresse'] = Variable<String>(adresse);
    }
    map['total'] = Variable<int>(total);
    if (!nullToAbsent || numero != null) {
      map['numero'] = Variable<String>(numero);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['frais_livraison'] = Variable<int>(fraisLivraison);
    map['paiement_prevu'] = Variable<String>(paiementPrevu);
    return map;
  }

  CommandesCompanion toCompanion(bool nullToAbsent) {
    return CommandesCompanion(
      id: Value(id),
      boutiqueId: Value(boutiqueId),
      supprime: Value(supprime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      aEnvoyer: Value(aEnvoyer),
      clienteId: clienteId == null && nullToAbsent
          ? const Value.absent()
          : Value(clienteId),
      statut: Value(statut),
      remise: Value(remise),
      adresse: adresse == null && nullToAbsent
          ? const Value.absent()
          : Value(adresse),
      total: Value(total),
      numero:
          numero == null && nullToAbsent ? const Value.absent() : Value(numero),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      fraisLivraison: Value(fraisLivraison),
      paiementPrevu: Value(paiementPrevu),
    );
  }

  factory Commande.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Commande(
      id: serializer.fromJson<String>(json['id']),
      boutiqueId: serializer.fromJson<String>(json['boutique_id']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
      aEnvoyer: serializer.fromJson<bool>(json['a_envoyer']),
      clienteId: serializer.fromJson<String?>(json['cliente_id']),
      statut: serializer.fromJson<String>(json['statut']),
      remise: serializer.fromJson<String>(json['remise']),
      adresse: serializer.fromJson<String?>(json['adresse']),
      total: serializer.fromJson<int>(json['total']),
      numero: serializer.fromJson<String?>(json['numero']),
      note: serializer.fromJson<String?>(json['note']),
      fraisLivraison: serializer.fromJson<int>(json['frais_livraison']),
      paiementPrevu: serializer.fromJson<String>(json['paiement_prevu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'boutique_id': serializer.toJson<String>(boutiqueId),
      'supprime': serializer.toJson<bool>(supprime),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
      'a_envoyer': serializer.toJson<bool>(aEnvoyer),
      'cliente_id': serializer.toJson<String?>(clienteId),
      'statut': serializer.toJson<String>(statut),
      'remise': serializer.toJson<String>(remise),
      'adresse': serializer.toJson<String?>(adresse),
      'total': serializer.toJson<int>(total),
      'numero': serializer.toJson<String?>(numero),
      'note': serializer.toJson<String?>(note),
      'frais_livraison': serializer.toJson<int>(fraisLivraison),
      'paiement_prevu': serializer.toJson<String>(paiementPrevu),
    };
  }

  Commande copyWith(
          {String? id,
          String? boutiqueId,
          bool? supprime,
          DateTime? createdAt,
          DateTime? updatedAt,
          bool? aEnvoyer,
          Value<String?> clienteId = const Value.absent(),
          String? statut,
          String? remise,
          Value<String?> adresse = const Value.absent(),
          int? total,
          Value<String?> numero = const Value.absent(),
          Value<String?> note = const Value.absent(),
          int? fraisLivraison,
          String? paiementPrevu}) =>
      Commande(
        id: id ?? this.id,
        boutiqueId: boutiqueId ?? this.boutiqueId,
        supprime: supprime ?? this.supprime,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        aEnvoyer: aEnvoyer ?? this.aEnvoyer,
        clienteId: clienteId.present ? clienteId.value : this.clienteId,
        statut: statut ?? this.statut,
        remise: remise ?? this.remise,
        adresse: adresse.present ? adresse.value : this.adresse,
        total: total ?? this.total,
        numero: numero.present ? numero.value : this.numero,
        note: note.present ? note.value : this.note,
        fraisLivraison: fraisLivraison ?? this.fraisLivraison,
        paiementPrevu: paiementPrevu ?? this.paiementPrevu,
      );
  Commande copyWithCompanion(CommandesCompanion data) {
    return Commande(
      id: data.id.present ? data.id.value : this.id,
      boutiqueId:
          data.boutiqueId.present ? data.boutiqueId.value : this.boutiqueId,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      aEnvoyer: data.aEnvoyer.present ? data.aEnvoyer.value : this.aEnvoyer,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      statut: data.statut.present ? data.statut.value : this.statut,
      remise: data.remise.present ? data.remise.value : this.remise,
      adresse: data.adresse.present ? data.adresse.value : this.adresse,
      total: data.total.present ? data.total.value : this.total,
      numero: data.numero.present ? data.numero.value : this.numero,
      note: data.note.present ? data.note.value : this.note,
      fraisLivraison: data.fraisLivraison.present
          ? data.fraisLivraison.value
          : this.fraisLivraison,
      paiementPrevu: data.paiementPrevu.present
          ? data.paiementPrevu.value
          : this.paiementPrevu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Commande(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('clienteId: $clienteId, ')
          ..write('statut: $statut, ')
          ..write('remise: $remise, ')
          ..write('adresse: $adresse, ')
          ..write('total: $total, ')
          ..write('numero: $numero, ')
          ..write('note: $note, ')
          ..write('fraisLivraison: $fraisLivraison, ')
          ..write('paiementPrevu: $paiementPrevu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      boutiqueId,
      supprime,
      createdAt,
      updatedAt,
      aEnvoyer,
      clienteId,
      statut,
      remise,
      adresse,
      total,
      numero,
      note,
      fraisLivraison,
      paiementPrevu);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Commande &&
          other.id == this.id &&
          other.boutiqueId == this.boutiqueId &&
          other.supprime == this.supprime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.aEnvoyer == this.aEnvoyer &&
          other.clienteId == this.clienteId &&
          other.statut == this.statut &&
          other.remise == this.remise &&
          other.adresse == this.adresse &&
          other.total == this.total &&
          other.numero == this.numero &&
          other.note == this.note &&
          other.fraisLivraison == this.fraisLivraison &&
          other.paiementPrevu == this.paiementPrevu);
}

class CommandesCompanion extends UpdateCompanion<Commande> {
  final Value<String> id;
  final Value<String> boutiqueId;
  final Value<bool> supprime;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> aEnvoyer;
  final Value<String?> clienteId;
  final Value<String> statut;
  final Value<String> remise;
  final Value<String?> adresse;
  final Value<int> total;
  final Value<String?> numero;
  final Value<String?> note;
  final Value<int> fraisLivraison;
  final Value<String> paiementPrevu;
  final Value<int> rowid;
  const CommandesCompanion({
    this.id = const Value.absent(),
    this.boutiqueId = const Value.absent(),
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.statut = const Value.absent(),
    this.remise = const Value.absent(),
    this.adresse = const Value.absent(),
    this.total = const Value.absent(),
    this.numero = const Value.absent(),
    this.note = const Value.absent(),
    this.fraisLivraison = const Value.absent(),
    this.paiementPrevu = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommandesCompanion.insert({
    this.id = const Value.absent(),
    required String boutiqueId,
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.statut = const Value.absent(),
    this.remise = const Value.absent(),
    this.adresse = const Value.absent(),
    this.total = const Value.absent(),
    this.numero = const Value.absent(),
    this.note = const Value.absent(),
    this.fraisLivraison = const Value.absent(),
    this.paiementPrevu = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : boutiqueId = Value(boutiqueId);
  static Insertable<Commande> custom({
    Expression<String>? id,
    Expression<String>? boutiqueId,
    Expression<bool>? supprime,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? aEnvoyer,
    Expression<String>? clienteId,
    Expression<String>? statut,
    Expression<String>? remise,
    Expression<String>? adresse,
    Expression<int>? total,
    Expression<String>? numero,
    Expression<String>? note,
    Expression<int>? fraisLivraison,
    Expression<String>? paiementPrevu,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boutiqueId != null) 'boutique_id': boutiqueId,
      if (supprime != null) 'supprime': supprime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (aEnvoyer != null) 'a_envoyer': aEnvoyer,
      if (clienteId != null) 'cliente_id': clienteId,
      if (statut != null) 'statut': statut,
      if (remise != null) 'remise': remise,
      if (adresse != null) 'adresse': adresse,
      if (total != null) 'total': total,
      if (numero != null) 'numero': numero,
      if (note != null) 'note': note,
      if (fraisLivraison != null) 'frais_livraison': fraisLivraison,
      if (paiementPrevu != null) 'paiement_prevu': paiementPrevu,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommandesCompanion copyWith(
      {Value<String>? id,
      Value<String>? boutiqueId,
      Value<bool>? supprime,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<bool>? aEnvoyer,
      Value<String?>? clienteId,
      Value<String>? statut,
      Value<String>? remise,
      Value<String?>? adresse,
      Value<int>? total,
      Value<String?>? numero,
      Value<String?>? note,
      Value<int>? fraisLivraison,
      Value<String>? paiementPrevu,
      Value<int>? rowid}) {
    return CommandesCompanion(
      id: id ?? this.id,
      boutiqueId: boutiqueId ?? this.boutiqueId,
      supprime: supprime ?? this.supprime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      aEnvoyer: aEnvoyer ?? this.aEnvoyer,
      clienteId: clienteId ?? this.clienteId,
      statut: statut ?? this.statut,
      remise: remise ?? this.remise,
      adresse: adresse ?? this.adresse,
      total: total ?? this.total,
      numero: numero ?? this.numero,
      note: note ?? this.note,
      fraisLivraison: fraisLivraison ?? this.fraisLivraison,
      paiementPrevu: paiementPrevu ?? this.paiementPrevu,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (boutiqueId.present) {
      map['boutique_id'] = Variable<String>(boutiqueId.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (aEnvoyer.present) {
      map['a_envoyer'] = Variable<bool>(aEnvoyer.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (remise.present) {
      map['remise'] = Variable<String>(remise.value);
    }
    if (adresse.present) {
      map['adresse'] = Variable<String>(adresse.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (numero.present) {
      map['numero'] = Variable<String>(numero.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (fraisLivraison.present) {
      map['frais_livraison'] = Variable<int>(fraisLivraison.value);
    }
    if (paiementPrevu.present) {
      map['paiement_prevu'] = Variable<String>(paiementPrevu.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommandesCompanion(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('clienteId: $clienteId, ')
          ..write('statut: $statut, ')
          ..write('remise: $remise, ')
          ..write('adresse: $adresse, ')
          ..write('total: $total, ')
          ..write('numero: $numero, ')
          ..write('note: $note, ')
          ..write('fraisLivraison: $fraisLivraison, ')
          ..write('paiementPrevu: $paiementPrevu, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LignesCommandeTable extends LignesCommande
    with TableInfo<$LignesCommandeTable, LignesCommandeData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LignesCommandeTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _boutiqueIdMeta =
      const VerificationMeta('boutiqueId');
  @override
  late final GeneratedColumn<String> boutiqueId = GeneratedColumn<String>(
      'boutique_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supprimeMeta =
      const VerificationMeta('supprime');
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
      'supprime', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("supprime" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _aEnvoyerMeta =
      const VerificationMeta('aEnvoyer');
  @override
  late final GeneratedColumn<bool> aEnvoyer = GeneratedColumn<bool>(
      'a_envoyer', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("a_envoyer" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _commandeIdMeta =
      const VerificationMeta('commandeId');
  @override
  late final GeneratedColumn<String> commandeId = GeneratedColumn<String>(
      'commande_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _produitIdMeta =
      const VerificationMeta('produitId');
  @override
  late final GeneratedColumn<String> produitId = GeneratedColumn<String>(
      'produit_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nomProduitMeta =
      const VerificationMeta('nomProduit');
  @override
  late final GeneratedColumn<String> nomProduit = GeneratedColumn<String>(
      'nom_produit', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantiteMeta =
      const VerificationMeta('quantite');
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
      'quantite', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _prixUnitaireMeta =
      const VerificationMeta('prixUnitaire');
  @override
  late final GeneratedColumn<int> prixUnitaire = GeneratedColumn<int>(
      'prix_unitaire', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        boutiqueId,
        supprime,
        createdAt,
        updatedAt,
        aEnvoyer,
        commandeId,
        produitId,
        nomProduit,
        quantite,
        prixUnitaire
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lignes_commande';
  @override
  VerificationContext validateIntegrity(Insertable<LignesCommandeData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('boutique_id')) {
      context.handle(
          _boutiqueIdMeta,
          boutiqueId.isAcceptableOrUnknown(
              data['boutique_id']!, _boutiqueIdMeta));
    } else if (isInserting) {
      context.missing(_boutiqueIdMeta);
    }
    if (data.containsKey('supprime')) {
      context.handle(_supprimeMeta,
          supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('a_envoyer')) {
      context.handle(_aEnvoyerMeta,
          aEnvoyer.isAcceptableOrUnknown(data['a_envoyer']!, _aEnvoyerMeta));
    }
    if (data.containsKey('commande_id')) {
      context.handle(
          _commandeIdMeta,
          commandeId.isAcceptableOrUnknown(
              data['commande_id']!, _commandeIdMeta));
    } else if (isInserting) {
      context.missing(_commandeIdMeta);
    }
    if (data.containsKey('produit_id')) {
      context.handle(_produitIdMeta,
          produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta));
    }
    if (data.containsKey('nom_produit')) {
      context.handle(
          _nomProduitMeta,
          nomProduit.isAcceptableOrUnknown(
              data['nom_produit']!, _nomProduitMeta));
    } else if (isInserting) {
      context.missing(_nomProduitMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(_quantiteMeta,
          quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta));
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
          _prixUnitaireMeta,
          prixUnitaire.isAcceptableOrUnknown(
              data['prix_unitaire']!, _prixUnitaireMeta));
    } else if (isInserting) {
      context.missing(_prixUnitaireMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LignesCommandeData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LignesCommandeData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      boutiqueId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}boutique_id'])!,
      supprime: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}supprime'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      aEnvoyer: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}a_envoyer'])!,
      commandeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}commande_id'])!,
      produitId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}produit_id']),
      nomProduit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom_produit'])!,
      quantite: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantite'])!,
      prixUnitaire: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}prix_unitaire'])!,
    );
  }

  @override
  $LignesCommandeTable createAlias(String alias) {
    return $LignesCommandeTable(attachedDatabase, alias);
  }
}

class LignesCommandeData extends DataClass
    implements Insertable<LignesCommandeData> {
  final String id;
  final String boutiqueId;
  final bool supprime;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Modifié sur le téléphone et pas encore envoyé (colonne locale uniquement).
  final bool aEnvoyer;
  final String commandeId;
  final String? produitId;
  final String nomProduit;
  final int quantite;
  final int prixUnitaire;
  const LignesCommandeData(
      {required this.id,
      required this.boutiqueId,
      required this.supprime,
      required this.createdAt,
      required this.updatedAt,
      required this.aEnvoyer,
      required this.commandeId,
      this.produitId,
      required this.nomProduit,
      required this.quantite,
      required this.prixUnitaire});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['boutique_id'] = Variable<String>(boutiqueId);
    map['supprime'] = Variable<bool>(supprime);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['a_envoyer'] = Variable<bool>(aEnvoyer);
    map['commande_id'] = Variable<String>(commandeId);
    if (!nullToAbsent || produitId != null) {
      map['produit_id'] = Variable<String>(produitId);
    }
    map['nom_produit'] = Variable<String>(nomProduit);
    map['quantite'] = Variable<int>(quantite);
    map['prix_unitaire'] = Variable<int>(prixUnitaire);
    return map;
  }

  LignesCommandeCompanion toCompanion(bool nullToAbsent) {
    return LignesCommandeCompanion(
      id: Value(id),
      boutiqueId: Value(boutiqueId),
      supprime: Value(supprime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      aEnvoyer: Value(aEnvoyer),
      commandeId: Value(commandeId),
      produitId: produitId == null && nullToAbsent
          ? const Value.absent()
          : Value(produitId),
      nomProduit: Value(nomProduit),
      quantite: Value(quantite),
      prixUnitaire: Value(prixUnitaire),
    );
  }

  factory LignesCommandeData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LignesCommandeData(
      id: serializer.fromJson<String>(json['id']),
      boutiqueId: serializer.fromJson<String>(json['boutique_id']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
      aEnvoyer: serializer.fromJson<bool>(json['a_envoyer']),
      commandeId: serializer.fromJson<String>(json['commande_id']),
      produitId: serializer.fromJson<String?>(json['produit_id']),
      nomProduit: serializer.fromJson<String>(json['nom_produit']),
      quantite: serializer.fromJson<int>(json['quantite']),
      prixUnitaire: serializer.fromJson<int>(json['prix_unitaire']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'boutique_id': serializer.toJson<String>(boutiqueId),
      'supprime': serializer.toJson<bool>(supprime),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
      'a_envoyer': serializer.toJson<bool>(aEnvoyer),
      'commande_id': serializer.toJson<String>(commandeId),
      'produit_id': serializer.toJson<String?>(produitId),
      'nom_produit': serializer.toJson<String>(nomProduit),
      'quantite': serializer.toJson<int>(quantite),
      'prix_unitaire': serializer.toJson<int>(prixUnitaire),
    };
  }

  LignesCommandeData copyWith(
          {String? id,
          String? boutiqueId,
          bool? supprime,
          DateTime? createdAt,
          DateTime? updatedAt,
          bool? aEnvoyer,
          String? commandeId,
          Value<String?> produitId = const Value.absent(),
          String? nomProduit,
          int? quantite,
          int? prixUnitaire}) =>
      LignesCommandeData(
        id: id ?? this.id,
        boutiqueId: boutiqueId ?? this.boutiqueId,
        supprime: supprime ?? this.supprime,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        aEnvoyer: aEnvoyer ?? this.aEnvoyer,
        commandeId: commandeId ?? this.commandeId,
        produitId: produitId.present ? produitId.value : this.produitId,
        nomProduit: nomProduit ?? this.nomProduit,
        quantite: quantite ?? this.quantite,
        prixUnitaire: prixUnitaire ?? this.prixUnitaire,
      );
  LignesCommandeData copyWithCompanion(LignesCommandeCompanion data) {
    return LignesCommandeData(
      id: data.id.present ? data.id.value : this.id,
      boutiqueId:
          data.boutiqueId.present ? data.boutiqueId.value : this.boutiqueId,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      aEnvoyer: data.aEnvoyer.present ? data.aEnvoyer.value : this.aEnvoyer,
      commandeId:
          data.commandeId.present ? data.commandeId.value : this.commandeId,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      nomProduit:
          data.nomProduit.present ? data.nomProduit.value : this.nomProduit,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LignesCommandeData(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('commandeId: $commandeId, ')
          ..write('produitId: $produitId, ')
          ..write('nomProduit: $nomProduit, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      boutiqueId,
      supprime,
      createdAt,
      updatedAt,
      aEnvoyer,
      commandeId,
      produitId,
      nomProduit,
      quantite,
      prixUnitaire);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LignesCommandeData &&
          other.id == this.id &&
          other.boutiqueId == this.boutiqueId &&
          other.supprime == this.supprime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.aEnvoyer == this.aEnvoyer &&
          other.commandeId == this.commandeId &&
          other.produitId == this.produitId &&
          other.nomProduit == this.nomProduit &&
          other.quantite == this.quantite &&
          other.prixUnitaire == this.prixUnitaire);
}

class LignesCommandeCompanion extends UpdateCompanion<LignesCommandeData> {
  final Value<String> id;
  final Value<String> boutiqueId;
  final Value<bool> supprime;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> aEnvoyer;
  final Value<String> commandeId;
  final Value<String?> produitId;
  final Value<String> nomProduit;
  final Value<int> quantite;
  final Value<int> prixUnitaire;
  final Value<int> rowid;
  const LignesCommandeCompanion({
    this.id = const Value.absent(),
    this.boutiqueId = const Value.absent(),
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    this.commandeId = const Value.absent(),
    this.produitId = const Value.absent(),
    this.nomProduit = const Value.absent(),
    this.quantite = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LignesCommandeCompanion.insert({
    this.id = const Value.absent(),
    required String boutiqueId,
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    required String commandeId,
    this.produitId = const Value.absent(),
    required String nomProduit,
    required int quantite,
    required int prixUnitaire,
    this.rowid = const Value.absent(),
  })  : boutiqueId = Value(boutiqueId),
        commandeId = Value(commandeId),
        nomProduit = Value(nomProduit),
        quantite = Value(quantite),
        prixUnitaire = Value(prixUnitaire);
  static Insertable<LignesCommandeData> custom({
    Expression<String>? id,
    Expression<String>? boutiqueId,
    Expression<bool>? supprime,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? aEnvoyer,
    Expression<String>? commandeId,
    Expression<String>? produitId,
    Expression<String>? nomProduit,
    Expression<int>? quantite,
    Expression<int>? prixUnitaire,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boutiqueId != null) 'boutique_id': boutiqueId,
      if (supprime != null) 'supprime': supprime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (aEnvoyer != null) 'a_envoyer': aEnvoyer,
      if (commandeId != null) 'commande_id': commandeId,
      if (produitId != null) 'produit_id': produitId,
      if (nomProduit != null) 'nom_produit': nomProduit,
      if (quantite != null) 'quantite': quantite,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LignesCommandeCompanion copyWith(
      {Value<String>? id,
      Value<String>? boutiqueId,
      Value<bool>? supprime,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<bool>? aEnvoyer,
      Value<String>? commandeId,
      Value<String?>? produitId,
      Value<String>? nomProduit,
      Value<int>? quantite,
      Value<int>? prixUnitaire,
      Value<int>? rowid}) {
    return LignesCommandeCompanion(
      id: id ?? this.id,
      boutiqueId: boutiqueId ?? this.boutiqueId,
      supprime: supprime ?? this.supprime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      aEnvoyer: aEnvoyer ?? this.aEnvoyer,
      commandeId: commandeId ?? this.commandeId,
      produitId: produitId ?? this.produitId,
      nomProduit: nomProduit ?? this.nomProduit,
      quantite: quantite ?? this.quantite,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (boutiqueId.present) {
      map['boutique_id'] = Variable<String>(boutiqueId.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (aEnvoyer.present) {
      map['a_envoyer'] = Variable<bool>(aEnvoyer.value);
    }
    if (commandeId.present) {
      map['commande_id'] = Variable<String>(commandeId.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<String>(produitId.value);
    }
    if (nomProduit.present) {
      map['nom_produit'] = Variable<String>(nomProduit.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<int>(prixUnitaire.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LignesCommandeCompanion(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('commandeId: $commandeId, ')
          ..write('produitId: $produitId, ')
          ..write('nomProduit: $nomProduit, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaiementsTable extends Paiements
    with TableInfo<$PaiementsTable, Paiement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaiementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _boutiqueIdMeta =
      const VerificationMeta('boutiqueId');
  @override
  late final GeneratedColumn<String> boutiqueId = GeneratedColumn<String>(
      'boutique_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supprimeMeta =
      const VerificationMeta('supprime');
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
      'supprime', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("supprime" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _aEnvoyerMeta =
      const VerificationMeta('aEnvoyer');
  @override
  late final GeneratedColumn<bool> aEnvoyer = GeneratedColumn<bool>(
      'a_envoyer', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("a_envoyer" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _commandeIdMeta =
      const VerificationMeta('commandeId');
  @override
  late final GeneratedColumn<String> commandeId = GeneratedColumn<String>(
      'commande_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _clienteIdMeta =
      const VerificationMeta('clienteId');
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
      'cliente_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _montantMeta =
      const VerificationMeta('montant');
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
      'montant', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _moyenMeta = const VerificationMeta('moyen');
  @override
  late final GeneratedColumn<String> moyen = GeneratedColumn<String>(
      'moyen', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payeLeMeta = const VerificationMeta('payeLe');
  @override
  late final GeneratedColumn<DateTime> payeLe = GeneratedColumn<DateTime>(
      'paye_le', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        boutiqueId,
        supprime,
        createdAt,
        updatedAt,
        aEnvoyer,
        commandeId,
        clienteId,
        montant,
        moyen,
        payeLe
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paiements';
  @override
  VerificationContext validateIntegrity(Insertable<Paiement> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('boutique_id')) {
      context.handle(
          _boutiqueIdMeta,
          boutiqueId.isAcceptableOrUnknown(
              data['boutique_id']!, _boutiqueIdMeta));
    } else if (isInserting) {
      context.missing(_boutiqueIdMeta);
    }
    if (data.containsKey('supprime')) {
      context.handle(_supprimeMeta,
          supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('a_envoyer')) {
      context.handle(_aEnvoyerMeta,
          aEnvoyer.isAcceptableOrUnknown(data['a_envoyer']!, _aEnvoyerMeta));
    }
    if (data.containsKey('commande_id')) {
      context.handle(
          _commandeIdMeta,
          commandeId.isAcceptableOrUnknown(
              data['commande_id']!, _commandeIdMeta));
    }
    if (data.containsKey('cliente_id')) {
      context.handle(_clienteIdMeta,
          clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta));
    }
    if (data.containsKey('montant')) {
      context.handle(_montantMeta,
          montant.isAcceptableOrUnknown(data['montant']!, _montantMeta));
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('moyen')) {
      context.handle(
          _moyenMeta, moyen.isAcceptableOrUnknown(data['moyen']!, _moyenMeta));
    } else if (isInserting) {
      context.missing(_moyenMeta);
    }
    if (data.containsKey('paye_le')) {
      context.handle(_payeLeMeta,
          payeLe.isAcceptableOrUnknown(data['paye_le']!, _payeLeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Paiement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Paiement(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      boutiqueId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}boutique_id'])!,
      supprime: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}supprime'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      aEnvoyer: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}a_envoyer'])!,
      commandeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}commande_id']),
      clienteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cliente_id']),
      montant: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}montant'])!,
      moyen: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}moyen'])!,
      payeLe: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}paye_le'])!,
    );
  }

  @override
  $PaiementsTable createAlias(String alias) {
    return $PaiementsTable(attachedDatabase, alias);
  }
}

class Paiement extends DataClass implements Insertable<Paiement> {
  final String id;
  final String boutiqueId;
  final bool supprime;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Modifié sur le téléphone et pas encore envoyé (colonne locale uniquement).
  final bool aEnvoyer;
  final String? commandeId;
  final String? clienteId;
  final int montant;
  final String moyen;
  final DateTime payeLe;
  const Paiement(
      {required this.id,
      required this.boutiqueId,
      required this.supprime,
      required this.createdAt,
      required this.updatedAt,
      required this.aEnvoyer,
      this.commandeId,
      this.clienteId,
      required this.montant,
      required this.moyen,
      required this.payeLe});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['boutique_id'] = Variable<String>(boutiqueId);
    map['supprime'] = Variable<bool>(supprime);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['a_envoyer'] = Variable<bool>(aEnvoyer);
    if (!nullToAbsent || commandeId != null) {
      map['commande_id'] = Variable<String>(commandeId);
    }
    if (!nullToAbsent || clienteId != null) {
      map['cliente_id'] = Variable<String>(clienteId);
    }
    map['montant'] = Variable<int>(montant);
    map['moyen'] = Variable<String>(moyen);
    map['paye_le'] = Variable<DateTime>(payeLe);
    return map;
  }

  PaiementsCompanion toCompanion(bool nullToAbsent) {
    return PaiementsCompanion(
      id: Value(id),
      boutiqueId: Value(boutiqueId),
      supprime: Value(supprime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      aEnvoyer: Value(aEnvoyer),
      commandeId: commandeId == null && nullToAbsent
          ? const Value.absent()
          : Value(commandeId),
      clienteId: clienteId == null && nullToAbsent
          ? const Value.absent()
          : Value(clienteId),
      montant: Value(montant),
      moyen: Value(moyen),
      payeLe: Value(payeLe),
    );
  }

  factory Paiement.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Paiement(
      id: serializer.fromJson<String>(json['id']),
      boutiqueId: serializer.fromJson<String>(json['boutique_id']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
      aEnvoyer: serializer.fromJson<bool>(json['a_envoyer']),
      commandeId: serializer.fromJson<String?>(json['commande_id']),
      clienteId: serializer.fromJson<String?>(json['cliente_id']),
      montant: serializer.fromJson<int>(json['montant']),
      moyen: serializer.fromJson<String>(json['moyen']),
      payeLe: serializer.fromJson<DateTime>(json['paye_le']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'boutique_id': serializer.toJson<String>(boutiqueId),
      'supprime': serializer.toJson<bool>(supprime),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
      'a_envoyer': serializer.toJson<bool>(aEnvoyer),
      'commande_id': serializer.toJson<String?>(commandeId),
      'cliente_id': serializer.toJson<String?>(clienteId),
      'montant': serializer.toJson<int>(montant),
      'moyen': serializer.toJson<String>(moyen),
      'paye_le': serializer.toJson<DateTime>(payeLe),
    };
  }

  Paiement copyWith(
          {String? id,
          String? boutiqueId,
          bool? supprime,
          DateTime? createdAt,
          DateTime? updatedAt,
          bool? aEnvoyer,
          Value<String?> commandeId = const Value.absent(),
          Value<String?> clienteId = const Value.absent(),
          int? montant,
          String? moyen,
          DateTime? payeLe}) =>
      Paiement(
        id: id ?? this.id,
        boutiqueId: boutiqueId ?? this.boutiqueId,
        supprime: supprime ?? this.supprime,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        aEnvoyer: aEnvoyer ?? this.aEnvoyer,
        commandeId: commandeId.present ? commandeId.value : this.commandeId,
        clienteId: clienteId.present ? clienteId.value : this.clienteId,
        montant: montant ?? this.montant,
        moyen: moyen ?? this.moyen,
        payeLe: payeLe ?? this.payeLe,
      );
  Paiement copyWithCompanion(PaiementsCompanion data) {
    return Paiement(
      id: data.id.present ? data.id.value : this.id,
      boutiqueId:
          data.boutiqueId.present ? data.boutiqueId.value : this.boutiqueId,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      aEnvoyer: data.aEnvoyer.present ? data.aEnvoyer.value : this.aEnvoyer,
      commandeId:
          data.commandeId.present ? data.commandeId.value : this.commandeId,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      montant: data.montant.present ? data.montant.value : this.montant,
      moyen: data.moyen.present ? data.moyen.value : this.moyen,
      payeLe: data.payeLe.present ? data.payeLe.value : this.payeLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Paiement(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('commandeId: $commandeId, ')
          ..write('clienteId: $clienteId, ')
          ..write('montant: $montant, ')
          ..write('moyen: $moyen, ')
          ..write('payeLe: $payeLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, boutiqueId, supprime, createdAt,
      updatedAt, aEnvoyer, commandeId, clienteId, montant, moyen, payeLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Paiement &&
          other.id == this.id &&
          other.boutiqueId == this.boutiqueId &&
          other.supprime == this.supprime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.aEnvoyer == this.aEnvoyer &&
          other.commandeId == this.commandeId &&
          other.clienteId == this.clienteId &&
          other.montant == this.montant &&
          other.moyen == this.moyen &&
          other.payeLe == this.payeLe);
}

class PaiementsCompanion extends UpdateCompanion<Paiement> {
  final Value<String> id;
  final Value<String> boutiqueId;
  final Value<bool> supprime;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> aEnvoyer;
  final Value<String?> commandeId;
  final Value<String?> clienteId;
  final Value<int> montant;
  final Value<String> moyen;
  final Value<DateTime> payeLe;
  final Value<int> rowid;
  const PaiementsCompanion({
    this.id = const Value.absent(),
    this.boutiqueId = const Value.absent(),
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    this.commandeId = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.montant = const Value.absent(),
    this.moyen = const Value.absent(),
    this.payeLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaiementsCompanion.insert({
    this.id = const Value.absent(),
    required String boutiqueId,
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    this.commandeId = const Value.absent(),
    this.clienteId = const Value.absent(),
    required int montant,
    required String moyen,
    this.payeLe = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : boutiqueId = Value(boutiqueId),
        montant = Value(montant),
        moyen = Value(moyen);
  static Insertable<Paiement> custom({
    Expression<String>? id,
    Expression<String>? boutiqueId,
    Expression<bool>? supprime,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? aEnvoyer,
    Expression<String>? commandeId,
    Expression<String>? clienteId,
    Expression<int>? montant,
    Expression<String>? moyen,
    Expression<DateTime>? payeLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boutiqueId != null) 'boutique_id': boutiqueId,
      if (supprime != null) 'supprime': supprime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (aEnvoyer != null) 'a_envoyer': aEnvoyer,
      if (commandeId != null) 'commande_id': commandeId,
      if (clienteId != null) 'cliente_id': clienteId,
      if (montant != null) 'montant': montant,
      if (moyen != null) 'moyen': moyen,
      if (payeLe != null) 'paye_le': payeLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaiementsCompanion copyWith(
      {Value<String>? id,
      Value<String>? boutiqueId,
      Value<bool>? supprime,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<bool>? aEnvoyer,
      Value<String?>? commandeId,
      Value<String?>? clienteId,
      Value<int>? montant,
      Value<String>? moyen,
      Value<DateTime>? payeLe,
      Value<int>? rowid}) {
    return PaiementsCompanion(
      id: id ?? this.id,
      boutiqueId: boutiqueId ?? this.boutiqueId,
      supprime: supprime ?? this.supprime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      aEnvoyer: aEnvoyer ?? this.aEnvoyer,
      commandeId: commandeId ?? this.commandeId,
      clienteId: clienteId ?? this.clienteId,
      montant: montant ?? this.montant,
      moyen: moyen ?? this.moyen,
      payeLe: payeLe ?? this.payeLe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (boutiqueId.present) {
      map['boutique_id'] = Variable<String>(boutiqueId.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (aEnvoyer.present) {
      map['a_envoyer'] = Variable<bool>(aEnvoyer.value);
    }
    if (commandeId.present) {
      map['commande_id'] = Variable<String>(commandeId.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    if (moyen.present) {
      map['moyen'] = Variable<String>(moyen.value);
    }
    if (payeLe.present) {
      map['paye_le'] = Variable<DateTime>(payeLe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaiementsCompanion(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('commandeId: $commandeId, ')
          ..write('clienteId: $clienteId, ')
          ..write('montant: $montant, ')
          ..write('moyen: $moyen, ')
          ..write('payeLe: $payeLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RelancesTable extends Relances with TableInfo<$RelancesTable, Relance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _boutiqueIdMeta =
      const VerificationMeta('boutiqueId');
  @override
  late final GeneratedColumn<String> boutiqueId = GeneratedColumn<String>(
      'boutique_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supprimeMeta =
      const VerificationMeta('supprime');
  @override
  late final GeneratedColumn<bool> supprime = GeneratedColumn<bool>(
      'supprime', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("supprime" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  static const VerificationMeta _aEnvoyerMeta =
      const VerificationMeta('aEnvoyer');
  @override
  late final GeneratedColumn<bool> aEnvoyer = GeneratedColumn<bool>(
      'a_envoyer', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("a_envoyer" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _clienteIdMeta =
      const VerificationMeta('clienteId');
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
      'cliente_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _envoyeeLeMeta =
      const VerificationMeta('envoyeeLe');
  @override
  late final GeneratedColumn<DateTime> envoyeeLe = GeneratedColumn<DateTime>(
      'envoyee_le', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      clientDefault: maintenant);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        boutiqueId,
        supprime,
        createdAt,
        updatedAt,
        aEnvoyer,
        clienteId,
        envoyeeLe
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relances';
  @override
  VerificationContext validateIntegrity(Insertable<Relance> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('boutique_id')) {
      context.handle(
          _boutiqueIdMeta,
          boutiqueId.isAcceptableOrUnknown(
              data['boutique_id']!, _boutiqueIdMeta));
    } else if (isInserting) {
      context.missing(_boutiqueIdMeta);
    }
    if (data.containsKey('supprime')) {
      context.handle(_supprimeMeta,
          supprime.isAcceptableOrUnknown(data['supprime']!, _supprimeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('a_envoyer')) {
      context.handle(_aEnvoyerMeta,
          aEnvoyer.isAcceptableOrUnknown(data['a_envoyer']!, _aEnvoyerMeta));
    }
    if (data.containsKey('cliente_id')) {
      context.handle(_clienteIdMeta,
          clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta));
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('envoyee_le')) {
      context.handle(_envoyeeLeMeta,
          envoyeeLe.isAcceptableOrUnknown(data['envoyee_le']!, _envoyeeLeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Relance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Relance(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      boutiqueId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}boutique_id'])!,
      supprime: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}supprime'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      aEnvoyer: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}a_envoyer'])!,
      clienteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cliente_id'])!,
      envoyeeLe: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}envoyee_le'])!,
    );
  }

  @override
  $RelancesTable createAlias(String alias) {
    return $RelancesTable(attachedDatabase, alias);
  }
}

class Relance extends DataClass implements Insertable<Relance> {
  final String id;
  final String boutiqueId;
  final bool supprime;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Modifié sur le téléphone et pas encore envoyé (colonne locale uniquement).
  final bool aEnvoyer;
  final String clienteId;
  final DateTime envoyeeLe;
  const Relance(
      {required this.id,
      required this.boutiqueId,
      required this.supprime,
      required this.createdAt,
      required this.updatedAt,
      required this.aEnvoyer,
      required this.clienteId,
      required this.envoyeeLe});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['boutique_id'] = Variable<String>(boutiqueId);
    map['supprime'] = Variable<bool>(supprime);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['a_envoyer'] = Variable<bool>(aEnvoyer);
    map['cliente_id'] = Variable<String>(clienteId);
    map['envoyee_le'] = Variable<DateTime>(envoyeeLe);
    return map;
  }

  RelancesCompanion toCompanion(bool nullToAbsent) {
    return RelancesCompanion(
      id: Value(id),
      boutiqueId: Value(boutiqueId),
      supprime: Value(supprime),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      aEnvoyer: Value(aEnvoyer),
      clienteId: Value(clienteId),
      envoyeeLe: Value(envoyeeLe),
    );
  }

  factory Relance.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Relance(
      id: serializer.fromJson<String>(json['id']),
      boutiqueId: serializer.fromJson<String>(json['boutique_id']),
      supprime: serializer.fromJson<bool>(json['supprime']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
      aEnvoyer: serializer.fromJson<bool>(json['a_envoyer']),
      clienteId: serializer.fromJson<String>(json['cliente_id']),
      envoyeeLe: serializer.fromJson<DateTime>(json['envoyee_le']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'boutique_id': serializer.toJson<String>(boutiqueId),
      'supprime': serializer.toJson<bool>(supprime),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
      'a_envoyer': serializer.toJson<bool>(aEnvoyer),
      'cliente_id': serializer.toJson<String>(clienteId),
      'envoyee_le': serializer.toJson<DateTime>(envoyeeLe),
    };
  }

  Relance copyWith(
          {String? id,
          String? boutiqueId,
          bool? supprime,
          DateTime? createdAt,
          DateTime? updatedAt,
          bool? aEnvoyer,
          String? clienteId,
          DateTime? envoyeeLe}) =>
      Relance(
        id: id ?? this.id,
        boutiqueId: boutiqueId ?? this.boutiqueId,
        supprime: supprime ?? this.supprime,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        aEnvoyer: aEnvoyer ?? this.aEnvoyer,
        clienteId: clienteId ?? this.clienteId,
        envoyeeLe: envoyeeLe ?? this.envoyeeLe,
      );
  Relance copyWithCompanion(RelancesCompanion data) {
    return Relance(
      id: data.id.present ? data.id.value : this.id,
      boutiqueId:
          data.boutiqueId.present ? data.boutiqueId.value : this.boutiqueId,
      supprime: data.supprime.present ? data.supprime.value : this.supprime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      aEnvoyer: data.aEnvoyer.present ? data.aEnvoyer.value : this.aEnvoyer,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      envoyeeLe: data.envoyeeLe.present ? data.envoyeeLe.value : this.envoyeeLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Relance(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('clienteId: $clienteId, ')
          ..write('envoyeeLe: $envoyeeLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, boutiqueId, supprime, createdAt,
      updatedAt, aEnvoyer, clienteId, envoyeeLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Relance &&
          other.id == this.id &&
          other.boutiqueId == this.boutiqueId &&
          other.supprime == this.supprime &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.aEnvoyer == this.aEnvoyer &&
          other.clienteId == this.clienteId &&
          other.envoyeeLe == this.envoyeeLe);
}

class RelancesCompanion extends UpdateCompanion<Relance> {
  final Value<String> id;
  final Value<String> boutiqueId;
  final Value<bool> supprime;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> aEnvoyer;
  final Value<String> clienteId;
  final Value<DateTime> envoyeeLe;
  final Value<int> rowid;
  const RelancesCompanion({
    this.id = const Value.absent(),
    this.boutiqueId = const Value.absent(),
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.envoyeeLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RelancesCompanion.insert({
    this.id = const Value.absent(),
    required String boutiqueId,
    this.supprime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.aEnvoyer = const Value.absent(),
    required String clienteId,
    this.envoyeeLe = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : boutiqueId = Value(boutiqueId),
        clienteId = Value(clienteId);
  static Insertable<Relance> custom({
    Expression<String>? id,
    Expression<String>? boutiqueId,
    Expression<bool>? supprime,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? aEnvoyer,
    Expression<String>? clienteId,
    Expression<DateTime>? envoyeeLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boutiqueId != null) 'boutique_id': boutiqueId,
      if (supprime != null) 'supprime': supprime,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (aEnvoyer != null) 'a_envoyer': aEnvoyer,
      if (clienteId != null) 'cliente_id': clienteId,
      if (envoyeeLe != null) 'envoyee_le': envoyeeLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RelancesCompanion copyWith(
      {Value<String>? id,
      Value<String>? boutiqueId,
      Value<bool>? supprime,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<bool>? aEnvoyer,
      Value<String>? clienteId,
      Value<DateTime>? envoyeeLe,
      Value<int>? rowid}) {
    return RelancesCompanion(
      id: id ?? this.id,
      boutiqueId: boutiqueId ?? this.boutiqueId,
      supprime: supprime ?? this.supprime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      aEnvoyer: aEnvoyer ?? this.aEnvoyer,
      clienteId: clienteId ?? this.clienteId,
      envoyeeLe: envoyeeLe ?? this.envoyeeLe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (boutiqueId.present) {
      map['boutique_id'] = Variable<String>(boutiqueId.value);
    }
    if (supprime.present) {
      map['supprime'] = Variable<bool>(supprime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (aEnvoyer.present) {
      map['a_envoyer'] = Variable<bool>(aEnvoyer.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (envoyeeLe.present) {
      map['envoyee_le'] = Variable<DateTime>(envoyeeLe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelancesCompanion(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('supprime: $supprime, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('aEnvoyer: $aEnvoyer, ')
          ..write('clienteId: $clienteId, ')
          ..write('envoyeeLe: $envoyeeLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EtatsSynchroTable extends EtatsSynchro
    with TableInfo<$EtatsSynchroTable, EtatsSynchroData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EtatsSynchroTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nomTableMeta =
      const VerificationMeta('nomTable');
  @override
  late final GeneratedColumn<String> nomTable = GeneratedColumn<String>(
      'nom_table', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dernierRecuMeta =
      const VerificationMeta('dernierRecu');
  @override
  late final GeneratedColumn<DateTime> dernierRecu = GeneratedColumn<DateTime>(
      'dernier_recu', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [nomTable, dernierRecu];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'etats_synchro';
  @override
  VerificationContext validateIntegrity(Insertable<EtatsSynchroData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('nom_table')) {
      context.handle(_nomTableMeta,
          nomTable.isAcceptableOrUnknown(data['nom_table']!, _nomTableMeta));
    } else if (isInserting) {
      context.missing(_nomTableMeta);
    }
    if (data.containsKey('dernier_recu')) {
      context.handle(
          _dernierRecuMeta,
          dernierRecu.isAcceptableOrUnknown(
              data['dernier_recu']!, _dernierRecuMeta));
    } else if (isInserting) {
      context.missing(_dernierRecuMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nomTable};
  @override
  EtatsSynchroData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EtatsSynchroData(
      nomTable: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom_table'])!,
      dernierRecu: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}dernier_recu'])!,
    );
  }

  @override
  $EtatsSynchroTable createAlias(String alias) {
    return $EtatsSynchroTable(attachedDatabase, alias);
  }
}

class EtatsSynchroData extends DataClass
    implements Insertable<EtatsSynchroData> {
  final String nomTable;
  final DateTime dernierRecu;
  const EtatsSynchroData({required this.nomTable, required this.dernierRecu});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['nom_table'] = Variable<String>(nomTable);
    map['dernier_recu'] = Variable<DateTime>(dernierRecu);
    return map;
  }

  EtatsSynchroCompanion toCompanion(bool nullToAbsent) {
    return EtatsSynchroCompanion(
      nomTable: Value(nomTable),
      dernierRecu: Value(dernierRecu),
    );
  }

  factory EtatsSynchroData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EtatsSynchroData(
      nomTable: serializer.fromJson<String>(json['nom_table']),
      dernierRecu: serializer.fromJson<DateTime>(json['dernier_recu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nom_table': serializer.toJson<String>(nomTable),
      'dernier_recu': serializer.toJson<DateTime>(dernierRecu),
    };
  }

  EtatsSynchroData copyWith({String? nomTable, DateTime? dernierRecu}) =>
      EtatsSynchroData(
        nomTable: nomTable ?? this.nomTable,
        dernierRecu: dernierRecu ?? this.dernierRecu,
      );
  EtatsSynchroData copyWithCompanion(EtatsSynchroCompanion data) {
    return EtatsSynchroData(
      nomTable: data.nomTable.present ? data.nomTable.value : this.nomTable,
      dernierRecu:
          data.dernierRecu.present ? data.dernierRecu.value : this.dernierRecu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EtatsSynchroData(')
          ..write('nomTable: $nomTable, ')
          ..write('dernierRecu: $dernierRecu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nomTable, dernierRecu);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EtatsSynchroData &&
          other.nomTable == this.nomTable &&
          other.dernierRecu == this.dernierRecu);
}

class EtatsSynchroCompanion extends UpdateCompanion<EtatsSynchroData> {
  final Value<String> nomTable;
  final Value<DateTime> dernierRecu;
  final Value<int> rowid;
  const EtatsSynchroCompanion({
    this.nomTable = const Value.absent(),
    this.dernierRecu = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EtatsSynchroCompanion.insert({
    required String nomTable,
    required DateTime dernierRecu,
    this.rowid = const Value.absent(),
  })  : nomTable = Value(nomTable),
        dernierRecu = Value(dernierRecu);
  static Insertable<EtatsSynchroData> custom({
    Expression<String>? nomTable,
    Expression<DateTime>? dernierRecu,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nomTable != null) 'nom_table': nomTable,
      if (dernierRecu != null) 'dernier_recu': dernierRecu,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EtatsSynchroCompanion copyWith(
      {Value<String>? nomTable,
      Value<DateTime>? dernierRecu,
      Value<int>? rowid}) {
    return EtatsSynchroCompanion(
      nomTable: nomTable ?? this.nomTable,
      dernierRecu: dernierRecu ?? this.dernierRecu,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nomTable.present) {
      map['nom_table'] = Variable<String>(nomTable.value);
    }
    if (dernierRecu.present) {
      map['dernier_recu'] = Variable<DateTime>(dernierRecu.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EtatsSynchroCompanion(')
          ..write('nomTable: $nomTable, ')
          ..write('dernierRecu: $dernierRecu, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseLocale extends GeneratedDatabase {
  _$BaseLocale(QueryExecutor e) : super(e);
  $BaseLocaleManager get managers => $BaseLocaleManager(this);
  late final $ProduitsTable produits = $ProduitsTable(this);
  late final $ClientesTable clientes = $ClientesTable(this);
  late final $CommandesTable commandes = $CommandesTable(this);
  late final $LignesCommandeTable lignesCommande = $LignesCommandeTable(this);
  late final $PaiementsTable paiements = $PaiementsTable(this);
  late final $RelancesTable relances = $RelancesTable(this);
  late final $EtatsSynchroTable etatsSynchro = $EtatsSynchroTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        produits,
        clientes,
        commandes,
        lignesCommande,
        paiements,
        relances,
        etatsSynchro
      ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ProduitsTableCreateCompanionBuilder = ProduitsCompanion Function({
  Value<String> id,
  required String boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  required String nom,
  Value<String?> description,
  required int prix,
  Value<String?> categorie,
  Value<String?> photoPath,
  Value<bool> disponible,
  Value<int> position,
  Value<int> rowid,
});
typedef $$ProduitsTableUpdateCompanionBuilder = ProduitsCompanion Function({
  Value<String> id,
  Value<String> boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  Value<String> nom,
  Value<String?> description,
  Value<int> prix,
  Value<String?> categorie,
  Value<String?> photoPath,
  Value<bool> disponible,
  Value<int> position,
  Value<int> rowid,
});

class $$ProduitsTableFilterComposer
    extends Composer<_$BaseLocale, $ProduitsTable> {
  $$ProduitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get prix => $composableBuilder(
      column: $table.prix, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categorie => $composableBuilder(
      column: $table.categorie, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photoPath => $composableBuilder(
      column: $table.photoPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get disponible => $composableBuilder(
      column: $table.disponible, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));
}

class $$ProduitsTableOrderingComposer
    extends Composer<_$BaseLocale, $ProduitsTable> {
  $$ProduitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get prix => $composableBuilder(
      column: $table.prix, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categorie => $composableBuilder(
      column: $table.categorie, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photoPath => $composableBuilder(
      column: $table.photoPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get disponible => $composableBuilder(
      column: $table.disponible, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));
}

class $$ProduitsTableAnnotationComposer
    extends Composer<_$BaseLocale, $ProduitsTable> {
  $$ProduitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => column);

  GeneratedColumn<bool> get supprime =>
      $composableBuilder(column: $table.supprime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get aEnvoyer =>
      $composableBuilder(column: $table.aEnvoyer, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<int> get prix =>
      $composableBuilder(column: $table.prix, builder: (column) => column);

  GeneratedColumn<String> get categorie =>
      $composableBuilder(column: $table.categorie, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<bool> get disponible => $composableBuilder(
      column: $table.disponible, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$ProduitsTableTableManager extends RootTableManager<
    _$BaseLocale,
    $ProduitsTable,
    Produit,
    $$ProduitsTableFilterComposer,
    $$ProduitsTableOrderingComposer,
    $$ProduitsTableAnnotationComposer,
    $$ProduitsTableCreateCompanionBuilder,
    $$ProduitsTableUpdateCompanionBuilder,
    (Produit, BaseReferences<_$BaseLocale, $ProduitsTable, Produit>),
    Produit,
    PrefetchHooks Function()> {
  $$ProduitsTableTableManager(_$BaseLocale db, $ProduitsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProduitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProduitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProduitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> boutiqueId = const Value.absent(),
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<int> prix = const Value.absent(),
            Value<String?> categorie = const Value.absent(),
            Value<String?> photoPath = const Value.absent(),
            Value<bool> disponible = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProduitsCompanion(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            nom: nom,
            description: description,
            prix: prix,
            categorie: categorie,
            photoPath: photoPath,
            disponible: disponible,
            position: position,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String boutiqueId,
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            required String nom,
            Value<String?> description = const Value.absent(),
            required int prix,
            Value<String?> categorie = const Value.absent(),
            Value<String?> photoPath = const Value.absent(),
            Value<bool> disponible = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProduitsCompanion.insert(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            nom: nom,
            description: description,
            prix: prix,
            categorie: categorie,
            photoPath: photoPath,
            disponible: disponible,
            position: position,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ProduitsTable, Produit>(table),
                    BaseReferences<_$BaseLocale, $ProduitsTable, Produit>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProduitsTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $ProduitsTable,
    Produit,
    $$ProduitsTableFilterComposer,
    $$ProduitsTableOrderingComposer,
    $$ProduitsTableAnnotationComposer,
    $$ProduitsTableCreateCompanionBuilder,
    $$ProduitsTableUpdateCompanionBuilder,
    (Produit, BaseReferences<_$BaseLocale, $ProduitsTable, Produit>),
    Produit,
    PrefetchHooks Function()>;
typedef $$ClientesTableCreateCompanionBuilder = ClientesCompanion Function({
  Value<String> id,
  required String boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  required String nom,
  Value<String?> telephone,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$ClientesTableUpdateCompanionBuilder = ClientesCompanion Function({
  Value<String> id,
  Value<String> boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  Value<String> nom,
  Value<String?> telephone,
  Value<String?> note,
  Value<int> rowid,
});

class $$ClientesTableFilterComposer
    extends Composer<_$BaseLocale, $ClientesTable> {
  $$ClientesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get telephone => $composableBuilder(
      column: $table.telephone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));
}

class $$ClientesTableOrderingComposer
    extends Composer<_$BaseLocale, $ClientesTable> {
  $$ClientesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get telephone => $composableBuilder(
      column: $table.telephone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));
}

class $$ClientesTableAnnotationComposer
    extends Composer<_$BaseLocale, $ClientesTable> {
  $$ClientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => column);

  GeneratedColumn<bool> get supprime =>
      $composableBuilder(column: $table.supprime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get aEnvoyer =>
      $composableBuilder(column: $table.aEnvoyer, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$ClientesTableTableManager extends RootTableManager<
    _$BaseLocale,
    $ClientesTable,
    Cliente,
    $$ClientesTableFilterComposer,
    $$ClientesTableOrderingComposer,
    $$ClientesTableAnnotationComposer,
    $$ClientesTableCreateCompanionBuilder,
    $$ClientesTableUpdateCompanionBuilder,
    (Cliente, BaseReferences<_$BaseLocale, $ClientesTable, Cliente>),
    Cliente,
    PrefetchHooks Function()> {
  $$ClientesTableTableManager(_$BaseLocale db, $ClientesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> boutiqueId = const Value.absent(),
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<String?> telephone = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClientesCompanion(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            nom: nom,
            telephone: telephone,
            note: note,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String boutiqueId,
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            required String nom,
            Value<String?> telephone = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClientesCompanion.insert(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            nom: nom,
            telephone: telephone,
            note: note,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ClientesTable, Cliente>(table),
                    BaseReferences<_$BaseLocale, $ClientesTable, Cliente>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ClientesTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $ClientesTable,
    Cliente,
    $$ClientesTableFilterComposer,
    $$ClientesTableOrderingComposer,
    $$ClientesTableAnnotationComposer,
    $$ClientesTableCreateCompanionBuilder,
    $$ClientesTableUpdateCompanionBuilder,
    (Cliente, BaseReferences<_$BaseLocale, $ClientesTable, Cliente>),
    Cliente,
    PrefetchHooks Function()>;
typedef $$CommandesTableCreateCompanionBuilder = CommandesCompanion Function({
  Value<String> id,
  required String boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  Value<String?> clienteId,
  Value<String> statut,
  Value<String> remise,
  Value<String?> adresse,
  Value<int> total,
  Value<String?> numero,
  Value<String?> note,
  Value<int> fraisLivraison,
  Value<String> paiementPrevu,
  Value<int> rowid,
});
typedef $$CommandesTableUpdateCompanionBuilder = CommandesCompanion Function({
  Value<String> id,
  Value<String> boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  Value<String?> clienteId,
  Value<String> statut,
  Value<String> remise,
  Value<String?> adresse,
  Value<int> total,
  Value<String?> numero,
  Value<String?> note,
  Value<int> fraisLivraison,
  Value<String> paiementPrevu,
  Value<int> rowid,
});

class $$CommandesTableFilterComposer
    extends Composer<_$BaseLocale, $CommandesTable> {
  $$CommandesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clienteId => $composableBuilder(
      column: $table.clienteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get statut => $composableBuilder(
      column: $table.statut, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remise => $composableBuilder(
      column: $table.remise, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get adresse => $composableBuilder(
      column: $table.adresse, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get total => $composableBuilder(
      column: $table.total, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get numero => $composableBuilder(
      column: $table.numero, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fraisLivraison => $composableBuilder(
      column: $table.fraisLivraison,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paiementPrevu => $composableBuilder(
      column: $table.paiementPrevu, builder: (column) => ColumnFilters(column));
}

class $$CommandesTableOrderingComposer
    extends Composer<_$BaseLocale, $CommandesTable> {
  $$CommandesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clienteId => $composableBuilder(
      column: $table.clienteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get statut => $composableBuilder(
      column: $table.statut, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remise => $composableBuilder(
      column: $table.remise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get adresse => $composableBuilder(
      column: $table.adresse, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get total => $composableBuilder(
      column: $table.total, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get numero => $composableBuilder(
      column: $table.numero, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fraisLivraison => $composableBuilder(
      column: $table.fraisLivraison,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paiementPrevu => $composableBuilder(
      column: $table.paiementPrevu,
      builder: (column) => ColumnOrderings(column));
}

class $$CommandesTableAnnotationComposer
    extends Composer<_$BaseLocale, $CommandesTable> {
  $$CommandesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => column);

  GeneratedColumn<bool> get supprime =>
      $composableBuilder(column: $table.supprime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get aEnvoyer =>
      $composableBuilder(column: $table.aEnvoyer, builder: (column) => column);

  GeneratedColumn<String> get clienteId =>
      $composableBuilder(column: $table.clienteId, builder: (column) => column);

  GeneratedColumn<String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  GeneratedColumn<String> get remise =>
      $composableBuilder(column: $table.remise, builder: (column) => column);

  GeneratedColumn<String> get adresse =>
      $composableBuilder(column: $table.adresse, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get fraisLivraison => $composableBuilder(
      column: $table.fraisLivraison, builder: (column) => column);

  GeneratedColumn<String> get paiementPrevu => $composableBuilder(
      column: $table.paiementPrevu, builder: (column) => column);
}

class $$CommandesTableTableManager extends RootTableManager<
    _$BaseLocale,
    $CommandesTable,
    Commande,
    $$CommandesTableFilterComposer,
    $$CommandesTableOrderingComposer,
    $$CommandesTableAnnotationComposer,
    $$CommandesTableCreateCompanionBuilder,
    $$CommandesTableUpdateCompanionBuilder,
    (Commande, BaseReferences<_$BaseLocale, $CommandesTable, Commande>),
    Commande,
    PrefetchHooks Function()> {
  $$CommandesTableTableManager(_$BaseLocale db, $CommandesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommandesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommandesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommandesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> boutiqueId = const Value.absent(),
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            Value<String?> clienteId = const Value.absent(),
            Value<String> statut = const Value.absent(),
            Value<String> remise = const Value.absent(),
            Value<String?> adresse = const Value.absent(),
            Value<int> total = const Value.absent(),
            Value<String?> numero = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> fraisLivraison = const Value.absent(),
            Value<String> paiementPrevu = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CommandesCompanion(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            clienteId: clienteId,
            statut: statut,
            remise: remise,
            adresse: adresse,
            total: total,
            numero: numero,
            note: note,
            fraisLivraison: fraisLivraison,
            paiementPrevu: paiementPrevu,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String boutiqueId,
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            Value<String?> clienteId = const Value.absent(),
            Value<String> statut = const Value.absent(),
            Value<String> remise = const Value.absent(),
            Value<String?> adresse = const Value.absent(),
            Value<int> total = const Value.absent(),
            Value<String?> numero = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> fraisLivraison = const Value.absent(),
            Value<String> paiementPrevu = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CommandesCompanion.insert(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            clienteId: clienteId,
            statut: statut,
            remise: remise,
            adresse: adresse,
            total: total,
            numero: numero,
            note: note,
            fraisLivraison: fraisLivraison,
            paiementPrevu: paiementPrevu,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CommandesTable, Commande>(table),
                    BaseReferences<_$BaseLocale, $CommandesTable, Commande>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CommandesTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $CommandesTable,
    Commande,
    $$CommandesTableFilterComposer,
    $$CommandesTableOrderingComposer,
    $$CommandesTableAnnotationComposer,
    $$CommandesTableCreateCompanionBuilder,
    $$CommandesTableUpdateCompanionBuilder,
    (Commande, BaseReferences<_$BaseLocale, $CommandesTable, Commande>),
    Commande,
    PrefetchHooks Function()>;
typedef $$LignesCommandeTableCreateCompanionBuilder = LignesCommandeCompanion
    Function({
  Value<String> id,
  required String boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  required String commandeId,
  Value<String?> produitId,
  required String nomProduit,
  required int quantite,
  required int prixUnitaire,
  Value<int> rowid,
});
typedef $$LignesCommandeTableUpdateCompanionBuilder = LignesCommandeCompanion
    Function({
  Value<String> id,
  Value<String> boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  Value<String> commandeId,
  Value<String?> produitId,
  Value<String> nomProduit,
  Value<int> quantite,
  Value<int> prixUnitaire,
  Value<int> rowid,
});

class $$LignesCommandeTableFilterComposer
    extends Composer<_$BaseLocale, $LignesCommandeTable> {
  $$LignesCommandeTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get commandeId => $composableBuilder(
      column: $table.commandeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get produitId => $composableBuilder(
      column: $table.produitId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nomProduit => $composableBuilder(
      column: $table.nomProduit, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantite => $composableBuilder(
      column: $table.quantite, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get prixUnitaire => $composableBuilder(
      column: $table.prixUnitaire, builder: (column) => ColumnFilters(column));
}

class $$LignesCommandeTableOrderingComposer
    extends Composer<_$BaseLocale, $LignesCommandeTable> {
  $$LignesCommandeTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get commandeId => $composableBuilder(
      column: $table.commandeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get produitId => $composableBuilder(
      column: $table.produitId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nomProduit => $composableBuilder(
      column: $table.nomProduit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantite => $composableBuilder(
      column: $table.quantite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get prixUnitaire => $composableBuilder(
      column: $table.prixUnitaire,
      builder: (column) => ColumnOrderings(column));
}

class $$LignesCommandeTableAnnotationComposer
    extends Composer<_$BaseLocale, $LignesCommandeTable> {
  $$LignesCommandeTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => column);

  GeneratedColumn<bool> get supprime =>
      $composableBuilder(column: $table.supprime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get aEnvoyer =>
      $composableBuilder(column: $table.aEnvoyer, builder: (column) => column);

  GeneratedColumn<String> get commandeId => $composableBuilder(
      column: $table.commandeId, builder: (column) => column);

  GeneratedColumn<String> get produitId =>
      $composableBuilder(column: $table.produitId, builder: (column) => column);

  GeneratedColumn<String> get nomProduit => $composableBuilder(
      column: $table.nomProduit, builder: (column) => column);

  GeneratedColumn<int> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<int> get prixUnitaire => $composableBuilder(
      column: $table.prixUnitaire, builder: (column) => column);
}

class $$LignesCommandeTableTableManager extends RootTableManager<
    _$BaseLocale,
    $LignesCommandeTable,
    LignesCommandeData,
    $$LignesCommandeTableFilterComposer,
    $$LignesCommandeTableOrderingComposer,
    $$LignesCommandeTableAnnotationComposer,
    $$LignesCommandeTableCreateCompanionBuilder,
    $$LignesCommandeTableUpdateCompanionBuilder,
    (
      LignesCommandeData,
      BaseReferences<_$BaseLocale, $LignesCommandeTable, LignesCommandeData>
    ),
    LignesCommandeData,
    PrefetchHooks Function()> {
  $$LignesCommandeTableTableManager(_$BaseLocale db, $LignesCommandeTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LignesCommandeTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LignesCommandeTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LignesCommandeTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> boutiqueId = const Value.absent(),
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            Value<String> commandeId = const Value.absent(),
            Value<String?> produitId = const Value.absent(),
            Value<String> nomProduit = const Value.absent(),
            Value<int> quantite = const Value.absent(),
            Value<int> prixUnitaire = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LignesCommandeCompanion(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            commandeId: commandeId,
            produitId: produitId,
            nomProduit: nomProduit,
            quantite: quantite,
            prixUnitaire: prixUnitaire,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String boutiqueId,
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            required String commandeId,
            Value<String?> produitId = const Value.absent(),
            required String nomProduit,
            required int quantite,
            required int prixUnitaire,
            Value<int> rowid = const Value.absent(),
          }) =>
              LignesCommandeCompanion.insert(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            commandeId: commandeId,
            produitId: produitId,
            nomProduit: nomProduit,
            quantite: quantite,
            prixUnitaire: prixUnitaire,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LignesCommandeTable, LignesCommandeData>(
                        table),
                    BaseReferences<_$BaseLocale, $LignesCommandeTable,
                        LignesCommandeData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LignesCommandeTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $LignesCommandeTable,
    LignesCommandeData,
    $$LignesCommandeTableFilterComposer,
    $$LignesCommandeTableOrderingComposer,
    $$LignesCommandeTableAnnotationComposer,
    $$LignesCommandeTableCreateCompanionBuilder,
    $$LignesCommandeTableUpdateCompanionBuilder,
    (
      LignesCommandeData,
      BaseReferences<_$BaseLocale, $LignesCommandeTable, LignesCommandeData>
    ),
    LignesCommandeData,
    PrefetchHooks Function()>;
typedef $$PaiementsTableCreateCompanionBuilder = PaiementsCompanion Function({
  Value<String> id,
  required String boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  Value<String?> commandeId,
  Value<String?> clienteId,
  required int montant,
  required String moyen,
  Value<DateTime> payeLe,
  Value<int> rowid,
});
typedef $$PaiementsTableUpdateCompanionBuilder = PaiementsCompanion Function({
  Value<String> id,
  Value<String> boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  Value<String?> commandeId,
  Value<String?> clienteId,
  Value<int> montant,
  Value<String> moyen,
  Value<DateTime> payeLe,
  Value<int> rowid,
});

class $$PaiementsTableFilterComposer
    extends Composer<_$BaseLocale, $PaiementsTable> {
  $$PaiementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get commandeId => $composableBuilder(
      column: $table.commandeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clienteId => $composableBuilder(
      column: $table.clienteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get montant => $composableBuilder(
      column: $table.montant, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get moyen => $composableBuilder(
      column: $table.moyen, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get payeLe => $composableBuilder(
      column: $table.payeLe, builder: (column) => ColumnFilters(column));
}

class $$PaiementsTableOrderingComposer
    extends Composer<_$BaseLocale, $PaiementsTable> {
  $$PaiementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get commandeId => $composableBuilder(
      column: $table.commandeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clienteId => $composableBuilder(
      column: $table.clienteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get montant => $composableBuilder(
      column: $table.montant, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get moyen => $composableBuilder(
      column: $table.moyen, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get payeLe => $composableBuilder(
      column: $table.payeLe, builder: (column) => ColumnOrderings(column));
}

class $$PaiementsTableAnnotationComposer
    extends Composer<_$BaseLocale, $PaiementsTable> {
  $$PaiementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => column);

  GeneratedColumn<bool> get supprime =>
      $composableBuilder(column: $table.supprime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get aEnvoyer =>
      $composableBuilder(column: $table.aEnvoyer, builder: (column) => column);

  GeneratedColumn<String> get commandeId => $composableBuilder(
      column: $table.commandeId, builder: (column) => column);

  GeneratedColumn<String> get clienteId =>
      $composableBuilder(column: $table.clienteId, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<String> get moyen =>
      $composableBuilder(column: $table.moyen, builder: (column) => column);

  GeneratedColumn<DateTime> get payeLe =>
      $composableBuilder(column: $table.payeLe, builder: (column) => column);
}

class $$PaiementsTableTableManager extends RootTableManager<
    _$BaseLocale,
    $PaiementsTable,
    Paiement,
    $$PaiementsTableFilterComposer,
    $$PaiementsTableOrderingComposer,
    $$PaiementsTableAnnotationComposer,
    $$PaiementsTableCreateCompanionBuilder,
    $$PaiementsTableUpdateCompanionBuilder,
    (Paiement, BaseReferences<_$BaseLocale, $PaiementsTable, Paiement>),
    Paiement,
    PrefetchHooks Function()> {
  $$PaiementsTableTableManager(_$BaseLocale db, $PaiementsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaiementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaiementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaiementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> boutiqueId = const Value.absent(),
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            Value<String?> commandeId = const Value.absent(),
            Value<String?> clienteId = const Value.absent(),
            Value<int> montant = const Value.absent(),
            Value<String> moyen = const Value.absent(),
            Value<DateTime> payeLe = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PaiementsCompanion(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            commandeId: commandeId,
            clienteId: clienteId,
            montant: montant,
            moyen: moyen,
            payeLe: payeLe,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String boutiqueId,
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            Value<String?> commandeId = const Value.absent(),
            Value<String?> clienteId = const Value.absent(),
            required int montant,
            required String moyen,
            Value<DateTime> payeLe = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PaiementsCompanion.insert(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            commandeId: commandeId,
            clienteId: clienteId,
            montant: montant,
            moyen: moyen,
            payeLe: payeLe,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PaiementsTable, Paiement>(table),
                    BaseReferences<_$BaseLocale, $PaiementsTable, Paiement>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PaiementsTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $PaiementsTable,
    Paiement,
    $$PaiementsTableFilterComposer,
    $$PaiementsTableOrderingComposer,
    $$PaiementsTableAnnotationComposer,
    $$PaiementsTableCreateCompanionBuilder,
    $$PaiementsTableUpdateCompanionBuilder,
    (Paiement, BaseReferences<_$BaseLocale, $PaiementsTable, Paiement>),
    Paiement,
    PrefetchHooks Function()>;
typedef $$RelancesTableCreateCompanionBuilder = RelancesCompanion Function({
  Value<String> id,
  required String boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  required String clienteId,
  Value<DateTime> envoyeeLe,
  Value<int> rowid,
});
typedef $$RelancesTableUpdateCompanionBuilder = RelancesCompanion Function({
  Value<String> id,
  Value<String> boutiqueId,
  Value<bool> supprime,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> aEnvoyer,
  Value<String> clienteId,
  Value<DateTime> envoyeeLe,
  Value<int> rowid,
});

class $$RelancesTableFilterComposer
    extends Composer<_$BaseLocale, $RelancesTable> {
  $$RelancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clienteId => $composableBuilder(
      column: $table.clienteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get envoyeeLe => $composableBuilder(
      column: $table.envoyeeLe, builder: (column) => ColumnFilters(column));
}

class $$RelancesTableOrderingComposer
    extends Composer<_$BaseLocale, $RelancesTable> {
  $$RelancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get supprime => $composableBuilder(
      column: $table.supprime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get aEnvoyer => $composableBuilder(
      column: $table.aEnvoyer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clienteId => $composableBuilder(
      column: $table.clienteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get envoyeeLe => $composableBuilder(
      column: $table.envoyeeLe, builder: (column) => ColumnOrderings(column));
}

class $$RelancesTableAnnotationComposer
    extends Composer<_$BaseLocale, $RelancesTable> {
  $$RelancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => column);

  GeneratedColumn<bool> get supprime =>
      $composableBuilder(column: $table.supprime, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get aEnvoyer =>
      $composableBuilder(column: $table.aEnvoyer, builder: (column) => column);

  GeneratedColumn<String> get clienteId =>
      $composableBuilder(column: $table.clienteId, builder: (column) => column);

  GeneratedColumn<DateTime> get envoyeeLe =>
      $composableBuilder(column: $table.envoyeeLe, builder: (column) => column);
}

class $$RelancesTableTableManager extends RootTableManager<
    _$BaseLocale,
    $RelancesTable,
    Relance,
    $$RelancesTableFilterComposer,
    $$RelancesTableOrderingComposer,
    $$RelancesTableAnnotationComposer,
    $$RelancesTableCreateCompanionBuilder,
    $$RelancesTableUpdateCompanionBuilder,
    (Relance, BaseReferences<_$BaseLocale, $RelancesTable, Relance>),
    Relance,
    PrefetchHooks Function()> {
  $$RelancesTableTableManager(_$BaseLocale db, $RelancesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> boutiqueId = const Value.absent(),
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            Value<String> clienteId = const Value.absent(),
            Value<DateTime> envoyeeLe = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RelancesCompanion(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            clienteId: clienteId,
            envoyeeLe: envoyeeLe,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String boutiqueId,
            Value<bool> supprime = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> aEnvoyer = const Value.absent(),
            required String clienteId,
            Value<DateTime> envoyeeLe = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RelancesCompanion.insert(
            id: id,
            boutiqueId: boutiqueId,
            supprime: supprime,
            createdAt: createdAt,
            updatedAt: updatedAt,
            aEnvoyer: aEnvoyer,
            clienteId: clienteId,
            envoyeeLe: envoyeeLe,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$RelancesTable, Relance>(table),
                    BaseReferences<_$BaseLocale, $RelancesTable, Relance>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RelancesTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $RelancesTable,
    Relance,
    $$RelancesTableFilterComposer,
    $$RelancesTableOrderingComposer,
    $$RelancesTableAnnotationComposer,
    $$RelancesTableCreateCompanionBuilder,
    $$RelancesTableUpdateCompanionBuilder,
    (Relance, BaseReferences<_$BaseLocale, $RelancesTable, Relance>),
    Relance,
    PrefetchHooks Function()>;
typedef $$EtatsSynchroTableCreateCompanionBuilder = EtatsSynchroCompanion
    Function({
  required String nomTable,
  required DateTime dernierRecu,
  Value<int> rowid,
});
typedef $$EtatsSynchroTableUpdateCompanionBuilder = EtatsSynchroCompanion
    Function({
  Value<String> nomTable,
  Value<DateTime> dernierRecu,
  Value<int> rowid,
});

class $$EtatsSynchroTableFilterComposer
    extends Composer<_$BaseLocale, $EtatsSynchroTable> {
  $$EtatsSynchroTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nomTable => $composableBuilder(
      column: $table.nomTable, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dernierRecu => $composableBuilder(
      column: $table.dernierRecu, builder: (column) => ColumnFilters(column));
}

class $$EtatsSynchroTableOrderingComposer
    extends Composer<_$BaseLocale, $EtatsSynchroTable> {
  $$EtatsSynchroTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nomTable => $composableBuilder(
      column: $table.nomTable, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dernierRecu => $composableBuilder(
      column: $table.dernierRecu, builder: (column) => ColumnOrderings(column));
}

class $$EtatsSynchroTableAnnotationComposer
    extends Composer<_$BaseLocale, $EtatsSynchroTable> {
  $$EtatsSynchroTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nomTable =>
      $composableBuilder(column: $table.nomTable, builder: (column) => column);

  GeneratedColumn<DateTime> get dernierRecu => $composableBuilder(
      column: $table.dernierRecu, builder: (column) => column);
}

class $$EtatsSynchroTableTableManager extends RootTableManager<
    _$BaseLocale,
    $EtatsSynchroTable,
    EtatsSynchroData,
    $$EtatsSynchroTableFilterComposer,
    $$EtatsSynchroTableOrderingComposer,
    $$EtatsSynchroTableAnnotationComposer,
    $$EtatsSynchroTableCreateCompanionBuilder,
    $$EtatsSynchroTableUpdateCompanionBuilder,
    (
      EtatsSynchroData,
      BaseReferences<_$BaseLocale, $EtatsSynchroTable, EtatsSynchroData>
    ),
    EtatsSynchroData,
    PrefetchHooks Function()> {
  $$EtatsSynchroTableTableManager(_$BaseLocale db, $EtatsSynchroTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EtatsSynchroTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EtatsSynchroTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EtatsSynchroTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> nomTable = const Value.absent(),
            Value<DateTime> dernierRecu = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EtatsSynchroCompanion(
            nomTable: nomTable,
            dernierRecu: dernierRecu,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String nomTable,
            required DateTime dernierRecu,
            Value<int> rowid = const Value.absent(),
          }) =>
              EtatsSynchroCompanion.insert(
            nomTable: nomTable,
            dernierRecu: dernierRecu,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$EtatsSynchroTable, EtatsSynchroData>(table),
                    BaseReferences<_$BaseLocale, $EtatsSynchroTable,
                        EtatsSynchroData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$EtatsSynchroTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $EtatsSynchroTable,
    EtatsSynchroData,
    $$EtatsSynchroTableFilterComposer,
    $$EtatsSynchroTableOrderingComposer,
    $$EtatsSynchroTableAnnotationComposer,
    $$EtatsSynchroTableCreateCompanionBuilder,
    $$EtatsSynchroTableUpdateCompanionBuilder,
    (
      EtatsSynchroData,
      BaseReferences<_$BaseLocale, $EtatsSynchroTable, EtatsSynchroData>
    ),
    EtatsSynchroData,
    PrefetchHooks Function()>;

class $BaseLocaleManager {
  final _$BaseLocale _db;
  $BaseLocaleManager(this._db);
  $$ProduitsTableTableManager get produits =>
      $$ProduitsTableTableManager(_db, _db.produits);
  $$ClientesTableTableManager get clientes =>
      $$ClientesTableTableManager(_db, _db.clientes);
  $$CommandesTableTableManager get commandes =>
      $$CommandesTableTableManager(_db, _db.commandes);
  $$LignesCommandeTableTableManager get lignesCommande =>
      $$LignesCommandeTableTableManager(_db, _db.lignesCommande);
  $$PaiementsTableTableManager get paiements =>
      $$PaiementsTableTableManager(_db, _db.paiements);
  $$RelancesTableTableManager get relances =>
      $$RelancesTableTableManager(_db, _db.relances);
  $$EtatsSynchroTableTableManager get etatsSynchro =>
      $$EtatsSynchroTableTableManager(_db, _db.etatsSynchro);
}
