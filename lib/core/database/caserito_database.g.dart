// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caserito_database.dart';

// ignore_for_file: type=lint
class $ProductTypesTable extends ProductTypes
    with TableInfo<$ProductTypesTable, ProductTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artMeta = const VerificationMeta('art');
  @override
  late final GeneratedColumn<String> art = GeneratedColumn<String>(
    'art',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fictitiousMeta = const VerificationMeta(
    'fictitious',
  );
  @override
  late final GeneratedColumn<bool> fictitious = GeneratedColumn<bool>(
    'fictitious',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fictitious" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _expiryKindMeta = const VerificationMeta(
    'expiryKind',
  );
  @override
  late final GeneratedColumn<String> expiryKind = GeneratedColumn<String>(
    'expiry_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shelfLifeDaysMeta = const VerificationMeta(
    'shelfLifeDays',
  );
  @override
  late final GeneratedColumn<int> shelfLifeDays = GeneratedColumn<int>(
    'shelf_life_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alertDaysMeta = const VerificationMeta(
    'alertDays',
  );
  @override
  late final GeneratedColumn<int> alertDays = GeneratedColumn<int>(
    'alert_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    art,
    imagePath,
    fictitious,
    position,
    expiryKind,
    shelfLifeDays,
    alertDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('art')) {
      context.handle(
        _artMeta,
        art.isAcceptableOrUnknown(data['art']!, _artMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('fictitious')) {
      context.handle(
        _fictitiousMeta,
        fictitious.isAcceptableOrUnknown(data['fictitious']!, _fictitiousMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('expiry_kind')) {
      context.handle(
        _expiryKindMeta,
        expiryKind.isAcceptableOrUnknown(data['expiry_kind']!, _expiryKindMeta),
      );
    }
    if (data.containsKey('shelf_life_days')) {
      context.handle(
        _shelfLifeDaysMeta,
        shelfLifeDays.isAcceptableOrUnknown(
          data['shelf_life_days']!,
          _shelfLifeDaysMeta,
        ),
      );
    }
    if (data.containsKey('alert_days')) {
      context.handle(
        _alertDaysMeta,
        alertDays.isAcceptableOrUnknown(data['alert_days']!, _alertDaysMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductTypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      art: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}art'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      fictitious: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fictitious'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      expiryKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_kind'],
      ),
      shelfLifeDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shelf_life_days'],
      ),
      alertDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alert_days'],
      ),
    );
  }

  @override
  $ProductTypesTable createAlias(String alias) {
    return $ProductTypesTable(attachedDatabase, alias);
  }
}

class ProductTypeRow extends DataClass implements Insertable<ProductTypeRow> {
  final String id;
  final String name;
  final String category;
  final String? art;
  final String? imagePath;
  final bool fictitious;
  final int position;

  /// Cómo vence: none, package o fresh (versión 2 de la base).
  final String? expiryKind;

  /// Fresco: días que dura desde la compra.
  final int? shelfLifeDays;

  /// Días antes del vencimiento para avisar.
  final int? alertDays;
  const ProductTypeRow({
    required this.id,
    required this.name,
    required this.category,
    this.art,
    this.imagePath,
    required this.fictitious,
    required this.position,
    this.expiryKind,
    this.shelfLifeDays,
    this.alertDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || art != null) {
      map['art'] = Variable<String>(art);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['fictitious'] = Variable<bool>(fictitious);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || expiryKind != null) {
      map['expiry_kind'] = Variable<String>(expiryKind);
    }
    if (!nullToAbsent || shelfLifeDays != null) {
      map['shelf_life_days'] = Variable<int>(shelfLifeDays);
    }
    if (!nullToAbsent || alertDays != null) {
      map['alert_days'] = Variable<int>(alertDays);
    }
    return map;
  }

  ProductTypesCompanion toCompanion(bool nullToAbsent) {
    return ProductTypesCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      art: art == null && nullToAbsent ? const Value.absent() : Value(art),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      fictitious: Value(fictitious),
      position: Value(position),
      expiryKind: expiryKind == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryKind),
      shelfLifeDays: shelfLifeDays == null && nullToAbsent
          ? const Value.absent()
          : Value(shelfLifeDays),
      alertDays: alertDays == null && nullToAbsent
          ? const Value.absent()
          : Value(alertDays),
    );
  }

  factory ProductTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductTypeRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      art: serializer.fromJson<String?>(json['art']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      fictitious: serializer.fromJson<bool>(json['fictitious']),
      position: serializer.fromJson<int>(json['position']),
      expiryKind: serializer.fromJson<String?>(json['expiryKind']),
      shelfLifeDays: serializer.fromJson<int?>(json['shelfLifeDays']),
      alertDays: serializer.fromJson<int?>(json['alertDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'art': serializer.toJson<String?>(art),
      'imagePath': serializer.toJson<String?>(imagePath),
      'fictitious': serializer.toJson<bool>(fictitious),
      'position': serializer.toJson<int>(position),
      'expiryKind': serializer.toJson<String?>(expiryKind),
      'shelfLifeDays': serializer.toJson<int?>(shelfLifeDays),
      'alertDays': serializer.toJson<int?>(alertDays),
    };
  }

  ProductTypeRow copyWith({
    String? id,
    String? name,
    String? category,
    Value<String?> art = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    bool? fictitious,
    int? position,
    Value<String?> expiryKind = const Value.absent(),
    Value<int?> shelfLifeDays = const Value.absent(),
    Value<int?> alertDays = const Value.absent(),
  }) => ProductTypeRow(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    art: art.present ? art.value : this.art,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    fictitious: fictitious ?? this.fictitious,
    position: position ?? this.position,
    expiryKind: expiryKind.present ? expiryKind.value : this.expiryKind,
    shelfLifeDays: shelfLifeDays.present
        ? shelfLifeDays.value
        : this.shelfLifeDays,
    alertDays: alertDays.present ? alertDays.value : this.alertDays,
  );
  ProductTypeRow copyWithCompanion(ProductTypesCompanion data) {
    return ProductTypeRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      art: data.art.present ? data.art.value : this.art,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      fictitious: data.fictitious.present
          ? data.fictitious.value
          : this.fictitious,
      position: data.position.present ? data.position.value : this.position,
      expiryKind: data.expiryKind.present
          ? data.expiryKind.value
          : this.expiryKind,
      shelfLifeDays: data.shelfLifeDays.present
          ? data.shelfLifeDays.value
          : this.shelfLifeDays,
      alertDays: data.alertDays.present ? data.alertDays.value : this.alertDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductTypeRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('art: $art, ')
          ..write('imagePath: $imagePath, ')
          ..write('fictitious: $fictitious, ')
          ..write('position: $position, ')
          ..write('expiryKind: $expiryKind, ')
          ..write('shelfLifeDays: $shelfLifeDays, ')
          ..write('alertDays: $alertDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    art,
    imagePath,
    fictitious,
    position,
    expiryKind,
    shelfLifeDays,
    alertDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductTypeRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.art == this.art &&
          other.imagePath == this.imagePath &&
          other.fictitious == this.fictitious &&
          other.position == this.position &&
          other.expiryKind == this.expiryKind &&
          other.shelfLifeDays == this.shelfLifeDays &&
          other.alertDays == this.alertDays);
}

class ProductTypesCompanion extends UpdateCompanion<ProductTypeRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> category;
  final Value<String?> art;
  final Value<String?> imagePath;
  final Value<bool> fictitious;
  final Value<int> position;
  final Value<String?> expiryKind;
  final Value<int?> shelfLifeDays;
  final Value<int?> alertDays;
  final Value<int> rowid;
  const ProductTypesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.art = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.fictitious = const Value.absent(),
    this.position = const Value.absent(),
    this.expiryKind = const Value.absent(),
    this.shelfLifeDays = const Value.absent(),
    this.alertDays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductTypesCompanion.insert({
    required String id,
    required String name,
    required String category,
    this.art = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.fictitious = const Value.absent(),
    this.position = const Value.absent(),
    this.expiryKind = const Value.absent(),
    this.shelfLifeDays = const Value.absent(),
    this.alertDays = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       category = Value(category);
  static Insertable<ProductTypeRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? art,
    Expression<String>? imagePath,
    Expression<bool>? fictitious,
    Expression<int>? position,
    Expression<String>? expiryKind,
    Expression<int>? shelfLifeDays,
    Expression<int>? alertDays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (art != null) 'art': art,
      if (imagePath != null) 'image_path': imagePath,
      if (fictitious != null) 'fictitious': fictitious,
      if (position != null) 'position': position,
      if (expiryKind != null) 'expiry_kind': expiryKind,
      if (shelfLifeDays != null) 'shelf_life_days': shelfLifeDays,
      if (alertDays != null) 'alert_days': alertDays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductTypesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? category,
    Value<String?>? art,
    Value<String?>? imagePath,
    Value<bool>? fictitious,
    Value<int>? position,
    Value<String?>? expiryKind,
    Value<int?>? shelfLifeDays,
    Value<int?>? alertDays,
    Value<int>? rowid,
  }) {
    return ProductTypesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      art: art ?? this.art,
      imagePath: imagePath ?? this.imagePath,
      fictitious: fictitious ?? this.fictitious,
      position: position ?? this.position,
      expiryKind: expiryKind ?? this.expiryKind,
      shelfLifeDays: shelfLifeDays ?? this.shelfLifeDays,
      alertDays: alertDays ?? this.alertDays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (art.present) {
      map['art'] = Variable<String>(art.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (fictitious.present) {
      map['fictitious'] = Variable<bool>(fictitious.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (expiryKind.present) {
      map['expiry_kind'] = Variable<String>(expiryKind.value);
    }
    if (shelfLifeDays.present) {
      map['shelf_life_days'] = Variable<int>(shelfLifeDays.value);
    }
    if (alertDays.present) {
      map['alert_days'] = Variable<int>(alertDays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductTypesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('art: $art, ')
          ..write('imagePath: $imagePath, ')
          ..write('fictitious: $fictitious, ')
          ..write('position: $position, ')
          ..write('expiryKind: $expiryKind, ')
          ..write('shelfLifeDays: $shelfLifeDays, ')
          ..write('alertDays: $alertDays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PresentationsTable extends Presentations
    with TableInfo<$PresentationsTable, PresentationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresentationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<String> typeId = GeneratedColumn<String>(
    'type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_types (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceCentsMeta = const VerificationMeta(
    'priceCents',
  );
  @override
  late final GeneratedColumn<int> priceCents = GeneratedColumn<int>(
    'price_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stockMeta = const VerificationMeta('stock');
  @override
  late final GeneratedColumn<double> stock = GeneratedColumn<double>(
    'stock',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minStockMeta = const VerificationMeta(
    'minStock',
  );
  @override
  late final GeneratedColumn<double> minStock = GeneratedColumn<double>(
    'min_stock',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nearestExpiryMeta = const VerificationMeta(
    'nearestExpiry',
  );
  @override
  late final GeneratedColumn<DateTime> nearestExpiry =
      GeneratedColumn<DateTime>(
        'nearest_expiry',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    typeId,
    label,
    unit,
    priceCents,
    stock,
    minStock,
    barcode,
    nearestExpiry,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presentations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PresentationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_typeIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('price_cents')) {
      context.handle(
        _priceCentsMeta,
        priceCents.isAcceptableOrUnknown(data['price_cents']!, _priceCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_priceCentsMeta);
    }
    if (data.containsKey('stock')) {
      context.handle(
        _stockMeta,
        stock.isAcceptableOrUnknown(data['stock']!, _stockMeta),
      );
    } else if (isInserting) {
      context.missing(_stockMeta);
    }
    if (data.containsKey('min_stock')) {
      context.handle(
        _minStockMeta,
        minStock.isAcceptableOrUnknown(data['min_stock']!, _minStockMeta),
      );
    } else if (isInserting) {
      context.missing(_minStockMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('nearest_expiry')) {
      context.handle(
        _nearestExpiryMeta,
        nearestExpiry.isAcceptableOrUnknown(
          data['nearest_expiry']!,
          _nearestExpiryMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PresentationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PresentationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      priceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_cents'],
      )!,
      stock: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stock'],
      )!,
      minStock: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_stock'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      nearestExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}nearest_expiry'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $PresentationsTable createAlias(String alias) {
    return $PresentationsTable(attachedDatabase, alias);
  }
}

class PresentationRow extends DataClass implements Insertable<PresentationRow> {
  final String id;
  final String typeId;
  final String label;
  final String unit;
  final int priceCents;
  final double stock;
  final double minStock;
  final String? barcode;
  final DateTime? nearestExpiry;
  final int position;
  const PresentationRow({
    required this.id,
    required this.typeId,
    required this.label,
    required this.unit,
    required this.priceCents,
    required this.stock,
    required this.minStock,
    this.barcode,
    this.nearestExpiry,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type_id'] = Variable<String>(typeId);
    map['label'] = Variable<String>(label);
    map['unit'] = Variable<String>(unit);
    map['price_cents'] = Variable<int>(priceCents);
    map['stock'] = Variable<double>(stock);
    map['min_stock'] = Variable<double>(minStock);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || nearestExpiry != null) {
      map['nearest_expiry'] = Variable<DateTime>(nearestExpiry);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  PresentationsCompanion toCompanion(bool nullToAbsent) {
    return PresentationsCompanion(
      id: Value(id),
      typeId: Value(typeId),
      label: Value(label),
      unit: Value(unit),
      priceCents: Value(priceCents),
      stock: Value(stock),
      minStock: Value(minStock),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      nearestExpiry: nearestExpiry == null && nullToAbsent
          ? const Value.absent()
          : Value(nearestExpiry),
      position: Value(position),
    );
  }

  factory PresentationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PresentationRow(
      id: serializer.fromJson<String>(json['id']),
      typeId: serializer.fromJson<String>(json['typeId']),
      label: serializer.fromJson<String>(json['label']),
      unit: serializer.fromJson<String>(json['unit']),
      priceCents: serializer.fromJson<int>(json['priceCents']),
      stock: serializer.fromJson<double>(json['stock']),
      minStock: serializer.fromJson<double>(json['minStock']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      nearestExpiry: serializer.fromJson<DateTime?>(json['nearestExpiry']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'typeId': serializer.toJson<String>(typeId),
      'label': serializer.toJson<String>(label),
      'unit': serializer.toJson<String>(unit),
      'priceCents': serializer.toJson<int>(priceCents),
      'stock': serializer.toJson<double>(stock),
      'minStock': serializer.toJson<double>(minStock),
      'barcode': serializer.toJson<String?>(barcode),
      'nearestExpiry': serializer.toJson<DateTime?>(nearestExpiry),
      'position': serializer.toJson<int>(position),
    };
  }

  PresentationRow copyWith({
    String? id,
    String? typeId,
    String? label,
    String? unit,
    int? priceCents,
    double? stock,
    double? minStock,
    Value<String?> barcode = const Value.absent(),
    Value<DateTime?> nearestExpiry = const Value.absent(),
    int? position,
  }) => PresentationRow(
    id: id ?? this.id,
    typeId: typeId ?? this.typeId,
    label: label ?? this.label,
    unit: unit ?? this.unit,
    priceCents: priceCents ?? this.priceCents,
    stock: stock ?? this.stock,
    minStock: minStock ?? this.minStock,
    barcode: barcode.present ? barcode.value : this.barcode,
    nearestExpiry: nearestExpiry.present
        ? nearestExpiry.value
        : this.nearestExpiry,
    position: position ?? this.position,
  );
  PresentationRow copyWithCompanion(PresentationsCompanion data) {
    return PresentationRow(
      id: data.id.present ? data.id.value : this.id,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
      label: data.label.present ? data.label.value : this.label,
      unit: data.unit.present ? data.unit.value : this.unit,
      priceCents: data.priceCents.present
          ? data.priceCents.value
          : this.priceCents,
      stock: data.stock.present ? data.stock.value : this.stock,
      minStock: data.minStock.present ? data.minStock.value : this.minStock,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      nearestExpiry: data.nearestExpiry.present
          ? data.nearestExpiry.value
          : this.nearestExpiry,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PresentationRow(')
          ..write('id: $id, ')
          ..write('typeId: $typeId, ')
          ..write('label: $label, ')
          ..write('unit: $unit, ')
          ..write('priceCents: $priceCents, ')
          ..write('stock: $stock, ')
          ..write('minStock: $minStock, ')
          ..write('barcode: $barcode, ')
          ..write('nearestExpiry: $nearestExpiry, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    typeId,
    label,
    unit,
    priceCents,
    stock,
    minStock,
    barcode,
    nearestExpiry,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PresentationRow &&
          other.id == this.id &&
          other.typeId == this.typeId &&
          other.label == this.label &&
          other.unit == this.unit &&
          other.priceCents == this.priceCents &&
          other.stock == this.stock &&
          other.minStock == this.minStock &&
          other.barcode == this.barcode &&
          other.nearestExpiry == this.nearestExpiry &&
          other.position == this.position);
}

class PresentationsCompanion extends UpdateCompanion<PresentationRow> {
  final Value<String> id;
  final Value<String> typeId;
  final Value<String> label;
  final Value<String> unit;
  final Value<int> priceCents;
  final Value<double> stock;
  final Value<double> minStock;
  final Value<String?> barcode;
  final Value<DateTime?> nearestExpiry;
  final Value<int> position;
  final Value<int> rowid;
  const PresentationsCompanion({
    this.id = const Value.absent(),
    this.typeId = const Value.absent(),
    this.label = const Value.absent(),
    this.unit = const Value.absent(),
    this.priceCents = const Value.absent(),
    this.stock = const Value.absent(),
    this.minStock = const Value.absent(),
    this.barcode = const Value.absent(),
    this.nearestExpiry = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PresentationsCompanion.insert({
    required String id,
    required String typeId,
    required String label,
    required String unit,
    required int priceCents,
    required double stock,
    required double minStock,
    this.barcode = const Value.absent(),
    this.nearestExpiry = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       typeId = Value(typeId),
       label = Value(label),
       unit = Value(unit),
       priceCents = Value(priceCents),
       stock = Value(stock),
       minStock = Value(minStock);
  static Insertable<PresentationRow> custom({
    Expression<String>? id,
    Expression<String>? typeId,
    Expression<String>? label,
    Expression<String>? unit,
    Expression<int>? priceCents,
    Expression<double>? stock,
    Expression<double>? minStock,
    Expression<String>? barcode,
    Expression<DateTime>? nearestExpiry,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (typeId != null) 'type_id': typeId,
      if (label != null) 'label': label,
      if (unit != null) 'unit': unit,
      if (priceCents != null) 'price_cents': priceCents,
      if (stock != null) 'stock': stock,
      if (minStock != null) 'min_stock': minStock,
      if (barcode != null) 'barcode': barcode,
      if (nearestExpiry != null) 'nearest_expiry': nearestExpiry,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PresentationsCompanion copyWith({
    Value<String>? id,
    Value<String>? typeId,
    Value<String>? label,
    Value<String>? unit,
    Value<int>? priceCents,
    Value<double>? stock,
    Value<double>? minStock,
    Value<String?>? barcode,
    Value<DateTime?>? nearestExpiry,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return PresentationsCompanion(
      id: id ?? this.id,
      typeId: typeId ?? this.typeId,
      label: label ?? this.label,
      unit: unit ?? this.unit,
      priceCents: priceCents ?? this.priceCents,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      barcode: barcode ?? this.barcode,
      nearestExpiry: nearestExpiry ?? this.nearestExpiry,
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
    if (typeId.present) {
      map['type_id'] = Variable<String>(typeId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (priceCents.present) {
      map['price_cents'] = Variable<int>(priceCents.value);
    }
    if (stock.present) {
      map['stock'] = Variable<double>(stock.value);
    }
    if (minStock.present) {
      map['min_stock'] = Variable<double>(minStock.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (nearestExpiry.present) {
      map['nearest_expiry'] = Variable<DateTime>(nearestExpiry.value);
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
    return (StringBuffer('PresentationsCompanion(')
          ..write('id: $id, ')
          ..write('typeId: $typeId, ')
          ..write('label: $label, ')
          ..write('unit: $unit, ')
          ..write('priceCents: $priceCents, ')
          ..write('stock: $stock, ')
          ..write('minStock: $minStock, ')
          ..write('barcode: $barcode, ')
          ..write('nearestExpiry: $nearestExpiry, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LotsTable extends Lots with TableInfo<$LotsTable, LotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentationIdMeta = const VerificationMeta(
    'presentationId',
  );
  @override
  late final GeneratedColumn<String> presentationId = GeneratedColumn<String>(
    'presentation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remainingMeta = const VerificationMeta(
    'remaining',
  );
  @override
  late final GeneratedColumn<double> remaining = GeneratedColumn<double>(
    'remaining',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCostCentsMeta = const VerificationMeta(
    'unitCostCents',
  );
  @override
  late final GeneratedColumn<int> unitCostCents = GeneratedColumn<int>(
    'unit_cost_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiryMeta = const VerificationMeta('expiry');
  @override
  late final GeneratedColumn<DateTime> expiry = GeneratedColumn<DateTime>(
    'expiry',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<String> purchaseId = GeneratedColumn<String>(
    'purchase_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toleranceMeta = const VerificationMeta(
    'tolerance',
  );
  @override
  late final GeneratedColumn<double> tolerance = GeneratedColumn<double>(
    'tolerance',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    presentationId,
    quantity,
    remaining,
    unitCostCents,
    receivedAt,
    expiry,
    purchaseId,
    tolerance,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lots';
  @override
  VerificationContext validateIntegrity(
    Insertable<LotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('presentation_id')) {
      context.handle(
        _presentationIdMeta,
        presentationId.isAcceptableOrUnknown(
          data['presentation_id']!,
          _presentationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presentationIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('remaining')) {
      context.handle(
        _remainingMeta,
        remaining.isAcceptableOrUnknown(data['remaining']!, _remainingMeta),
      );
    } else if (isInserting) {
      context.missing(_remainingMeta);
    }
    if (data.containsKey('unit_cost_cents')) {
      context.handle(
        _unitCostCentsMeta,
        unitCostCents.isAcceptableOrUnknown(
          data['unit_cost_cents']!,
          _unitCostCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitCostCentsMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('expiry')) {
      context.handle(
        _expiryMeta,
        expiry.isAcceptableOrUnknown(data['expiry']!, _expiryMeta),
      );
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    }
    if (data.containsKey('tolerance')) {
      context.handle(
        _toleranceMeta,
        tolerance.isAcceptableOrUnknown(data['tolerance']!, _toleranceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      presentationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentation_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      remaining: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}remaining'],
      )!,
      unitCostCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost_cents'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      expiry: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry'],
      ),
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_id'],
      ),
      tolerance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tolerance'],
      ),
    );
  }

  @override
  $LotsTable createAlias(String alias) {
    return $LotsTable(attachedDatabase, alias);
  }
}

class LotRow extends DataClass implements Insertable<LotRow> {
  final String id;
  final String presentationId;
  final double quantity;
  final double remaining;
  final int unitCostCents;
  final DateTime receivedAt;
  final DateTime? expiry;
  final String? purchaseId;

  /// Saco o bulto de peso aproximado: cuánto puede traer de más o de menos
  /// (en la unidad de venta). Versión 3 de la base.
  final double? tolerance;
  const LotRow({
    required this.id,
    required this.presentationId,
    required this.quantity,
    required this.remaining,
    required this.unitCostCents,
    required this.receivedAt,
    this.expiry,
    this.purchaseId,
    this.tolerance,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['presentation_id'] = Variable<String>(presentationId);
    map['quantity'] = Variable<double>(quantity);
    map['remaining'] = Variable<double>(remaining);
    map['unit_cost_cents'] = Variable<int>(unitCostCents);
    map['received_at'] = Variable<DateTime>(receivedAt);
    if (!nullToAbsent || expiry != null) {
      map['expiry'] = Variable<DateTime>(expiry);
    }
    if (!nullToAbsent || purchaseId != null) {
      map['purchase_id'] = Variable<String>(purchaseId);
    }
    if (!nullToAbsent || tolerance != null) {
      map['tolerance'] = Variable<double>(tolerance);
    }
    return map;
  }

  LotsCompanion toCompanion(bool nullToAbsent) {
    return LotsCompanion(
      id: Value(id),
      presentationId: Value(presentationId),
      quantity: Value(quantity),
      remaining: Value(remaining),
      unitCostCents: Value(unitCostCents),
      receivedAt: Value(receivedAt),
      expiry: expiry == null && nullToAbsent
          ? const Value.absent()
          : Value(expiry),
      purchaseId: purchaseId == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseId),
      tolerance: tolerance == null && nullToAbsent
          ? const Value.absent()
          : Value(tolerance),
    );
  }

  factory LotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LotRow(
      id: serializer.fromJson<String>(json['id']),
      presentationId: serializer.fromJson<String>(json['presentationId']),
      quantity: serializer.fromJson<double>(json['quantity']),
      remaining: serializer.fromJson<double>(json['remaining']),
      unitCostCents: serializer.fromJson<int>(json['unitCostCents']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      expiry: serializer.fromJson<DateTime?>(json['expiry']),
      purchaseId: serializer.fromJson<String?>(json['purchaseId']),
      tolerance: serializer.fromJson<double?>(json['tolerance']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'presentationId': serializer.toJson<String>(presentationId),
      'quantity': serializer.toJson<double>(quantity),
      'remaining': serializer.toJson<double>(remaining),
      'unitCostCents': serializer.toJson<int>(unitCostCents),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'expiry': serializer.toJson<DateTime?>(expiry),
      'purchaseId': serializer.toJson<String?>(purchaseId),
      'tolerance': serializer.toJson<double?>(tolerance),
    };
  }

  LotRow copyWith({
    String? id,
    String? presentationId,
    double? quantity,
    double? remaining,
    int? unitCostCents,
    DateTime? receivedAt,
    Value<DateTime?> expiry = const Value.absent(),
    Value<String?> purchaseId = const Value.absent(),
    Value<double?> tolerance = const Value.absent(),
  }) => LotRow(
    id: id ?? this.id,
    presentationId: presentationId ?? this.presentationId,
    quantity: quantity ?? this.quantity,
    remaining: remaining ?? this.remaining,
    unitCostCents: unitCostCents ?? this.unitCostCents,
    receivedAt: receivedAt ?? this.receivedAt,
    expiry: expiry.present ? expiry.value : this.expiry,
    purchaseId: purchaseId.present ? purchaseId.value : this.purchaseId,
    tolerance: tolerance.present ? tolerance.value : this.tolerance,
  );
  LotRow copyWithCompanion(LotsCompanion data) {
    return LotRow(
      id: data.id.present ? data.id.value : this.id,
      presentationId: data.presentationId.present
          ? data.presentationId.value
          : this.presentationId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      remaining: data.remaining.present ? data.remaining.value : this.remaining,
      unitCostCents: data.unitCostCents.present
          ? data.unitCostCents.value
          : this.unitCostCents,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      expiry: data.expiry.present ? data.expiry.value : this.expiry,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
      tolerance: data.tolerance.present ? data.tolerance.value : this.tolerance,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LotRow(')
          ..write('id: $id, ')
          ..write('presentationId: $presentationId, ')
          ..write('quantity: $quantity, ')
          ..write('remaining: $remaining, ')
          ..write('unitCostCents: $unitCostCents, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('expiry: $expiry, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('tolerance: $tolerance')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    presentationId,
    quantity,
    remaining,
    unitCostCents,
    receivedAt,
    expiry,
    purchaseId,
    tolerance,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LotRow &&
          other.id == this.id &&
          other.presentationId == this.presentationId &&
          other.quantity == this.quantity &&
          other.remaining == this.remaining &&
          other.unitCostCents == this.unitCostCents &&
          other.receivedAt == this.receivedAt &&
          other.expiry == this.expiry &&
          other.purchaseId == this.purchaseId &&
          other.tolerance == this.tolerance);
}

class LotsCompanion extends UpdateCompanion<LotRow> {
  final Value<String> id;
  final Value<String> presentationId;
  final Value<double> quantity;
  final Value<double> remaining;
  final Value<int> unitCostCents;
  final Value<DateTime> receivedAt;
  final Value<DateTime?> expiry;
  final Value<String?> purchaseId;
  final Value<double?> tolerance;
  final Value<int> rowid;
  const LotsCompanion({
    this.id = const Value.absent(),
    this.presentationId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.remaining = const Value.absent(),
    this.unitCostCents = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.expiry = const Value.absent(),
    this.purchaseId = const Value.absent(),
    this.tolerance = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LotsCompanion.insert({
    required String id,
    required String presentationId,
    required double quantity,
    required double remaining,
    required int unitCostCents,
    required DateTime receivedAt,
    this.expiry = const Value.absent(),
    this.purchaseId = const Value.absent(),
    this.tolerance = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       presentationId = Value(presentationId),
       quantity = Value(quantity),
       remaining = Value(remaining),
       unitCostCents = Value(unitCostCents),
       receivedAt = Value(receivedAt);
  static Insertable<LotRow> custom({
    Expression<String>? id,
    Expression<String>? presentationId,
    Expression<double>? quantity,
    Expression<double>? remaining,
    Expression<int>? unitCostCents,
    Expression<DateTime>? receivedAt,
    Expression<DateTime>? expiry,
    Expression<String>? purchaseId,
    Expression<double>? tolerance,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (presentationId != null) 'presentation_id': presentationId,
      if (quantity != null) 'quantity': quantity,
      if (remaining != null) 'remaining': remaining,
      if (unitCostCents != null) 'unit_cost_cents': unitCostCents,
      if (receivedAt != null) 'received_at': receivedAt,
      if (expiry != null) 'expiry': expiry,
      if (purchaseId != null) 'purchase_id': purchaseId,
      if (tolerance != null) 'tolerance': tolerance,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LotsCompanion copyWith({
    Value<String>? id,
    Value<String>? presentationId,
    Value<double>? quantity,
    Value<double>? remaining,
    Value<int>? unitCostCents,
    Value<DateTime>? receivedAt,
    Value<DateTime?>? expiry,
    Value<String?>? purchaseId,
    Value<double?>? tolerance,
    Value<int>? rowid,
  }) {
    return LotsCompanion(
      id: id ?? this.id,
      presentationId: presentationId ?? this.presentationId,
      quantity: quantity ?? this.quantity,
      remaining: remaining ?? this.remaining,
      unitCostCents: unitCostCents ?? this.unitCostCents,
      receivedAt: receivedAt ?? this.receivedAt,
      expiry: expiry ?? this.expiry,
      purchaseId: purchaseId ?? this.purchaseId,
      tolerance: tolerance ?? this.tolerance,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (presentationId.present) {
      map['presentation_id'] = Variable<String>(presentationId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (remaining.present) {
      map['remaining'] = Variable<double>(remaining.value);
    }
    if (unitCostCents.present) {
      map['unit_cost_cents'] = Variable<int>(unitCostCents.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (expiry.present) {
      map['expiry'] = Variable<DateTime>(expiry.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<String>(purchaseId.value);
    }
    if (tolerance.present) {
      map['tolerance'] = Variable<double>(tolerance.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LotsCompanion(')
          ..write('id: $id, ')
          ..write('presentationId: $presentationId, ')
          ..write('quantity: $quantity, ')
          ..write('remaining: $remaining, ')
          ..write('unitCostCents: $unitCostCents, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('expiry: $expiry, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('tolerance: $tolerance, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchasesTable extends Purchases
    with TableInfo<$PurchasesTable, PurchaseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierMeta = const VerificationMeta(
    'supplier',
  );
  @override
  late final GeneratedColumn<String> supplier = GeneratedColumn<String>(
    'supplier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, supplier];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('supplier')) {
      context.handle(
        _supplierMeta,
        supplier.isAcceptableOrUnknown(data['supplier']!, _supplierMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      supplier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier'],
      ),
    );
  }

  @override
  $PurchasesTable createAlias(String alias) {
    return $PurchasesTable(attachedDatabase, alias);
  }
}

class PurchaseRow extends DataClass implements Insertable<PurchaseRow> {
  final String id;
  final DateTime date;
  final String? supplier;
  const PurchaseRow({required this.id, required this.date, this.supplier});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || supplier != null) {
      map['supplier'] = Variable<String>(supplier);
    }
    return map;
  }

  PurchasesCompanion toCompanion(bool nullToAbsent) {
    return PurchasesCompanion(
      id: Value(id),
      date: Value(date),
      supplier: supplier == null && nullToAbsent
          ? const Value.absent()
          : Value(supplier),
    );
  }

  factory PurchaseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      supplier: serializer.fromJson<String?>(json['supplier']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'supplier': serializer.toJson<String?>(supplier),
    };
  }

  PurchaseRow copyWith({
    String? id,
    DateTime? date,
    Value<String?> supplier = const Value.absent(),
  }) => PurchaseRow(
    id: id ?? this.id,
    date: date ?? this.date,
    supplier: supplier.present ? supplier.value : this.supplier,
  );
  PurchaseRow copyWithCompanion(PurchasesCompanion data) {
    return PurchaseRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      supplier: data.supplier.present ? data.supplier.value : this.supplier,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('supplier: $supplier')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, supplier);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.supplier == this.supplier);
}

class PurchasesCompanion extends UpdateCompanion<PurchaseRow> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String?> supplier;
  final Value<int> rowid;
  const PurchasesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.supplier = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchasesCompanion.insert({
    required String id,
    required DateTime date,
    this.supplier = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date);
  static Insertable<PurchaseRow> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? supplier,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (supplier != null) 'supplier': supplier,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchasesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? date,
    Value<String?>? supplier,
    Value<int>? rowid,
  }) {
    return PurchasesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      supplier: supplier ?? this.supplier,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (supplier.present) {
      map['supplier'] = Variable<String>(supplier.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('supplier: $supplier, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchaseLinesTable extends PurchaseLines
    with TableInfo<$PurchaseLinesTable, PurchaseLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<String> purchaseId = GeneratedColumn<String>(
    'purchase_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES purchases (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentationIdMeta = const VerificationMeta(
    'presentationId',
  );
  @override
  late final GeneratedColumn<String> presentationId = GeneratedColumn<String>(
    'presentation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purchaseUnitMeta = const VerificationMeta(
    'purchaseUnit',
  );
  @override
  late final GeneratedColumn<String> purchaseUnit = GeneratedColumn<String>(
    'purchase_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _factorMeta = const VerificationMeta('factor');
  @override
  late final GeneratedColumn<double> factor = GeneratedColumn<double>(
    'factor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purchaseQuantityMeta = const VerificationMeta(
    'purchaseQuantity',
  );
  @override
  late final GeneratedColumn<double> purchaseQuantity = GeneratedColumn<double>(
    'purchase_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCostCentsMeta = const VerificationMeta(
    'totalCostCents',
  );
  @override
  late final GeneratedColumn<int> totalCostCents = GeneratedColumn<int>(
    'total_cost_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleUnitShortMeta = const VerificationMeta(
    'saleUnitShort',
  );
  @override
  late final GeneratedColumn<String> saleUnitShort = GeneratedColumn<String>(
    'sale_unit_short',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiryMeta = const VerificationMeta('expiry');
  @override
  late final GeneratedColumn<DateTime> expiry = GeneratedColumn<DateTime>(
    'expiry',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    purchaseId,
    position,
    presentationId,
    productName,
    purchaseUnit,
    factor,
    purchaseQuantity,
    totalCostCents,
    saleUnitShort,
    expiry,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_purchaseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('presentation_id')) {
      context.handle(
        _presentationIdMeta,
        presentationId.isAcceptableOrUnknown(
          data['presentation_id']!,
          _presentationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presentationIdMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('purchase_unit')) {
      context.handle(
        _purchaseUnitMeta,
        purchaseUnit.isAcceptableOrUnknown(
          data['purchase_unit']!,
          _purchaseUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchaseUnitMeta);
    }
    if (data.containsKey('factor')) {
      context.handle(
        _factorMeta,
        factor.isAcceptableOrUnknown(data['factor']!, _factorMeta),
      );
    } else if (isInserting) {
      context.missing(_factorMeta);
    }
    if (data.containsKey('purchase_quantity')) {
      context.handle(
        _purchaseQuantityMeta,
        purchaseQuantity.isAcceptableOrUnknown(
          data['purchase_quantity']!,
          _purchaseQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchaseQuantityMeta);
    }
    if (data.containsKey('total_cost_cents')) {
      context.handle(
        _totalCostCentsMeta,
        totalCostCents.isAcceptableOrUnknown(
          data['total_cost_cents']!,
          _totalCostCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalCostCentsMeta);
    }
    if (data.containsKey('sale_unit_short')) {
      context.handle(
        _saleUnitShortMeta,
        saleUnitShort.isAcceptableOrUnknown(
          data['sale_unit_short']!,
          _saleUnitShortMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_saleUnitShortMeta);
    }
    if (data.containsKey('expiry')) {
      context.handle(
        _expiryMeta,
        expiry.isAcceptableOrUnknown(data['expiry']!, _expiryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {purchaseId, position};
  @override
  PurchaseLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseLineRow(
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      presentationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentation_id'],
      )!,
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      purchaseUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_unit'],
      )!,
      factor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}factor'],
      )!,
      purchaseQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}purchase_quantity'],
      )!,
      totalCostCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cost_cents'],
      )!,
      saleUnitShort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_unit_short'],
      )!,
      expiry: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry'],
      ),
    );
  }

  @override
  $PurchaseLinesTable createAlias(String alias) {
    return $PurchaseLinesTable(attachedDatabase, alias);
  }
}

class PurchaseLineRow extends DataClass implements Insertable<PurchaseLineRow> {
  final String purchaseId;
  final int position;
  final String presentationId;
  final String productName;
  final String purchaseUnit;
  final double factor;
  final double purchaseQuantity;
  final int totalCostCents;
  final String saleUnitShort;
  final DateTime? expiry;
  const PurchaseLineRow({
    required this.purchaseId,
    required this.position,
    required this.presentationId,
    required this.productName,
    required this.purchaseUnit,
    required this.factor,
    required this.purchaseQuantity,
    required this.totalCostCents,
    required this.saleUnitShort,
    this.expiry,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['purchase_id'] = Variable<String>(purchaseId);
    map['position'] = Variable<int>(position);
    map['presentation_id'] = Variable<String>(presentationId);
    map['product_name'] = Variable<String>(productName);
    map['purchase_unit'] = Variable<String>(purchaseUnit);
    map['factor'] = Variable<double>(factor);
    map['purchase_quantity'] = Variable<double>(purchaseQuantity);
    map['total_cost_cents'] = Variable<int>(totalCostCents);
    map['sale_unit_short'] = Variable<String>(saleUnitShort);
    if (!nullToAbsent || expiry != null) {
      map['expiry'] = Variable<DateTime>(expiry);
    }
    return map;
  }

  PurchaseLinesCompanion toCompanion(bool nullToAbsent) {
    return PurchaseLinesCompanion(
      purchaseId: Value(purchaseId),
      position: Value(position),
      presentationId: Value(presentationId),
      productName: Value(productName),
      purchaseUnit: Value(purchaseUnit),
      factor: Value(factor),
      purchaseQuantity: Value(purchaseQuantity),
      totalCostCents: Value(totalCostCents),
      saleUnitShort: Value(saleUnitShort),
      expiry: expiry == null && nullToAbsent
          ? const Value.absent()
          : Value(expiry),
    );
  }

  factory PurchaseLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseLineRow(
      purchaseId: serializer.fromJson<String>(json['purchaseId']),
      position: serializer.fromJson<int>(json['position']),
      presentationId: serializer.fromJson<String>(json['presentationId']),
      productName: serializer.fromJson<String>(json['productName']),
      purchaseUnit: serializer.fromJson<String>(json['purchaseUnit']),
      factor: serializer.fromJson<double>(json['factor']),
      purchaseQuantity: serializer.fromJson<double>(json['purchaseQuantity']),
      totalCostCents: serializer.fromJson<int>(json['totalCostCents']),
      saleUnitShort: serializer.fromJson<String>(json['saleUnitShort']),
      expiry: serializer.fromJson<DateTime?>(json['expiry']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'purchaseId': serializer.toJson<String>(purchaseId),
      'position': serializer.toJson<int>(position),
      'presentationId': serializer.toJson<String>(presentationId),
      'productName': serializer.toJson<String>(productName),
      'purchaseUnit': serializer.toJson<String>(purchaseUnit),
      'factor': serializer.toJson<double>(factor),
      'purchaseQuantity': serializer.toJson<double>(purchaseQuantity),
      'totalCostCents': serializer.toJson<int>(totalCostCents),
      'saleUnitShort': serializer.toJson<String>(saleUnitShort),
      'expiry': serializer.toJson<DateTime?>(expiry),
    };
  }

  PurchaseLineRow copyWith({
    String? purchaseId,
    int? position,
    String? presentationId,
    String? productName,
    String? purchaseUnit,
    double? factor,
    double? purchaseQuantity,
    int? totalCostCents,
    String? saleUnitShort,
    Value<DateTime?> expiry = const Value.absent(),
  }) => PurchaseLineRow(
    purchaseId: purchaseId ?? this.purchaseId,
    position: position ?? this.position,
    presentationId: presentationId ?? this.presentationId,
    productName: productName ?? this.productName,
    purchaseUnit: purchaseUnit ?? this.purchaseUnit,
    factor: factor ?? this.factor,
    purchaseQuantity: purchaseQuantity ?? this.purchaseQuantity,
    totalCostCents: totalCostCents ?? this.totalCostCents,
    saleUnitShort: saleUnitShort ?? this.saleUnitShort,
    expiry: expiry.present ? expiry.value : this.expiry,
  );
  PurchaseLineRow copyWithCompanion(PurchaseLinesCompanion data) {
    return PurchaseLineRow(
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
      position: data.position.present ? data.position.value : this.position,
      presentationId: data.presentationId.present
          ? data.presentationId.value
          : this.presentationId,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      purchaseUnit: data.purchaseUnit.present
          ? data.purchaseUnit.value
          : this.purchaseUnit,
      factor: data.factor.present ? data.factor.value : this.factor,
      purchaseQuantity: data.purchaseQuantity.present
          ? data.purchaseQuantity.value
          : this.purchaseQuantity,
      totalCostCents: data.totalCostCents.present
          ? data.totalCostCents.value
          : this.totalCostCents,
      saleUnitShort: data.saleUnitShort.present
          ? data.saleUnitShort.value
          : this.saleUnitShort,
      expiry: data.expiry.present ? data.expiry.value : this.expiry,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseLineRow(')
          ..write('purchaseId: $purchaseId, ')
          ..write('position: $position, ')
          ..write('presentationId: $presentationId, ')
          ..write('productName: $productName, ')
          ..write('purchaseUnit: $purchaseUnit, ')
          ..write('factor: $factor, ')
          ..write('purchaseQuantity: $purchaseQuantity, ')
          ..write('totalCostCents: $totalCostCents, ')
          ..write('saleUnitShort: $saleUnitShort, ')
          ..write('expiry: $expiry')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    purchaseId,
    position,
    presentationId,
    productName,
    purchaseUnit,
    factor,
    purchaseQuantity,
    totalCostCents,
    saleUnitShort,
    expiry,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseLineRow &&
          other.purchaseId == this.purchaseId &&
          other.position == this.position &&
          other.presentationId == this.presentationId &&
          other.productName == this.productName &&
          other.purchaseUnit == this.purchaseUnit &&
          other.factor == this.factor &&
          other.purchaseQuantity == this.purchaseQuantity &&
          other.totalCostCents == this.totalCostCents &&
          other.saleUnitShort == this.saleUnitShort &&
          other.expiry == this.expiry);
}

class PurchaseLinesCompanion extends UpdateCompanion<PurchaseLineRow> {
  final Value<String> purchaseId;
  final Value<int> position;
  final Value<String> presentationId;
  final Value<String> productName;
  final Value<String> purchaseUnit;
  final Value<double> factor;
  final Value<double> purchaseQuantity;
  final Value<int> totalCostCents;
  final Value<String> saleUnitShort;
  final Value<DateTime?> expiry;
  final Value<int> rowid;
  const PurchaseLinesCompanion({
    this.purchaseId = const Value.absent(),
    this.position = const Value.absent(),
    this.presentationId = const Value.absent(),
    this.productName = const Value.absent(),
    this.purchaseUnit = const Value.absent(),
    this.factor = const Value.absent(),
    this.purchaseQuantity = const Value.absent(),
    this.totalCostCents = const Value.absent(),
    this.saleUnitShort = const Value.absent(),
    this.expiry = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchaseLinesCompanion.insert({
    required String purchaseId,
    required int position,
    required String presentationId,
    required String productName,
    required String purchaseUnit,
    required double factor,
    required double purchaseQuantity,
    required int totalCostCents,
    required String saleUnitShort,
    this.expiry = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : purchaseId = Value(purchaseId),
       position = Value(position),
       presentationId = Value(presentationId),
       productName = Value(productName),
       purchaseUnit = Value(purchaseUnit),
       factor = Value(factor),
       purchaseQuantity = Value(purchaseQuantity),
       totalCostCents = Value(totalCostCents),
       saleUnitShort = Value(saleUnitShort);
  static Insertable<PurchaseLineRow> custom({
    Expression<String>? purchaseId,
    Expression<int>? position,
    Expression<String>? presentationId,
    Expression<String>? productName,
    Expression<String>? purchaseUnit,
    Expression<double>? factor,
    Expression<double>? purchaseQuantity,
    Expression<int>? totalCostCents,
    Expression<String>? saleUnitShort,
    Expression<DateTime>? expiry,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (purchaseId != null) 'purchase_id': purchaseId,
      if (position != null) 'position': position,
      if (presentationId != null) 'presentation_id': presentationId,
      if (productName != null) 'product_name': productName,
      if (purchaseUnit != null) 'purchase_unit': purchaseUnit,
      if (factor != null) 'factor': factor,
      if (purchaseQuantity != null) 'purchase_quantity': purchaseQuantity,
      if (totalCostCents != null) 'total_cost_cents': totalCostCents,
      if (saleUnitShort != null) 'sale_unit_short': saleUnitShort,
      if (expiry != null) 'expiry': expiry,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchaseLinesCompanion copyWith({
    Value<String>? purchaseId,
    Value<int>? position,
    Value<String>? presentationId,
    Value<String>? productName,
    Value<String>? purchaseUnit,
    Value<double>? factor,
    Value<double>? purchaseQuantity,
    Value<int>? totalCostCents,
    Value<String>? saleUnitShort,
    Value<DateTime?>? expiry,
    Value<int>? rowid,
  }) {
    return PurchaseLinesCompanion(
      purchaseId: purchaseId ?? this.purchaseId,
      position: position ?? this.position,
      presentationId: presentationId ?? this.presentationId,
      productName: productName ?? this.productName,
      purchaseUnit: purchaseUnit ?? this.purchaseUnit,
      factor: factor ?? this.factor,
      purchaseQuantity: purchaseQuantity ?? this.purchaseQuantity,
      totalCostCents: totalCostCents ?? this.totalCostCents,
      saleUnitShort: saleUnitShort ?? this.saleUnitShort,
      expiry: expiry ?? this.expiry,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (purchaseId.present) {
      map['purchase_id'] = Variable<String>(purchaseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (presentationId.present) {
      map['presentation_id'] = Variable<String>(presentationId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (purchaseUnit.present) {
      map['purchase_unit'] = Variable<String>(purchaseUnit.value);
    }
    if (factor.present) {
      map['factor'] = Variable<double>(factor.value);
    }
    if (purchaseQuantity.present) {
      map['purchase_quantity'] = Variable<double>(purchaseQuantity.value);
    }
    if (totalCostCents.present) {
      map['total_cost_cents'] = Variable<int>(totalCostCents.value);
    }
    if (saleUnitShort.present) {
      map['sale_unit_short'] = Variable<String>(saleUnitShort.value);
    }
    if (expiry.present) {
      map['expiry'] = Variable<DateTime>(expiry.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseLinesCompanion(')
          ..write('purchaseId: $purchaseId, ')
          ..write('position: $position, ')
          ..write('presentationId: $presentationId, ')
          ..write('productName: $productName, ')
          ..write('purchaseUnit: $purchaseUnit, ')
          ..write('factor: $factor, ')
          ..write('purchaseQuantity: $purchaseQuantity, ')
          ..write('totalCostCents: $totalCostCents, ')
          ..write('saleUnitShort: $saleUnitShort, ')
          ..write('expiry: $expiry, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SalesTable extends Sales with TableInfo<$SalesTable, SaleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCentsMeta = const VerificationMeta(
    'totalCents',
  );
  @override
  late final GeneratedColumn<int> totalCents = GeneratedColumn<int>(
    'total_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedCentsMeta = const VerificationMeta(
    'receivedCents',
  );
  @override
  late final GeneratedColumn<int> receivedCents = GeneratedColumn<int>(
    'received_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fiadoCustomerIdMeta = const VerificationMeta(
    'fiadoCustomerId',
  );
  @override
  late final GeneratedColumn<String> fiadoCustomerId = GeneratedColumn<String>(
    'fiado_customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costCentsMeta = const VerificationMeta(
    'costCents',
  );
  @override
  late final GeneratedColumn<int> costCents = GeneratedColumn<int>(
    'cost_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _uncostedLinesMeta = const VerificationMeta(
    'uncostedLines',
  );
  @override
  late final GeneratedColumn<int> uncostedLines = GeneratedColumn<int>(
    'uncosted_lines',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    totalCents,
    receivedCents,
    fiadoCustomerId,
    costCents,
    uncostedLines,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('total_cents')) {
      context.handle(
        _totalCentsMeta,
        totalCents.isAcceptableOrUnknown(data['total_cents']!, _totalCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCentsMeta);
    }
    if (data.containsKey('received_cents')) {
      context.handle(
        _receivedCentsMeta,
        receivedCents.isAcceptableOrUnknown(
          data['received_cents']!,
          _receivedCentsMeta,
        ),
      );
    }
    if (data.containsKey('fiado_customer_id')) {
      context.handle(
        _fiadoCustomerIdMeta,
        fiadoCustomerId.isAcceptableOrUnknown(
          data['fiado_customer_id']!,
          _fiadoCustomerIdMeta,
        ),
      );
    }
    if (data.containsKey('cost_cents')) {
      context.handle(
        _costCentsMeta,
        costCents.isAcceptableOrUnknown(data['cost_cents']!, _costCentsMeta),
      );
    }
    if (data.containsKey('uncosted_lines')) {
      context.handle(
        _uncostedLinesMeta,
        uncostedLines.isAcceptableOrUnknown(
          data['uncosted_lines']!,
          _uncostedLinesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      totalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cents'],
      )!,
      receivedCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_cents'],
      ),
      fiadoCustomerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fiado_customer_id'],
      ),
      costCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_cents'],
      )!,
      uncostedLines: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uncosted_lines'],
      )!,
    );
  }

  @override
  $SalesTable createAlias(String alias) {
    return $SalesTable(attachedDatabase, alias);
  }
}

class SaleRow extends DataClass implements Insertable<SaleRow> {
  final String id;
  final DateTime createdAt;
  final int totalCents;
  final int? receivedCents;
  final String? fiadoCustomerId;
  final int costCents;
  final int uncostedLines;
  const SaleRow({
    required this.id,
    required this.createdAt,
    required this.totalCents,
    this.receivedCents,
    this.fiadoCustomerId,
    required this.costCents,
    required this.uncostedLines,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['total_cents'] = Variable<int>(totalCents);
    if (!nullToAbsent || receivedCents != null) {
      map['received_cents'] = Variable<int>(receivedCents);
    }
    if (!nullToAbsent || fiadoCustomerId != null) {
      map['fiado_customer_id'] = Variable<String>(fiadoCustomerId);
    }
    map['cost_cents'] = Variable<int>(costCents);
    map['uncosted_lines'] = Variable<int>(uncostedLines);
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      totalCents: Value(totalCents),
      receivedCents: receivedCents == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedCents),
      fiadoCustomerId: fiadoCustomerId == null && nullToAbsent
          ? const Value.absent()
          : Value(fiadoCustomerId),
      costCents: Value(costCents),
      uncostedLines: Value(uncostedLines),
    );
  }

  factory SaleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      totalCents: serializer.fromJson<int>(json['totalCents']),
      receivedCents: serializer.fromJson<int?>(json['receivedCents']),
      fiadoCustomerId: serializer.fromJson<String?>(json['fiadoCustomerId']),
      costCents: serializer.fromJson<int>(json['costCents']),
      uncostedLines: serializer.fromJson<int>(json['uncostedLines']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'totalCents': serializer.toJson<int>(totalCents),
      'receivedCents': serializer.toJson<int?>(receivedCents),
      'fiadoCustomerId': serializer.toJson<String?>(fiadoCustomerId),
      'costCents': serializer.toJson<int>(costCents),
      'uncostedLines': serializer.toJson<int>(uncostedLines),
    };
  }

  SaleRow copyWith({
    String? id,
    DateTime? createdAt,
    int? totalCents,
    Value<int?> receivedCents = const Value.absent(),
    Value<String?> fiadoCustomerId = const Value.absent(),
    int? costCents,
    int? uncostedLines,
  }) => SaleRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    totalCents: totalCents ?? this.totalCents,
    receivedCents: receivedCents.present
        ? receivedCents.value
        : this.receivedCents,
    fiadoCustomerId: fiadoCustomerId.present
        ? fiadoCustomerId.value
        : this.fiadoCustomerId,
    costCents: costCents ?? this.costCents,
    uncostedLines: uncostedLines ?? this.uncostedLines,
  );
  SaleRow copyWithCompanion(SalesCompanion data) {
    return SaleRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      totalCents: data.totalCents.present
          ? data.totalCents.value
          : this.totalCents,
      receivedCents: data.receivedCents.present
          ? data.receivedCents.value
          : this.receivedCents,
      fiadoCustomerId: data.fiadoCustomerId.present
          ? data.fiadoCustomerId.value
          : this.fiadoCustomerId,
      costCents: data.costCents.present ? data.costCents.value : this.costCents,
      uncostedLines: data.uncostedLines.present
          ? data.uncostedLines.value
          : this.uncostedLines,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('totalCents: $totalCents, ')
          ..write('receivedCents: $receivedCents, ')
          ..write('fiadoCustomerId: $fiadoCustomerId, ')
          ..write('costCents: $costCents, ')
          ..write('uncostedLines: $uncostedLines')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    totalCents,
    receivedCents,
    fiadoCustomerId,
    costCents,
    uncostedLines,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.totalCents == this.totalCents &&
          other.receivedCents == this.receivedCents &&
          other.fiadoCustomerId == this.fiadoCustomerId &&
          other.costCents == this.costCents &&
          other.uncostedLines == this.uncostedLines);
}

class SalesCompanion extends UpdateCompanion<SaleRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<int> totalCents;
  final Value<int?> receivedCents;
  final Value<String?> fiadoCustomerId;
  final Value<int> costCents;
  final Value<int> uncostedLines;
  final Value<int> rowid;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.receivedCents = const Value.absent(),
    this.fiadoCustomerId = const Value.absent(),
    this.costCents = const Value.absent(),
    this.uncostedLines = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required int totalCents,
    this.receivedCents = const Value.absent(),
    this.fiadoCustomerId = const Value.absent(),
    this.costCents = const Value.absent(),
    this.uncostedLines = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       totalCents = Value(totalCents);
  static Insertable<SaleRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<int>? totalCents,
    Expression<int>? receivedCents,
    Expression<String>? fiadoCustomerId,
    Expression<int>? costCents,
    Expression<int>? uncostedLines,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (totalCents != null) 'total_cents': totalCents,
      if (receivedCents != null) 'received_cents': receivedCents,
      if (fiadoCustomerId != null) 'fiado_customer_id': fiadoCustomerId,
      if (costCents != null) 'cost_cents': costCents,
      if (uncostedLines != null) 'uncosted_lines': uncostedLines,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<int>? totalCents,
    Value<int?>? receivedCents,
    Value<String?>? fiadoCustomerId,
    Value<int>? costCents,
    Value<int>? uncostedLines,
    Value<int>? rowid,
  }) {
    return SalesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      totalCents: totalCents ?? this.totalCents,
      receivedCents: receivedCents ?? this.receivedCents,
      fiadoCustomerId: fiadoCustomerId ?? this.fiadoCustomerId,
      costCents: costCents ?? this.costCents,
      uncostedLines: uncostedLines ?? this.uncostedLines,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<int>(totalCents.value);
    }
    if (receivedCents.present) {
      map['received_cents'] = Variable<int>(receivedCents.value);
    }
    if (fiadoCustomerId.present) {
      map['fiado_customer_id'] = Variable<String>(fiadoCustomerId.value);
    }
    if (costCents.present) {
      map['cost_cents'] = Variable<int>(costCents.value);
    }
    if (uncostedLines.present) {
      map['uncosted_lines'] = Variable<int>(uncostedLines.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('totalCents: $totalCents, ')
          ..write('receivedCents: $receivedCents, ')
          ..write('fiadoCustomerId: $fiadoCustomerId, ')
          ..write('costCents: $costCents, ')
          ..write('uncostedLines: $uncostedLines, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleLinesTable extends SaleLines
    with TableInfo<$SaleLinesTable, SaleLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sales (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceCentsMeta = const VerificationMeta(
    'priceCents',
  );
  @override
  late final GeneratedColumn<int> priceCents = GeneratedColumn<int>(
    'price_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<String> typeId = GeneratedColumn<String>(
    'type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    saleId,
    position,
    productId,
    productName,
    unit,
    priceCents,
    quantity,
    category,
    typeId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('price_cents')) {
      context.handle(
        _priceCentsMeta,
        priceCents.isAcceptableOrUnknown(data['price_cents']!, _priceCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_priceCentsMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {saleId, position};
  @override
  SaleLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleLineRow(
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      priceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_cents'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_id'],
      ),
    );
  }

  @override
  $SaleLinesTable createAlias(String alias) {
    return $SaleLinesTable(attachedDatabase, alias);
  }
}

class SaleLineRow extends DataClass implements Insertable<SaleLineRow> {
  final String saleId;
  final int position;
  final String productId;
  final String productName;
  final String unit;
  final int priceCents;
  final double quantity;
  final String? category;
  final String? typeId;
  const SaleLineRow({
    required this.saleId,
    required this.position,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.priceCents,
    required this.quantity,
    this.category,
    this.typeId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sale_id'] = Variable<String>(saleId);
    map['position'] = Variable<int>(position);
    map['product_id'] = Variable<String>(productId);
    map['product_name'] = Variable<String>(productName);
    map['unit'] = Variable<String>(unit);
    map['price_cents'] = Variable<int>(priceCents);
    map['quantity'] = Variable<double>(quantity);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || typeId != null) {
      map['type_id'] = Variable<String>(typeId);
    }
    return map;
  }

  SaleLinesCompanion toCompanion(bool nullToAbsent) {
    return SaleLinesCompanion(
      saleId: Value(saleId),
      position: Value(position),
      productId: Value(productId),
      productName: Value(productName),
      unit: Value(unit),
      priceCents: Value(priceCents),
      quantity: Value(quantity),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      typeId: typeId == null && nullToAbsent
          ? const Value.absent()
          : Value(typeId),
    );
  }

  factory SaleLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleLineRow(
      saleId: serializer.fromJson<String>(json['saleId']),
      position: serializer.fromJson<int>(json['position']),
      productId: serializer.fromJson<String>(json['productId']),
      productName: serializer.fromJson<String>(json['productName']),
      unit: serializer.fromJson<String>(json['unit']),
      priceCents: serializer.fromJson<int>(json['priceCents']),
      quantity: serializer.fromJson<double>(json['quantity']),
      category: serializer.fromJson<String?>(json['category']),
      typeId: serializer.fromJson<String?>(json['typeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'saleId': serializer.toJson<String>(saleId),
      'position': serializer.toJson<int>(position),
      'productId': serializer.toJson<String>(productId),
      'productName': serializer.toJson<String>(productName),
      'unit': serializer.toJson<String>(unit),
      'priceCents': serializer.toJson<int>(priceCents),
      'quantity': serializer.toJson<double>(quantity),
      'category': serializer.toJson<String?>(category),
      'typeId': serializer.toJson<String?>(typeId),
    };
  }

  SaleLineRow copyWith({
    String? saleId,
    int? position,
    String? productId,
    String? productName,
    String? unit,
    int? priceCents,
    double? quantity,
    Value<String?> category = const Value.absent(),
    Value<String?> typeId = const Value.absent(),
  }) => SaleLineRow(
    saleId: saleId ?? this.saleId,
    position: position ?? this.position,
    productId: productId ?? this.productId,
    productName: productName ?? this.productName,
    unit: unit ?? this.unit,
    priceCents: priceCents ?? this.priceCents,
    quantity: quantity ?? this.quantity,
    category: category.present ? category.value : this.category,
    typeId: typeId.present ? typeId.value : this.typeId,
  );
  SaleLineRow copyWithCompanion(SaleLinesCompanion data) {
    return SaleLineRow(
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      position: data.position.present ? data.position.value : this.position,
      productId: data.productId.present ? data.productId.value : this.productId,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      unit: data.unit.present ? data.unit.value : this.unit,
      priceCents: data.priceCents.present
          ? data.priceCents.value
          : this.priceCents,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      category: data.category.present ? data.category.value : this.category,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleLineRow(')
          ..write('saleId: $saleId, ')
          ..write('position: $position, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('unit: $unit, ')
          ..write('priceCents: $priceCents, ')
          ..write('quantity: $quantity, ')
          ..write('category: $category, ')
          ..write('typeId: $typeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    saleId,
    position,
    productId,
    productName,
    unit,
    priceCents,
    quantity,
    category,
    typeId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleLineRow &&
          other.saleId == this.saleId &&
          other.position == this.position &&
          other.productId == this.productId &&
          other.productName == this.productName &&
          other.unit == this.unit &&
          other.priceCents == this.priceCents &&
          other.quantity == this.quantity &&
          other.category == this.category &&
          other.typeId == this.typeId);
}

class SaleLinesCompanion extends UpdateCompanion<SaleLineRow> {
  final Value<String> saleId;
  final Value<int> position;
  final Value<String> productId;
  final Value<String> productName;
  final Value<String> unit;
  final Value<int> priceCents;
  final Value<double> quantity;
  final Value<String?> category;
  final Value<String?> typeId;
  final Value<int> rowid;
  const SaleLinesCompanion({
    this.saleId = const Value.absent(),
    this.position = const Value.absent(),
    this.productId = const Value.absent(),
    this.productName = const Value.absent(),
    this.unit = const Value.absent(),
    this.priceCents = const Value.absent(),
    this.quantity = const Value.absent(),
    this.category = const Value.absent(),
    this.typeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleLinesCompanion.insert({
    required String saleId,
    required int position,
    required String productId,
    required String productName,
    required String unit,
    required int priceCents,
    required double quantity,
    this.category = const Value.absent(),
    this.typeId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : saleId = Value(saleId),
       position = Value(position),
       productId = Value(productId),
       productName = Value(productName),
       unit = Value(unit),
       priceCents = Value(priceCents),
       quantity = Value(quantity);
  static Insertable<SaleLineRow> custom({
    Expression<String>? saleId,
    Expression<int>? position,
    Expression<String>? productId,
    Expression<String>? productName,
    Expression<String>? unit,
    Expression<int>? priceCents,
    Expression<double>? quantity,
    Expression<String>? category,
    Expression<String>? typeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (saleId != null) 'sale_id': saleId,
      if (position != null) 'position': position,
      if (productId != null) 'product_id': productId,
      if (productName != null) 'product_name': productName,
      if (unit != null) 'unit': unit,
      if (priceCents != null) 'price_cents': priceCents,
      if (quantity != null) 'quantity': quantity,
      if (category != null) 'category': category,
      if (typeId != null) 'type_id': typeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleLinesCompanion copyWith({
    Value<String>? saleId,
    Value<int>? position,
    Value<String>? productId,
    Value<String>? productName,
    Value<String>? unit,
    Value<int>? priceCents,
    Value<double>? quantity,
    Value<String?>? category,
    Value<String?>? typeId,
    Value<int>? rowid,
  }) {
    return SaleLinesCompanion(
      saleId: saleId ?? this.saleId,
      position: position ?? this.position,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      unit: unit ?? this.unit,
      priceCents: priceCents ?? this.priceCents,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      typeId: typeId ?? this.typeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (priceCents.present) {
      map['price_cents'] = Variable<int>(priceCents.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<String>(typeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleLinesCompanion(')
          ..write('saleId: $saleId, ')
          ..write('position: $position, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('unit: $unit, ')
          ..write('priceCents: $priceCents, ')
          ..write('quantity: $quantity, ')
          ..write('category: $category, ')
          ..write('typeId: $typeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleLotTakesTable extends SaleLotTakes
    with TableInfo<$SaleLotTakesTable, SaleLotTakeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleLotTakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sales (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentationIdMeta = const VerificationMeta(
    'presentationId',
  );
  @override
  late final GeneratedColumn<String> presentationId = GeneratedColumn<String>(
    'presentation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCostCentsMeta = const VerificationMeta(
    'unitCostCents',
  );
  @override
  late final GeneratedColumn<int> unitCostCents = GeneratedColumn<int>(
    'unit_cost_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    saleId,
    position,
    presentationId,
    lotId,
    quantity,
    unitCostCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_lot_takes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleLotTakeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('presentation_id')) {
      context.handle(
        _presentationIdMeta,
        presentationId.isAcceptableOrUnknown(
          data['presentation_id']!,
          _presentationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presentationIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lotIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_cost_cents')) {
      context.handle(
        _unitCostCentsMeta,
        unitCostCents.isAcceptableOrUnknown(
          data['unit_cost_cents']!,
          _unitCostCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitCostCentsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {saleId, position};
  @override
  SaleLotTakeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleLotTakeRow(
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      presentationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentation_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      unitCostCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost_cents'],
      )!,
    );
  }

  @override
  $SaleLotTakesTable createAlias(String alias) {
    return $SaleLotTakesTable(attachedDatabase, alias);
  }
}

class SaleLotTakeRow extends DataClass implements Insertable<SaleLotTakeRow> {
  final String saleId;
  final int position;
  final String presentationId;
  final String lotId;
  final double quantity;
  final int unitCostCents;
  const SaleLotTakeRow({
    required this.saleId,
    required this.position,
    required this.presentationId,
    required this.lotId,
    required this.quantity,
    required this.unitCostCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sale_id'] = Variable<String>(saleId);
    map['position'] = Variable<int>(position);
    map['presentation_id'] = Variable<String>(presentationId);
    map['lot_id'] = Variable<String>(lotId);
    map['quantity'] = Variable<double>(quantity);
    map['unit_cost_cents'] = Variable<int>(unitCostCents);
    return map;
  }

  SaleLotTakesCompanion toCompanion(bool nullToAbsent) {
    return SaleLotTakesCompanion(
      saleId: Value(saleId),
      position: Value(position),
      presentationId: Value(presentationId),
      lotId: Value(lotId),
      quantity: Value(quantity),
      unitCostCents: Value(unitCostCents),
    );
  }

  factory SaleLotTakeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleLotTakeRow(
      saleId: serializer.fromJson<String>(json['saleId']),
      position: serializer.fromJson<int>(json['position']),
      presentationId: serializer.fromJson<String>(json['presentationId']),
      lotId: serializer.fromJson<String>(json['lotId']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitCostCents: serializer.fromJson<int>(json['unitCostCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'saleId': serializer.toJson<String>(saleId),
      'position': serializer.toJson<int>(position),
      'presentationId': serializer.toJson<String>(presentationId),
      'lotId': serializer.toJson<String>(lotId),
      'quantity': serializer.toJson<double>(quantity),
      'unitCostCents': serializer.toJson<int>(unitCostCents),
    };
  }

  SaleLotTakeRow copyWith({
    String? saleId,
    int? position,
    String? presentationId,
    String? lotId,
    double? quantity,
    int? unitCostCents,
  }) => SaleLotTakeRow(
    saleId: saleId ?? this.saleId,
    position: position ?? this.position,
    presentationId: presentationId ?? this.presentationId,
    lotId: lotId ?? this.lotId,
    quantity: quantity ?? this.quantity,
    unitCostCents: unitCostCents ?? this.unitCostCents,
  );
  SaleLotTakeRow copyWithCompanion(SaleLotTakesCompanion data) {
    return SaleLotTakeRow(
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      position: data.position.present ? data.position.value : this.position,
      presentationId: data.presentationId.present
          ? data.presentationId.value
          : this.presentationId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitCostCents: data.unitCostCents.present
          ? data.unitCostCents.value
          : this.unitCostCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleLotTakeRow(')
          ..write('saleId: $saleId, ')
          ..write('position: $position, ')
          ..write('presentationId: $presentationId, ')
          ..write('lotId: $lotId, ')
          ..write('quantity: $quantity, ')
          ..write('unitCostCents: $unitCostCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    saleId,
    position,
    presentationId,
    lotId,
    quantity,
    unitCostCents,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleLotTakeRow &&
          other.saleId == this.saleId &&
          other.position == this.position &&
          other.presentationId == this.presentationId &&
          other.lotId == this.lotId &&
          other.quantity == this.quantity &&
          other.unitCostCents == this.unitCostCents);
}

class SaleLotTakesCompanion extends UpdateCompanion<SaleLotTakeRow> {
  final Value<String> saleId;
  final Value<int> position;
  final Value<String> presentationId;
  final Value<String> lotId;
  final Value<double> quantity;
  final Value<int> unitCostCents;
  final Value<int> rowid;
  const SaleLotTakesCompanion({
    this.saleId = const Value.absent(),
    this.position = const Value.absent(),
    this.presentationId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitCostCents = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleLotTakesCompanion.insert({
    required String saleId,
    required int position,
    required String presentationId,
    required String lotId,
    required double quantity,
    required int unitCostCents,
    this.rowid = const Value.absent(),
  }) : saleId = Value(saleId),
       position = Value(position),
       presentationId = Value(presentationId),
       lotId = Value(lotId),
       quantity = Value(quantity),
       unitCostCents = Value(unitCostCents);
  static Insertable<SaleLotTakeRow> custom({
    Expression<String>? saleId,
    Expression<int>? position,
    Expression<String>? presentationId,
    Expression<String>? lotId,
    Expression<double>? quantity,
    Expression<int>? unitCostCents,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (saleId != null) 'sale_id': saleId,
      if (position != null) 'position': position,
      if (presentationId != null) 'presentation_id': presentationId,
      if (lotId != null) 'lot_id': lotId,
      if (quantity != null) 'quantity': quantity,
      if (unitCostCents != null) 'unit_cost_cents': unitCostCents,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleLotTakesCompanion copyWith({
    Value<String>? saleId,
    Value<int>? position,
    Value<String>? presentationId,
    Value<String>? lotId,
    Value<double>? quantity,
    Value<int>? unitCostCents,
    Value<int>? rowid,
  }) {
    return SaleLotTakesCompanion(
      saleId: saleId ?? this.saleId,
      position: position ?? this.position,
      presentationId: presentationId ?? this.presentationId,
      lotId: lotId ?? this.lotId,
      quantity: quantity ?? this.quantity,
      unitCostCents: unitCostCents ?? this.unitCostCents,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (presentationId.present) {
      map['presentation_id'] = Variable<String>(presentationId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitCostCents.present) {
      map['unit_cost_cents'] = Variable<int>(unitCostCents.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleLotTakesCompanion(')
          ..write('saleId: $saleId, ')
          ..write('position: $position, ')
          ..write('presentationId: $presentationId, ')
          ..write('lotId: $lotId, ')
          ..write('quantity: $quantity, ')
          ..write('unitCostCents: $unitCostCents, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, CustomerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditLimitCentsMeta = const VerificationMeta(
    'creditLimitCents',
  );
  @override
  late final GeneratedColumn<int> creditLimitCents = GeneratedColumn<int>(
    'credit_limit_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fictitiousMeta = const VerificationMeta(
    'fictitious',
  );
  @override
  late final GeneratedColumn<bool> fictitious = GeneratedColumn<bool>(
    'fictitious',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fictitious" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _consentAtMeta = const VerificationMeta(
    'consentAt',
  );
  @override
  late final GeneratedColumn<DateTime> consentAt = GeneratedColumn<DateTime>(
    'consent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    phone,
    note,
    creditLimitCents,
    fictitious,
    consentAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('credit_limit_cents')) {
      context.handle(
        _creditLimitCentsMeta,
        creditLimitCents.isAcceptableOrUnknown(
          data['credit_limit_cents']!,
          _creditLimitCentsMeta,
        ),
      );
    }
    if (data.containsKey('fictitious')) {
      context.handle(
        _fictitiousMeta,
        fictitious.isAcceptableOrUnknown(data['fictitious']!, _fictitiousMeta),
      );
    }
    if (data.containsKey('consent_at')) {
      context.handle(
        _consentAtMeta,
        consentAt.isAcceptableOrUnknown(data['consent_at']!, _consentAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      creditLimitCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit_cents'],
      ),
      fictitious: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fictitious'],
      )!,
      consentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}consent_at'],
      ),
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class CustomerRow extends DataClass implements Insertable<CustomerRow> {
  final String id;
  final String name;
  final String? phone;
  final String? note;
  final int? creditLimitCents;
  final bool fictitious;

  /// Cuándo se confirmó que es mayor de edad o que su madre, padre o
  /// tutor está de acuerdo (Ley 29733).
  final DateTime? consentAt;
  const CustomerRow({
    required this.id,
    required this.name,
    this.phone,
    this.note,
    this.creditLimitCents,
    required this.fictitious,
    this.consentAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || creditLimitCents != null) {
      map['credit_limit_cents'] = Variable<int>(creditLimitCents);
    }
    map['fictitious'] = Variable<bool>(fictitious);
    if (!nullToAbsent || consentAt != null) {
      map['consent_at'] = Variable<DateTime>(consentAt);
    }
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      name: Value(name),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      creditLimitCents: creditLimitCents == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimitCents),
      fictitious: Value(fictitious),
      consentAt: consentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(consentAt),
    );
  }

  factory CustomerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      note: serializer.fromJson<String?>(json['note']),
      creditLimitCents: serializer.fromJson<int?>(json['creditLimitCents']),
      fictitious: serializer.fromJson<bool>(json['fictitious']),
      consentAt: serializer.fromJson<DateTime?>(json['consentAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'note': serializer.toJson<String?>(note),
      'creditLimitCents': serializer.toJson<int?>(creditLimitCents),
      'fictitious': serializer.toJson<bool>(fictitious),
      'consentAt': serializer.toJson<DateTime?>(consentAt),
    };
  }

  CustomerRow copyWith({
    String? id,
    String? name,
    Value<String?> phone = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<int?> creditLimitCents = const Value.absent(),
    bool? fictitious,
    Value<DateTime?> consentAt = const Value.absent(),
  }) => CustomerRow(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone.present ? phone.value : this.phone,
    note: note.present ? note.value : this.note,
    creditLimitCents: creditLimitCents.present
        ? creditLimitCents.value
        : this.creditLimitCents,
    fictitious: fictitious ?? this.fictitious,
    consentAt: consentAt.present ? consentAt.value : this.consentAt,
  );
  CustomerRow copyWithCompanion(CustomersCompanion data) {
    return CustomerRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      note: data.note.present ? data.note.value : this.note,
      creditLimitCents: data.creditLimitCents.present
          ? data.creditLimitCents.value
          : this.creditLimitCents,
      fictitious: data.fictitious.present
          ? data.fictitious.value
          : this.fictitious,
      consentAt: data.consentAt.present ? data.consentAt.value : this.consentAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('note: $note, ')
          ..write('creditLimitCents: $creditLimitCents, ')
          ..write('fictitious: $fictitious, ')
          ..write('consentAt: $consentAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phone,
    note,
    creditLimitCents,
    fictitious,
    consentAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.note == this.note &&
          other.creditLimitCents == this.creditLimitCents &&
          other.fictitious == this.fictitious &&
          other.consentAt == this.consentAt);
}

class CustomersCompanion extends UpdateCompanion<CustomerRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String?> note;
  final Value<int?> creditLimitCents;
  final Value<bool> fictitious;
  final Value<DateTime?> consentAt;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.note = const Value.absent(),
    this.creditLimitCents = const Value.absent(),
    this.fictitious = const Value.absent(),
    this.consentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.note = const Value.absent(),
    this.creditLimitCents = const Value.absent(),
    this.fictitious = const Value.absent(),
    this.consentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<CustomerRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? note,
    Expression<int>? creditLimitCents,
    Expression<bool>? fictitious,
    Expression<DateTime>? consentAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (note != null) 'note': note,
      if (creditLimitCents != null) 'credit_limit_cents': creditLimitCents,
      if (fictitious != null) 'fictitious': fictitious,
      if (consentAt != null) 'consent_at': consentAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? phone,
    Value<String?>? note,
    Value<int?>? creditLimitCents,
    Value<bool>? fictitious,
    Value<DateTime?>? consentAt,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      note: note ?? this.note,
      creditLimitCents: creditLimitCents ?? this.creditLimitCents,
      fictitious: fictitious ?? this.fictitious,
      consentAt: consentAt ?? this.consentAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (creditLimitCents.present) {
      map['credit_limit_cents'] = Variable<int>(creditLimitCents.value);
    }
    if (fictitious.present) {
      map['fictitious'] = Variable<bool>(fictitious.value);
    }
    if (consentAt.present) {
      map['consent_at'] = Variable<DateTime>(consentAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('note: $note, ')
          ..write('creditLimitCents: $creditLimitCents, ')
          ..write('fictitious: $fictitious, ')
          ..write('consentAt: $consentAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CreditMovementsTable extends CreditMovements
    with TableInfo<$CreditMovementsTable, CreditMovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    kind,
    amountCents,
    date,
    detail,
    saleId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CreditMovementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CreditMovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditMovementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      ),
    );
  }

  @override
  $CreditMovementsTable createAlias(String alias) {
    return $CreditMovementsTable(attachedDatabase, alias);
  }
}

class CreditMovementRow extends DataClass
    implements Insertable<CreditMovementRow> {
  final String id;
  final String customerId;
  final String kind;
  final int amountCents;
  final DateTime date;
  final String? detail;
  final String? saleId;
  const CreditMovementRow({
    required this.id,
    required this.customerId,
    required this.kind,
    required this.amountCents,
    required this.date,
    this.detail,
    this.saleId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['customer_id'] = Variable<String>(customerId);
    map['kind'] = Variable<String>(kind);
    map['amount_cents'] = Variable<int>(amountCents);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    if (!nullToAbsent || saleId != null) {
      map['sale_id'] = Variable<String>(saleId);
    }
    return map;
  }

  CreditMovementsCompanion toCompanion(bool nullToAbsent) {
    return CreditMovementsCompanion(
      id: Value(id),
      customerId: Value(customerId),
      kind: Value(kind),
      amountCents: Value(amountCents),
      date: Value(date),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      saleId: saleId == null && nullToAbsent
          ? const Value.absent()
          : Value(saleId),
    );
  }

  factory CreditMovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditMovementRow(
      id: serializer.fromJson<String>(json['id']),
      customerId: serializer.fromJson<String>(json['customerId']),
      kind: serializer.fromJson<String>(json['kind']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      date: serializer.fromJson<DateTime>(json['date']),
      detail: serializer.fromJson<String?>(json['detail']),
      saleId: serializer.fromJson<String?>(json['saleId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerId': serializer.toJson<String>(customerId),
      'kind': serializer.toJson<String>(kind),
      'amountCents': serializer.toJson<int>(amountCents),
      'date': serializer.toJson<DateTime>(date),
      'detail': serializer.toJson<String?>(detail),
      'saleId': serializer.toJson<String?>(saleId),
    };
  }

  CreditMovementRow copyWith({
    String? id,
    String? customerId,
    String? kind,
    int? amountCents,
    DateTime? date,
    Value<String?> detail = const Value.absent(),
    Value<String?> saleId = const Value.absent(),
  }) => CreditMovementRow(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    kind: kind ?? this.kind,
    amountCents: amountCents ?? this.amountCents,
    date: date ?? this.date,
    detail: detail.present ? detail.value : this.detail,
    saleId: saleId.present ? saleId.value : this.saleId,
  );
  CreditMovementRow copyWithCompanion(CreditMovementsCompanion data) {
    return CreditMovementRow(
      id: data.id.present ? data.id.value : this.id,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      date: data.date.present ? data.date.value : this.date,
      detail: data.detail.present ? data.detail.value : this.detail,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditMovementRow(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('amountCents: $amountCents, ')
          ..write('date: $date, ')
          ..write('detail: $detail, ')
          ..write('saleId: $saleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, customerId, kind, amountCents, date, detail, saleId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditMovementRow &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.kind == this.kind &&
          other.amountCents == this.amountCents &&
          other.date == this.date &&
          other.detail == this.detail &&
          other.saleId == this.saleId);
}

class CreditMovementsCompanion extends UpdateCompanion<CreditMovementRow> {
  final Value<String> id;
  final Value<String> customerId;
  final Value<String> kind;
  final Value<int> amountCents;
  final Value<DateTime> date;
  final Value<String?> detail;
  final Value<String?> saleId;
  final Value<int> rowid;
  const CreditMovementsCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.date = const Value.absent(),
    this.detail = const Value.absent(),
    this.saleId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CreditMovementsCompanion.insert({
    required String id,
    required String customerId,
    required String kind,
    required int amountCents,
    required DateTime date,
    this.detail = const Value.absent(),
    this.saleId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       customerId = Value(customerId),
       kind = Value(kind),
       amountCents = Value(amountCents),
       date = Value(date);
  static Insertable<CreditMovementRow> custom({
    Expression<String>? id,
    Expression<String>? customerId,
    Expression<String>? kind,
    Expression<int>? amountCents,
    Expression<DateTime>? date,
    Expression<String>? detail,
    Expression<String>? saleId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (kind != null) 'kind': kind,
      if (amountCents != null) 'amount_cents': amountCents,
      if (date != null) 'date': date,
      if (detail != null) 'detail': detail,
      if (saleId != null) 'sale_id': saleId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CreditMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? customerId,
    Value<String>? kind,
    Value<int>? amountCents,
    Value<DateTime>? date,
    Value<String?>? detail,
    Value<String?>? saleId,
    Value<int>? rowid,
  }) {
    return CreditMovementsCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      kind: kind ?? this.kind,
      amountCents: amountCents ?? this.amountCents,
      date: date ?? this.date,
      detail: detail ?? this.detail,
      saleId: saleId ?? this.saleId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditMovementsCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('amountCents: $amountCents, ')
          ..write('date: $date, ')
          ..write('detail: $detail, ')
          ..write('saleId: $saleId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EncargosTable extends Encargos
    with TableInfo<$EncargosTable, EncargoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EncargosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<DateTime> due = GeneratedColumn<DateTime>(
    'due',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fictitiousMeta = const VerificationMeta(
    'fictitious',
  );
  @override
  late final GeneratedColumn<bool> fictitious = GeneratedColumn<bool>(
    'fictitious',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fictitious" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _consentAtMeta = const VerificationMeta(
    'consentAt',
  );
  @override
  late final GeneratedColumn<DateTime> consentAt = GeneratedColumn<DateTime>(
    'consent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerName,
    customerId,
    phone,
    createdAt,
    due,
    note,
    status,
    saleId,
    closedAt,
    fictitious,
    consentAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'encargos';
  @override
  VerificationContext validateIntegrity(
    Insertable<EncargoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerNameMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('fictitious')) {
      context.handle(
        _fictitiousMeta,
        fictitious.isAcceptableOrUnknown(data['fictitious']!, _fictitiousMeta),
      );
    }
    if (data.containsKey('consent_at')) {
      context.handle(
        _consentAtMeta,
        consentAt.isAcceptableOrUnknown(data['consent_at']!, _consentAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EncargoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EncargoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      ),
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
      fictitious: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fictitious'],
      )!,
      consentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}consent_at'],
      ),
    );
  }

  @override
  $EncargosTable createAlias(String alias) {
    return $EncargosTable(attachedDatabase, alias);
  }
}

class EncargoRow extends DataClass implements Insertable<EncargoRow> {
  final String id;
  final String customerName;
  final String? customerId;
  final String? phone;
  final DateTime createdAt;
  final DateTime? due;
  final String? note;
  final String status;
  final String? saleId;
  final DateTime? closedAt;
  final bool fictitious;
  final DateTime? consentAt;
  const EncargoRow({
    required this.id,
    required this.customerName,
    this.customerId,
    this.phone,
    required this.createdAt,
    this.due,
    this.note,
    required this.status,
    this.saleId,
    this.closedAt,
    required this.fictitious,
    this.consentAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['customer_name'] = Variable<String>(customerName);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || due != null) {
      map['due'] = Variable<DateTime>(due);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || saleId != null) {
      map['sale_id'] = Variable<String>(saleId);
    }
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    map['fictitious'] = Variable<bool>(fictitious);
    if (!nullToAbsent || consentAt != null) {
      map['consent_at'] = Variable<DateTime>(consentAt);
    }
    return map;
  }

  EncargosCompanion toCompanion(bool nullToAbsent) {
    return EncargosCompanion(
      id: Value(id),
      customerName: Value(customerName),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      createdAt: Value(createdAt),
      due: due == null && nullToAbsent ? const Value.absent() : Value(due),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      status: Value(status),
      saleId: saleId == null && nullToAbsent
          ? const Value.absent()
          : Value(saleId),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      fictitious: Value(fictitious),
      consentAt: consentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(consentAt),
    );
  }

  factory EncargoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EncargoRow(
      id: serializer.fromJson<String>(json['id']),
      customerName: serializer.fromJson<String>(json['customerName']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      phone: serializer.fromJson<String?>(json['phone']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      due: serializer.fromJson<DateTime?>(json['due']),
      note: serializer.fromJson<String?>(json['note']),
      status: serializer.fromJson<String>(json['status']),
      saleId: serializer.fromJson<String?>(json['saleId']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      fictitious: serializer.fromJson<bool>(json['fictitious']),
      consentAt: serializer.fromJson<DateTime?>(json['consentAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerName': serializer.toJson<String>(customerName),
      'customerId': serializer.toJson<String?>(customerId),
      'phone': serializer.toJson<String?>(phone),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'due': serializer.toJson<DateTime?>(due),
      'note': serializer.toJson<String?>(note),
      'status': serializer.toJson<String>(status),
      'saleId': serializer.toJson<String?>(saleId),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'fictitious': serializer.toJson<bool>(fictitious),
      'consentAt': serializer.toJson<DateTime?>(consentAt),
    };
  }

  EncargoRow copyWith({
    String? id,
    String? customerName,
    Value<String?> customerId = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> due = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? status,
    Value<String?> saleId = const Value.absent(),
    Value<DateTime?> closedAt = const Value.absent(),
    bool? fictitious,
    Value<DateTime?> consentAt = const Value.absent(),
  }) => EncargoRow(
    id: id ?? this.id,
    customerName: customerName ?? this.customerName,
    customerId: customerId.present ? customerId.value : this.customerId,
    phone: phone.present ? phone.value : this.phone,
    createdAt: createdAt ?? this.createdAt,
    due: due.present ? due.value : this.due,
    note: note.present ? note.value : this.note,
    status: status ?? this.status,
    saleId: saleId.present ? saleId.value : this.saleId,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    fictitious: fictitious ?? this.fictitious,
    consentAt: consentAt.present ? consentAt.value : this.consentAt,
  );
  EncargoRow copyWithCompanion(EncargosCompanion data) {
    return EncargoRow(
      id: data.id.present ? data.id.value : this.id,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      phone: data.phone.present ? data.phone.value : this.phone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      due: data.due.present ? data.due.value : this.due,
      note: data.note.present ? data.note.value : this.note,
      status: data.status.present ? data.status.value : this.status,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      fictitious: data.fictitious.present
          ? data.fictitious.value
          : this.fictitious,
      consentAt: data.consentAt.present ? data.consentAt.value : this.consentAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EncargoRow(')
          ..write('id: $id, ')
          ..write('customerName: $customerName, ')
          ..write('customerId: $customerId, ')
          ..write('phone: $phone, ')
          ..write('createdAt: $createdAt, ')
          ..write('due: $due, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('saleId: $saleId, ')
          ..write('closedAt: $closedAt, ')
          ..write('fictitious: $fictitious, ')
          ..write('consentAt: $consentAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customerName,
    customerId,
    phone,
    createdAt,
    due,
    note,
    status,
    saleId,
    closedAt,
    fictitious,
    consentAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EncargoRow &&
          other.id == this.id &&
          other.customerName == this.customerName &&
          other.customerId == this.customerId &&
          other.phone == this.phone &&
          other.createdAt == this.createdAt &&
          other.due == this.due &&
          other.note == this.note &&
          other.status == this.status &&
          other.saleId == this.saleId &&
          other.closedAt == this.closedAt &&
          other.fictitious == this.fictitious &&
          other.consentAt == this.consentAt);
}

class EncargosCompanion extends UpdateCompanion<EncargoRow> {
  final Value<String> id;
  final Value<String> customerName;
  final Value<String?> customerId;
  final Value<String?> phone;
  final Value<DateTime> createdAt;
  final Value<DateTime?> due;
  final Value<String?> note;
  final Value<String> status;
  final Value<String?> saleId;
  final Value<DateTime?> closedAt;
  final Value<bool> fictitious;
  final Value<DateTime?> consentAt;
  final Value<int> rowid;
  const EncargosCompanion({
    this.id = const Value.absent(),
    this.customerName = const Value.absent(),
    this.customerId = const Value.absent(),
    this.phone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.due = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.saleId = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.fictitious = const Value.absent(),
    this.consentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EncargosCompanion.insert({
    required String id,
    required String customerName,
    this.customerId = const Value.absent(),
    this.phone = const Value.absent(),
    required DateTime createdAt,
    this.due = const Value.absent(),
    this.note = const Value.absent(),
    required String status,
    this.saleId = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.fictitious = const Value.absent(),
    this.consentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       customerName = Value(customerName),
       createdAt = Value(createdAt),
       status = Value(status);
  static Insertable<EncargoRow> custom({
    Expression<String>? id,
    Expression<String>? customerName,
    Expression<String>? customerId,
    Expression<String>? phone,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? due,
    Expression<String>? note,
    Expression<String>? status,
    Expression<String>? saleId,
    Expression<DateTime>? closedAt,
    Expression<bool>? fictitious,
    Expression<DateTime>? consentAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerName != null) 'customer_name': customerName,
      if (customerId != null) 'customer_id': customerId,
      if (phone != null) 'phone': phone,
      if (createdAt != null) 'created_at': createdAt,
      if (due != null) 'due': due,
      if (note != null) 'note': note,
      if (status != null) 'status': status,
      if (saleId != null) 'sale_id': saleId,
      if (closedAt != null) 'closed_at': closedAt,
      if (fictitious != null) 'fictitious': fictitious,
      if (consentAt != null) 'consent_at': consentAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EncargosCompanion copyWith({
    Value<String>? id,
    Value<String>? customerName,
    Value<String?>? customerId,
    Value<String?>? phone,
    Value<DateTime>? createdAt,
    Value<DateTime?>? due,
    Value<String?>? note,
    Value<String>? status,
    Value<String?>? saleId,
    Value<DateTime?>? closedAt,
    Value<bool>? fictitious,
    Value<DateTime?>? consentAt,
    Value<int>? rowid,
  }) {
    return EncargosCompanion(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerId: customerId ?? this.customerId,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      due: due ?? this.due,
      note: note ?? this.note,
      status: status ?? this.status,
      saleId: saleId ?? this.saleId,
      closedAt: closedAt ?? this.closedAt,
      fictitious: fictitious ?? this.fictitious,
      consentAt: consentAt ?? this.consentAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (due.present) {
      map['due'] = Variable<DateTime>(due.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (fictitious.present) {
      map['fictitious'] = Variable<bool>(fictitious.value);
    }
    if (consentAt.present) {
      map['consent_at'] = Variable<DateTime>(consentAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EncargosCompanion(')
          ..write('id: $id, ')
          ..write('customerName: $customerName, ')
          ..write('customerId: $customerId, ')
          ..write('phone: $phone, ')
          ..write('createdAt: $createdAt, ')
          ..write('due: $due, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('saleId: $saleId, ')
          ..write('closedAt: $closedAt, ')
          ..write('fictitious: $fictitious, ')
          ..write('consentAt: $consentAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EncargoItemsTable extends EncargoItems
    with TableInfo<$EncargoItemsTable, EncargoItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EncargoItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _encargoIdMeta = const VerificationMeta(
    'encargoId',
  );
  @override
  late final GeneratedColumn<String> encargoId = GeneratedColumn<String>(
    'encargo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES encargos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitShortMeta = const VerificationMeta(
    'unitShort',
  );
  @override
  late final GeneratedColumn<String> unitShort = GeneratedColumn<String>(
    'unit_short',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentationIdMeta = const VerificationMeta(
    'presentationId',
  );
  @override
  late final GeneratedColumn<String> presentationId = GeneratedColumn<String>(
    'presentation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<String> typeId = GeneratedColumn<String>(
    'type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    encargoId,
    position,
    name,
    quantity,
    unitShort,
    presentationId,
    typeId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'encargo_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<EncargoItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('encargo_id')) {
      context.handle(
        _encargoIdMeta,
        encargoId.isAcceptableOrUnknown(data['encargo_id']!, _encargoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_encargoIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_short')) {
      context.handle(
        _unitShortMeta,
        unitShort.isAcceptableOrUnknown(data['unit_short']!, _unitShortMeta),
      );
    } else if (isInserting) {
      context.missing(_unitShortMeta);
    }
    if (data.containsKey('presentation_id')) {
      context.handle(
        _presentationIdMeta,
        presentationId.isAcceptableOrUnknown(
          data['presentation_id']!,
          _presentationIdMeta,
        ),
      );
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {encargoId, position};
  @override
  EncargoItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EncargoItemRow(
      encargoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encargo_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      unitShort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_short'],
      )!,
      presentationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentation_id'],
      ),
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_id'],
      ),
    );
  }

  @override
  $EncargoItemsTable createAlias(String alias) {
    return $EncargoItemsTable(attachedDatabase, alias);
  }
}

class EncargoItemRow extends DataClass implements Insertable<EncargoItemRow> {
  final String encargoId;
  final int position;
  final String name;
  final double quantity;
  final String unitShort;
  final String? presentationId;
  final String? typeId;
  const EncargoItemRow({
    required this.encargoId,
    required this.position,
    required this.name,
    required this.quantity,
    required this.unitShort,
    this.presentationId,
    this.typeId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['encargo_id'] = Variable<String>(encargoId);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<double>(quantity);
    map['unit_short'] = Variable<String>(unitShort);
    if (!nullToAbsent || presentationId != null) {
      map['presentation_id'] = Variable<String>(presentationId);
    }
    if (!nullToAbsent || typeId != null) {
      map['type_id'] = Variable<String>(typeId);
    }
    return map;
  }

  EncargoItemsCompanion toCompanion(bool nullToAbsent) {
    return EncargoItemsCompanion(
      encargoId: Value(encargoId),
      position: Value(position),
      name: Value(name),
      quantity: Value(quantity),
      unitShort: Value(unitShort),
      presentationId: presentationId == null && nullToAbsent
          ? const Value.absent()
          : Value(presentationId),
      typeId: typeId == null && nullToAbsent
          ? const Value.absent()
          : Value(typeId),
    );
  }

  factory EncargoItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EncargoItemRow(
      encargoId: serializer.fromJson<String>(json['encargoId']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitShort: serializer.fromJson<String>(json['unitShort']),
      presentationId: serializer.fromJson<String?>(json['presentationId']),
      typeId: serializer.fromJson<String?>(json['typeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'encargoId': serializer.toJson<String>(encargoId),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<double>(quantity),
      'unitShort': serializer.toJson<String>(unitShort),
      'presentationId': serializer.toJson<String?>(presentationId),
      'typeId': serializer.toJson<String?>(typeId),
    };
  }

  EncargoItemRow copyWith({
    String? encargoId,
    int? position,
    String? name,
    double? quantity,
    String? unitShort,
    Value<String?> presentationId = const Value.absent(),
    Value<String?> typeId = const Value.absent(),
  }) => EncargoItemRow(
    encargoId: encargoId ?? this.encargoId,
    position: position ?? this.position,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    unitShort: unitShort ?? this.unitShort,
    presentationId: presentationId.present
        ? presentationId.value
        : this.presentationId,
    typeId: typeId.present ? typeId.value : this.typeId,
  );
  EncargoItemRow copyWithCompanion(EncargoItemsCompanion data) {
    return EncargoItemRow(
      encargoId: data.encargoId.present ? data.encargoId.value : this.encargoId,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitShort: data.unitShort.present ? data.unitShort.value : this.unitShort,
      presentationId: data.presentationId.present
          ? data.presentationId.value
          : this.presentationId,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EncargoItemRow(')
          ..write('encargoId: $encargoId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('unitShort: $unitShort, ')
          ..write('presentationId: $presentationId, ')
          ..write('typeId: $typeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    encargoId,
    position,
    name,
    quantity,
    unitShort,
    presentationId,
    typeId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EncargoItemRow &&
          other.encargoId == this.encargoId &&
          other.position == this.position &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.unitShort == this.unitShort &&
          other.presentationId == this.presentationId &&
          other.typeId == this.typeId);
}

class EncargoItemsCompanion extends UpdateCompanion<EncargoItemRow> {
  final Value<String> encargoId;
  final Value<int> position;
  final Value<String> name;
  final Value<double> quantity;
  final Value<String> unitShort;
  final Value<String?> presentationId;
  final Value<String?> typeId;
  final Value<int> rowid;
  const EncargoItemsCompanion({
    this.encargoId = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitShort = const Value.absent(),
    this.presentationId = const Value.absent(),
    this.typeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EncargoItemsCompanion.insert({
    required String encargoId,
    required int position,
    required String name,
    required double quantity,
    required String unitShort,
    this.presentationId = const Value.absent(),
    this.typeId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : encargoId = Value(encargoId),
       position = Value(position),
       name = Value(name),
       quantity = Value(quantity),
       unitShort = Value(unitShort);
  static Insertable<EncargoItemRow> custom({
    Expression<String>? encargoId,
    Expression<int>? position,
    Expression<String>? name,
    Expression<double>? quantity,
    Expression<String>? unitShort,
    Expression<String>? presentationId,
    Expression<String>? typeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (encargoId != null) 'encargo_id': encargoId,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (unitShort != null) 'unit_short': unitShort,
      if (presentationId != null) 'presentation_id': presentationId,
      if (typeId != null) 'type_id': typeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EncargoItemsCompanion copyWith({
    Value<String>? encargoId,
    Value<int>? position,
    Value<String>? name,
    Value<double>? quantity,
    Value<String>? unitShort,
    Value<String?>? presentationId,
    Value<String?>? typeId,
    Value<int>? rowid,
  }) {
    return EncargoItemsCompanion(
      encargoId: encargoId ?? this.encargoId,
      position: position ?? this.position,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unitShort: unitShort ?? this.unitShort,
      presentationId: presentationId ?? this.presentationId,
      typeId: typeId ?? this.typeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (encargoId.present) {
      map['encargo_id'] = Variable<String>(encargoId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitShort.present) {
      map['unit_short'] = Variable<String>(unitShort.value);
    }
    if (presentationId.present) {
      map['presentation_id'] = Variable<String>(presentationId.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<String>(typeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EncargoItemsCompanion(')
          ..write('encargoId: $encargoId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('unitShort: $unitShort, ')
          ..write('presentationId: $presentationId, ')
          ..write('typeId: $typeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShoppingItemsTable extends ShoppingItems
    with TableInfo<$ShoppingItemsTable, ShoppingItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitShortMeta = const VerificationMeta(
    'unitShort',
  );
  @override
  late final GeneratedColumn<String> unitShort = GeneratedColumn<String>(
    'unit_short',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentationIdMeta = const VerificationMeta(
    'presentationId',
  );
  @override
  late final GeneratedColumn<String> presentationId = GeneratedColumn<String>(
    'presentation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<String> typeId = GeneratedColumn<String>(
    'type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _suggestedMeta = const VerificationMeta(
    'suggested',
  );
  @override
  late final GeneratedColumn<bool> suggested = GeneratedColumn<bool>(
    'suggested',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("suggested" IN (0, 1))',
    ),
  );
  static const VerificationMeta _checkedMeta = const VerificationMeta(
    'checked',
  );
  @override
  late final GeneratedColumn<bool> checked = GeneratedColumn<bool>(
    'checked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("checked" IN (0, 1))',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    position,
    name,
    quantity,
    unitShort,
    presentationId,
    typeId,
    suggested,
    checked,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_short')) {
      context.handle(
        _unitShortMeta,
        unitShort.isAcceptableOrUnknown(data['unit_short']!, _unitShortMeta),
      );
    } else if (isInserting) {
      context.missing(_unitShortMeta);
    }
    if (data.containsKey('presentation_id')) {
      context.handle(
        _presentationIdMeta,
        presentationId.isAcceptableOrUnknown(
          data['presentation_id']!,
          _presentationIdMeta,
        ),
      );
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    }
    if (data.containsKey('suggested')) {
      context.handle(
        _suggestedMeta,
        suggested.isAcceptableOrUnknown(data['suggested']!, _suggestedMeta),
      );
    } else if (isInserting) {
      context.missing(_suggestedMeta);
    }
    if (data.containsKey('checked')) {
      context.handle(
        _checkedMeta,
        checked.isAcceptableOrUnknown(data['checked']!, _checkedMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      unitShort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_short'],
      )!,
      presentationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentation_id'],
      ),
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_id'],
      ),
      suggested: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}suggested'],
      )!,
      checked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}checked'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $ShoppingItemsTable createAlias(String alias) {
    return $ShoppingItemsTable(attachedDatabase, alias);
  }
}

class ShoppingItemRow extends DataClass implements Insertable<ShoppingItemRow> {
  final String id;
  final int position;
  final String name;
  final double quantity;
  final String unitShort;
  final String? presentationId;
  final String? typeId;
  final bool suggested;
  final bool checked;
  final String? note;
  const ShoppingItemRow({
    required this.id,
    required this.position,
    required this.name,
    required this.quantity,
    required this.unitShort,
    this.presentationId,
    this.typeId,
    required this.suggested,
    required this.checked,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<double>(quantity);
    map['unit_short'] = Variable<String>(unitShort);
    if (!nullToAbsent || presentationId != null) {
      map['presentation_id'] = Variable<String>(presentationId);
    }
    if (!nullToAbsent || typeId != null) {
      map['type_id'] = Variable<String>(typeId);
    }
    map['suggested'] = Variable<bool>(suggested);
    map['checked'] = Variable<bool>(checked);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  ShoppingItemsCompanion toCompanion(bool nullToAbsent) {
    return ShoppingItemsCompanion(
      id: Value(id),
      position: Value(position),
      name: Value(name),
      quantity: Value(quantity),
      unitShort: Value(unitShort),
      presentationId: presentationId == null && nullToAbsent
          ? const Value.absent()
          : Value(presentationId),
      typeId: typeId == null && nullToAbsent
          ? const Value.absent()
          : Value(typeId),
      suggested: Value(suggested),
      checked: Value(checked),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory ShoppingItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingItemRow(
      id: serializer.fromJson<String>(json['id']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitShort: serializer.fromJson<String>(json['unitShort']),
      presentationId: serializer.fromJson<String?>(json['presentationId']),
      typeId: serializer.fromJson<String?>(json['typeId']),
      suggested: serializer.fromJson<bool>(json['suggested']),
      checked: serializer.fromJson<bool>(json['checked']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<double>(quantity),
      'unitShort': serializer.toJson<String>(unitShort),
      'presentationId': serializer.toJson<String?>(presentationId),
      'typeId': serializer.toJson<String?>(typeId),
      'suggested': serializer.toJson<bool>(suggested),
      'checked': serializer.toJson<bool>(checked),
      'note': serializer.toJson<String?>(note),
    };
  }

  ShoppingItemRow copyWith({
    String? id,
    int? position,
    String? name,
    double? quantity,
    String? unitShort,
    Value<String?> presentationId = const Value.absent(),
    Value<String?> typeId = const Value.absent(),
    bool? suggested,
    bool? checked,
    Value<String?> note = const Value.absent(),
  }) => ShoppingItemRow(
    id: id ?? this.id,
    position: position ?? this.position,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    unitShort: unitShort ?? this.unitShort,
    presentationId: presentationId.present
        ? presentationId.value
        : this.presentationId,
    typeId: typeId.present ? typeId.value : this.typeId,
    suggested: suggested ?? this.suggested,
    checked: checked ?? this.checked,
    note: note.present ? note.value : this.note,
  );
  ShoppingItemRow copyWithCompanion(ShoppingItemsCompanion data) {
    return ShoppingItemRow(
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitShort: data.unitShort.present ? data.unitShort.value : this.unitShort,
      presentationId: data.presentationId.present
          ? data.presentationId.value
          : this.presentationId,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
      suggested: data.suggested.present ? data.suggested.value : this.suggested,
      checked: data.checked.present ? data.checked.value : this.checked,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingItemRow(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('unitShort: $unitShort, ')
          ..write('presentationId: $presentationId, ')
          ..write('typeId: $typeId, ')
          ..write('suggested: $suggested, ')
          ..write('checked: $checked, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    position,
    name,
    quantity,
    unitShort,
    presentationId,
    typeId,
    suggested,
    checked,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingItemRow &&
          other.id == this.id &&
          other.position == this.position &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.unitShort == this.unitShort &&
          other.presentationId == this.presentationId &&
          other.typeId == this.typeId &&
          other.suggested == this.suggested &&
          other.checked == this.checked &&
          other.note == this.note);
}

class ShoppingItemsCompanion extends UpdateCompanion<ShoppingItemRow> {
  final Value<String> id;
  final Value<int> position;
  final Value<String> name;
  final Value<double> quantity;
  final Value<String> unitShort;
  final Value<String?> presentationId;
  final Value<String?> typeId;
  final Value<bool> suggested;
  final Value<bool> checked;
  final Value<String?> note;
  final Value<int> rowid;
  const ShoppingItemsCompanion({
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitShort = const Value.absent(),
    this.presentationId = const Value.absent(),
    this.typeId = const Value.absent(),
    this.suggested = const Value.absent(),
    this.checked = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShoppingItemsCompanion.insert({
    required String id,
    required int position,
    required String name,
    required double quantity,
    required String unitShort,
    this.presentationId = const Value.absent(),
    this.typeId = const Value.absent(),
    required bool suggested,
    required bool checked,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       position = Value(position),
       name = Value(name),
       quantity = Value(quantity),
       unitShort = Value(unitShort),
       suggested = Value(suggested),
       checked = Value(checked);
  static Insertable<ShoppingItemRow> custom({
    Expression<String>? id,
    Expression<int>? position,
    Expression<String>? name,
    Expression<double>? quantity,
    Expression<String>? unitShort,
    Expression<String>? presentationId,
    Expression<String>? typeId,
    Expression<bool>? suggested,
    Expression<bool>? checked,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (unitShort != null) 'unit_short': unitShort,
      if (presentationId != null) 'presentation_id': presentationId,
      if (typeId != null) 'type_id': typeId,
      if (suggested != null) 'suggested': suggested,
      if (checked != null) 'checked': checked,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShoppingItemsCompanion copyWith({
    Value<String>? id,
    Value<int>? position,
    Value<String>? name,
    Value<double>? quantity,
    Value<String>? unitShort,
    Value<String?>? presentationId,
    Value<String?>? typeId,
    Value<bool>? suggested,
    Value<bool>? checked,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return ShoppingItemsCompanion(
      id: id ?? this.id,
      position: position ?? this.position,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unitShort: unitShort ?? this.unitShort,
      presentationId: presentationId ?? this.presentationId,
      typeId: typeId ?? this.typeId,
      suggested: suggested ?? this.suggested,
      checked: checked ?? this.checked,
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
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitShort.present) {
      map['unit_short'] = Variable<String>(unitShort.value);
    }
    if (presentationId.present) {
      map['presentation_id'] = Variable<String>(presentationId.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<String>(typeId.value);
    }
    if (suggested.present) {
      map['suggested'] = Variable<bool>(suggested.value);
    }
    if (checked.present) {
      map['checked'] = Variable<bool>(checked.value);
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
    return (StringBuffer('ShoppingItemsCompanion(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('unitShort: $unitShort, ')
          ..write('presentationId: $presentationId, ')
          ..write('typeId: $typeId, ')
          ..write('suggested: $suggested, ')
          ..write('checked: $checked, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockOutsTable extends StockOuts
    with TableInfo<$StockOutsTable, StockOutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockOutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentationIdMeta = const VerificationMeta(
    'presentationId',
  );
  @override
  late final GeneratedColumn<String> presentationId = GeneratedColumn<String>(
    'presentation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<String> typeId = GeneratedColumn<String>(
    'type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitShortMeta = const VerificationMeta(
    'unitShort',
  );
  @override
  late final GeneratedColumn<String> unitShort = GeneratedColumn<String>(
    'unit_short',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costCentsMeta = const VerificationMeta(
    'costCents',
  );
  @override
  late final GeneratedColumn<int> costCents = GeneratedColumn<int>(
    'cost_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    presentationId,
    typeId,
    productName,
    unitShort,
    quantity,
    costCents,
    reason,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_outs';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockOutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('presentation_id')) {
      context.handle(
        _presentationIdMeta,
        presentationId.isAcceptableOrUnknown(
          data['presentation_id']!,
          _presentationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presentationIdMeta);
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('unit_short')) {
      context.handle(
        _unitShortMeta,
        unitShort.isAcceptableOrUnknown(data['unit_short']!, _unitShortMeta),
      );
    } else if (isInserting) {
      context.missing(_unitShortMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('cost_cents')) {
      context.handle(
        _costCentsMeta,
        costCents.isAcceptableOrUnknown(data['cost_cents']!, _costCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_costCentsMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockOutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockOutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      presentationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}presentation_id'],
      )!,
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_id'],
      ),
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      unitShort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_short'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      costCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_cents'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $StockOutsTable createAlias(String alias) {
    return $StockOutsTable(attachedDatabase, alias);
  }
}

class StockOutRow extends DataClass implements Insertable<StockOutRow> {
  final String id;
  final DateTime date;
  final String presentationId;
  final String? typeId;
  final String productName;
  final String unitShort;
  final double quantity;
  final int costCents;
  final String reason;
  final String? note;
  const StockOutRow({
    required this.id,
    required this.date,
    required this.presentationId,
    this.typeId,
    required this.productName,
    required this.unitShort,
    required this.quantity,
    required this.costCents,
    required this.reason,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['presentation_id'] = Variable<String>(presentationId);
    if (!nullToAbsent || typeId != null) {
      map['type_id'] = Variable<String>(typeId);
    }
    map['product_name'] = Variable<String>(productName);
    map['unit_short'] = Variable<String>(unitShort);
    map['quantity'] = Variable<double>(quantity);
    map['cost_cents'] = Variable<int>(costCents);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  StockOutsCompanion toCompanion(bool nullToAbsent) {
    return StockOutsCompanion(
      id: Value(id),
      date: Value(date),
      presentationId: Value(presentationId),
      typeId: typeId == null && nullToAbsent
          ? const Value.absent()
          : Value(typeId),
      productName: Value(productName),
      unitShort: Value(unitShort),
      quantity: Value(quantity),
      costCents: Value(costCents),
      reason: Value(reason),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory StockOutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockOutRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      presentationId: serializer.fromJson<String>(json['presentationId']),
      typeId: serializer.fromJson<String?>(json['typeId']),
      productName: serializer.fromJson<String>(json['productName']),
      unitShort: serializer.fromJson<String>(json['unitShort']),
      quantity: serializer.fromJson<double>(json['quantity']),
      costCents: serializer.fromJson<int>(json['costCents']),
      reason: serializer.fromJson<String>(json['reason']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'presentationId': serializer.toJson<String>(presentationId),
      'typeId': serializer.toJson<String?>(typeId),
      'productName': serializer.toJson<String>(productName),
      'unitShort': serializer.toJson<String>(unitShort),
      'quantity': serializer.toJson<double>(quantity),
      'costCents': serializer.toJson<int>(costCents),
      'reason': serializer.toJson<String>(reason),
      'note': serializer.toJson<String?>(note),
    };
  }

  StockOutRow copyWith({
    String? id,
    DateTime? date,
    String? presentationId,
    Value<String?> typeId = const Value.absent(),
    String? productName,
    String? unitShort,
    double? quantity,
    int? costCents,
    String? reason,
    Value<String?> note = const Value.absent(),
  }) => StockOutRow(
    id: id ?? this.id,
    date: date ?? this.date,
    presentationId: presentationId ?? this.presentationId,
    typeId: typeId.present ? typeId.value : this.typeId,
    productName: productName ?? this.productName,
    unitShort: unitShort ?? this.unitShort,
    quantity: quantity ?? this.quantity,
    costCents: costCents ?? this.costCents,
    reason: reason ?? this.reason,
    note: note.present ? note.value : this.note,
  );
  StockOutRow copyWithCompanion(StockOutsCompanion data) {
    return StockOutRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      presentationId: data.presentationId.present
          ? data.presentationId.value
          : this.presentationId,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      unitShort: data.unitShort.present ? data.unitShort.value : this.unitShort,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      costCents: data.costCents.present ? data.costCents.value : this.costCents,
      reason: data.reason.present ? data.reason.value : this.reason,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockOutRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('presentationId: $presentationId, ')
          ..write('typeId: $typeId, ')
          ..write('productName: $productName, ')
          ..write('unitShort: $unitShort, ')
          ..write('quantity: $quantity, ')
          ..write('costCents: $costCents, ')
          ..write('reason: $reason, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    presentationId,
    typeId,
    productName,
    unitShort,
    quantity,
    costCents,
    reason,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockOutRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.presentationId == this.presentationId &&
          other.typeId == this.typeId &&
          other.productName == this.productName &&
          other.unitShort == this.unitShort &&
          other.quantity == this.quantity &&
          other.costCents == this.costCents &&
          other.reason == this.reason &&
          other.note == this.note);
}

class StockOutsCompanion extends UpdateCompanion<StockOutRow> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String> presentationId;
  final Value<String?> typeId;
  final Value<String> productName;
  final Value<String> unitShort;
  final Value<double> quantity;
  final Value<int> costCents;
  final Value<String> reason;
  final Value<String?> note;
  final Value<int> rowid;
  const StockOutsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.presentationId = const Value.absent(),
    this.typeId = const Value.absent(),
    this.productName = const Value.absent(),
    this.unitShort = const Value.absent(),
    this.quantity = const Value.absent(),
    this.costCents = const Value.absent(),
    this.reason = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockOutsCompanion.insert({
    required String id,
    required DateTime date,
    required String presentationId,
    this.typeId = const Value.absent(),
    required String productName,
    required String unitShort,
    required double quantity,
    required int costCents,
    required String reason,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       presentationId = Value(presentationId),
       productName = Value(productName),
       unitShort = Value(unitShort),
       quantity = Value(quantity),
       costCents = Value(costCents),
       reason = Value(reason);
  static Insertable<StockOutRow> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? presentationId,
    Expression<String>? typeId,
    Expression<String>? productName,
    Expression<String>? unitShort,
    Expression<double>? quantity,
    Expression<int>? costCents,
    Expression<String>? reason,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (presentationId != null) 'presentation_id': presentationId,
      if (typeId != null) 'type_id': typeId,
      if (productName != null) 'product_name': productName,
      if (unitShort != null) 'unit_short': unitShort,
      if (quantity != null) 'quantity': quantity,
      if (costCents != null) 'cost_cents': costCents,
      if (reason != null) 'reason': reason,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockOutsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? date,
    Value<String>? presentationId,
    Value<String?>? typeId,
    Value<String>? productName,
    Value<String>? unitShort,
    Value<double>? quantity,
    Value<int>? costCents,
    Value<String>? reason,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return StockOutsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      presentationId: presentationId ?? this.presentationId,
      typeId: typeId ?? this.typeId,
      productName: productName ?? this.productName,
      unitShort: unitShort ?? this.unitShort,
      quantity: quantity ?? this.quantity,
      costCents: costCents ?? this.costCents,
      reason: reason ?? this.reason,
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
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (presentationId.present) {
      map['presentation_id'] = Variable<String>(presentationId.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<String>(typeId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (unitShort.present) {
      map['unit_short'] = Variable<String>(unitShort.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (costCents.present) {
      map['cost_cents'] = Variable<int>(costCents.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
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
    return (StringBuffer('StockOutsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('presentationId: $presentationId, ')
          ..write('typeId: $typeId, ')
          ..write('productName: $productName, ')
          ..write('unitShort: $unitShort, ')
          ..write('quantity: $quantity, ')
          ..write('costCents: $costCents, ')
          ..write('reason: $reason, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashMovesTable extends CashMoves
    with TableInfo<$CashMovesTable, CashMoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashMovesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, kind, amountCents, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashMoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashMoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashMoveRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $CashMovesTable createAlias(String alias) {
    return $CashMovesTable(attachedDatabase, alias);
  }
}

class CashMoveRow extends DataClass implements Insertable<CashMoveRow> {
  final String id;
  final DateTime date;
  final String kind;
  final int amountCents;
  final String? note;
  const CashMoveRow({
    required this.id,
    required this.date,
    required this.kind,
    required this.amountCents,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['kind'] = Variable<String>(kind);
    map['amount_cents'] = Variable<int>(amountCents);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  CashMovesCompanion toCompanion(bool nullToAbsent) {
    return CashMovesCompanion(
      id: Value(id),
      date: Value(date),
      kind: Value(kind),
      amountCents: Value(amountCents),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory CashMoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashMoveRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      kind: serializer.fromJson<String>(json['kind']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'kind': serializer.toJson<String>(kind),
      'amountCents': serializer.toJson<int>(amountCents),
      'note': serializer.toJson<String?>(note),
    };
  }

  CashMoveRow copyWith({
    String? id,
    DateTime? date,
    String? kind,
    int? amountCents,
    Value<String?> note = const Value.absent(),
  }) => CashMoveRow(
    id: id ?? this.id,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    amountCents: amountCents ?? this.amountCents,
    note: note.present ? note.value : this.note,
  );
  CashMoveRow copyWithCompanion(CashMovesCompanion data) {
    return CashMoveRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashMoveRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('amountCents: $amountCents, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, kind, amountCents, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMoveRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.amountCents == this.amountCents &&
          other.note == this.note);
}

class CashMovesCompanion extends UpdateCompanion<CashMoveRow> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String> kind;
  final Value<int> amountCents;
  final Value<String?> note;
  final Value<int> rowid;
  const CashMovesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashMovesCompanion.insert({
    required String id,
    required DateTime date,
    required String kind,
    required int amountCents,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       kind = Value(kind),
       amountCents = Value(amountCents);
  static Insertable<CashMoveRow> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? kind,
    Expression<int>? amountCents,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (amountCents != null) 'amount_cents': amountCents,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashMovesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? date,
    Value<String>? kind,
    Value<int>? amountCents,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return CashMovesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      amountCents: amountCents ?? this.amountCents,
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
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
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
    return (StringBuffer('CashMovesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('amountCents: $amountCents, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashClosesTable extends CashCloses
    with TableInfo<$CashClosesTable, CashCloseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashClosesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromDateMeta = const VerificationMeta(
    'fromDate',
  );
  @override
  late final GeneratedColumn<DateTime> fromDate = GeneratedColumn<DateTime>(
    'from_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingCentsMeta = const VerificationMeta(
    'openingCents',
  );
  @override
  late final GeneratedColumn<int> openingCents = GeneratedColumn<int>(
    'opening_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cashSalesCentsMeta = const VerificationMeta(
    'cashSalesCents',
  );
  @override
  late final GeneratedColumn<int> cashSalesCents = GeneratedColumn<int>(
    'cash_sales_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _abonosCentsMeta = const VerificationMeta(
    'abonosCents',
  );
  @override
  late final GeneratedColumn<int> abonosCents = GeneratedColumn<int>(
    'abonos_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purchasesCentsMeta = const VerificationMeta(
    'purchasesCents',
  );
  @override
  late final GeneratedColumn<int> purchasesCents = GeneratedColumn<int>(
    'purchases_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inCentsMeta = const VerificationMeta(
    'inCents',
  );
  @override
  late final GeneratedColumn<int> inCents = GeneratedColumn<int>(
    'in_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outCentsMeta = const VerificationMeta(
    'outCents',
  );
  @override
  late final GeneratedColumn<int> outCents = GeneratedColumn<int>(
    'out_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countedCentsMeta = const VerificationMeta(
    'countedCents',
  );
  @override
  late final GeneratedColumn<int> countedCents = GeneratedColumn<int>(
    'counted_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leftCentsMeta = const VerificationMeta(
    'leftCents',
  );
  @override
  late final GeneratedColumn<int> leftCents = GeneratedColumn<int>(
    'left_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fromDate,
    closedAt,
    openingCents,
    cashSalesCents,
    abonosCents,
    purchasesCents,
    inCents,
    outCents,
    countedCents,
    leftCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_closes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashCloseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('from_date')) {
      context.handle(
        _fromDateMeta,
        fromDate.isAcceptableOrUnknown(data['from_date']!, _fromDateMeta),
      );
    } else if (isInserting) {
      context.missing(_fromDateMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_closedAtMeta);
    }
    if (data.containsKey('opening_cents')) {
      context.handle(
        _openingCentsMeta,
        openingCents.isAcceptableOrUnknown(
          data['opening_cents']!,
          _openingCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_openingCentsMeta);
    }
    if (data.containsKey('cash_sales_cents')) {
      context.handle(
        _cashSalesCentsMeta,
        cashSalesCents.isAcceptableOrUnknown(
          data['cash_sales_cents']!,
          _cashSalesCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cashSalesCentsMeta);
    }
    if (data.containsKey('abonos_cents')) {
      context.handle(
        _abonosCentsMeta,
        abonosCents.isAcceptableOrUnknown(
          data['abonos_cents']!,
          _abonosCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_abonosCentsMeta);
    }
    if (data.containsKey('purchases_cents')) {
      context.handle(
        _purchasesCentsMeta,
        purchasesCents.isAcceptableOrUnknown(
          data['purchases_cents']!,
          _purchasesCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchasesCentsMeta);
    }
    if (data.containsKey('in_cents')) {
      context.handle(
        _inCentsMeta,
        inCents.isAcceptableOrUnknown(data['in_cents']!, _inCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_inCentsMeta);
    }
    if (data.containsKey('out_cents')) {
      context.handle(
        _outCentsMeta,
        outCents.isAcceptableOrUnknown(data['out_cents']!, _outCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_outCentsMeta);
    }
    if (data.containsKey('counted_cents')) {
      context.handle(
        _countedCentsMeta,
        countedCents.isAcceptableOrUnknown(
          data['counted_cents']!,
          _countedCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countedCentsMeta);
    }
    if (data.containsKey('left_cents')) {
      context.handle(
        _leftCentsMeta,
        leftCents.isAcceptableOrUnknown(data['left_cents']!, _leftCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_leftCentsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashCloseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashCloseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fromDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}from_date'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      )!,
      openingCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_cents'],
      )!,
      cashSalesCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_sales_cents'],
      )!,
      abonosCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}abonos_cents'],
      )!,
      purchasesCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchases_cents'],
      )!,
      inCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}in_cents'],
      )!,
      outCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}out_cents'],
      )!,
      countedCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counted_cents'],
      )!,
      leftCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_cents'],
      )!,
    );
  }

  @override
  $CashClosesTable createAlias(String alias) {
    return $CashClosesTable(attachedDatabase, alias);
  }
}

class CashCloseRow extends DataClass implements Insertable<CashCloseRow> {
  final String id;
  final DateTime fromDate;
  final DateTime closedAt;
  final int openingCents;
  final int cashSalesCents;
  final int abonosCents;
  final int purchasesCents;
  final int inCents;
  final int outCents;
  final int countedCents;
  final int leftCents;
  const CashCloseRow({
    required this.id,
    required this.fromDate,
    required this.closedAt,
    required this.openingCents,
    required this.cashSalesCents,
    required this.abonosCents,
    required this.purchasesCents,
    required this.inCents,
    required this.outCents,
    required this.countedCents,
    required this.leftCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['from_date'] = Variable<DateTime>(fromDate);
    map['closed_at'] = Variable<DateTime>(closedAt);
    map['opening_cents'] = Variable<int>(openingCents);
    map['cash_sales_cents'] = Variable<int>(cashSalesCents);
    map['abonos_cents'] = Variable<int>(abonosCents);
    map['purchases_cents'] = Variable<int>(purchasesCents);
    map['in_cents'] = Variable<int>(inCents);
    map['out_cents'] = Variable<int>(outCents);
    map['counted_cents'] = Variable<int>(countedCents);
    map['left_cents'] = Variable<int>(leftCents);
    return map;
  }

  CashClosesCompanion toCompanion(bool nullToAbsent) {
    return CashClosesCompanion(
      id: Value(id),
      fromDate: Value(fromDate),
      closedAt: Value(closedAt),
      openingCents: Value(openingCents),
      cashSalesCents: Value(cashSalesCents),
      abonosCents: Value(abonosCents),
      purchasesCents: Value(purchasesCents),
      inCents: Value(inCents),
      outCents: Value(outCents),
      countedCents: Value(countedCents),
      leftCents: Value(leftCents),
    );
  }

  factory CashCloseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashCloseRow(
      id: serializer.fromJson<String>(json['id']),
      fromDate: serializer.fromJson<DateTime>(json['fromDate']),
      closedAt: serializer.fromJson<DateTime>(json['closedAt']),
      openingCents: serializer.fromJson<int>(json['openingCents']),
      cashSalesCents: serializer.fromJson<int>(json['cashSalesCents']),
      abonosCents: serializer.fromJson<int>(json['abonosCents']),
      purchasesCents: serializer.fromJson<int>(json['purchasesCents']),
      inCents: serializer.fromJson<int>(json['inCents']),
      outCents: serializer.fromJson<int>(json['outCents']),
      countedCents: serializer.fromJson<int>(json['countedCents']),
      leftCents: serializer.fromJson<int>(json['leftCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fromDate': serializer.toJson<DateTime>(fromDate),
      'closedAt': serializer.toJson<DateTime>(closedAt),
      'openingCents': serializer.toJson<int>(openingCents),
      'cashSalesCents': serializer.toJson<int>(cashSalesCents),
      'abonosCents': serializer.toJson<int>(abonosCents),
      'purchasesCents': serializer.toJson<int>(purchasesCents),
      'inCents': serializer.toJson<int>(inCents),
      'outCents': serializer.toJson<int>(outCents),
      'countedCents': serializer.toJson<int>(countedCents),
      'leftCents': serializer.toJson<int>(leftCents),
    };
  }

  CashCloseRow copyWith({
    String? id,
    DateTime? fromDate,
    DateTime? closedAt,
    int? openingCents,
    int? cashSalesCents,
    int? abonosCents,
    int? purchasesCents,
    int? inCents,
    int? outCents,
    int? countedCents,
    int? leftCents,
  }) => CashCloseRow(
    id: id ?? this.id,
    fromDate: fromDate ?? this.fromDate,
    closedAt: closedAt ?? this.closedAt,
    openingCents: openingCents ?? this.openingCents,
    cashSalesCents: cashSalesCents ?? this.cashSalesCents,
    abonosCents: abonosCents ?? this.abonosCents,
    purchasesCents: purchasesCents ?? this.purchasesCents,
    inCents: inCents ?? this.inCents,
    outCents: outCents ?? this.outCents,
    countedCents: countedCents ?? this.countedCents,
    leftCents: leftCents ?? this.leftCents,
  );
  CashCloseRow copyWithCompanion(CashClosesCompanion data) {
    return CashCloseRow(
      id: data.id.present ? data.id.value : this.id,
      fromDate: data.fromDate.present ? data.fromDate.value : this.fromDate,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      openingCents: data.openingCents.present
          ? data.openingCents.value
          : this.openingCents,
      cashSalesCents: data.cashSalesCents.present
          ? data.cashSalesCents.value
          : this.cashSalesCents,
      abonosCents: data.abonosCents.present
          ? data.abonosCents.value
          : this.abonosCents,
      purchasesCents: data.purchasesCents.present
          ? data.purchasesCents.value
          : this.purchasesCents,
      inCents: data.inCents.present ? data.inCents.value : this.inCents,
      outCents: data.outCents.present ? data.outCents.value : this.outCents,
      countedCents: data.countedCents.present
          ? data.countedCents.value
          : this.countedCents,
      leftCents: data.leftCents.present ? data.leftCents.value : this.leftCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashCloseRow(')
          ..write('id: $id, ')
          ..write('fromDate: $fromDate, ')
          ..write('closedAt: $closedAt, ')
          ..write('openingCents: $openingCents, ')
          ..write('cashSalesCents: $cashSalesCents, ')
          ..write('abonosCents: $abonosCents, ')
          ..write('purchasesCents: $purchasesCents, ')
          ..write('inCents: $inCents, ')
          ..write('outCents: $outCents, ')
          ..write('countedCents: $countedCents, ')
          ..write('leftCents: $leftCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fromDate,
    closedAt,
    openingCents,
    cashSalesCents,
    abonosCents,
    purchasesCents,
    inCents,
    outCents,
    countedCents,
    leftCents,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashCloseRow &&
          other.id == this.id &&
          other.fromDate == this.fromDate &&
          other.closedAt == this.closedAt &&
          other.openingCents == this.openingCents &&
          other.cashSalesCents == this.cashSalesCents &&
          other.abonosCents == this.abonosCents &&
          other.purchasesCents == this.purchasesCents &&
          other.inCents == this.inCents &&
          other.outCents == this.outCents &&
          other.countedCents == this.countedCents &&
          other.leftCents == this.leftCents);
}

class CashClosesCompanion extends UpdateCompanion<CashCloseRow> {
  final Value<String> id;
  final Value<DateTime> fromDate;
  final Value<DateTime> closedAt;
  final Value<int> openingCents;
  final Value<int> cashSalesCents;
  final Value<int> abonosCents;
  final Value<int> purchasesCents;
  final Value<int> inCents;
  final Value<int> outCents;
  final Value<int> countedCents;
  final Value<int> leftCents;
  final Value<int> rowid;
  const CashClosesCompanion({
    this.id = const Value.absent(),
    this.fromDate = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.openingCents = const Value.absent(),
    this.cashSalesCents = const Value.absent(),
    this.abonosCents = const Value.absent(),
    this.purchasesCents = const Value.absent(),
    this.inCents = const Value.absent(),
    this.outCents = const Value.absent(),
    this.countedCents = const Value.absent(),
    this.leftCents = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashClosesCompanion.insert({
    required String id,
    required DateTime fromDate,
    required DateTime closedAt,
    required int openingCents,
    required int cashSalesCents,
    required int abonosCents,
    required int purchasesCents,
    required int inCents,
    required int outCents,
    required int countedCents,
    required int leftCents,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fromDate = Value(fromDate),
       closedAt = Value(closedAt),
       openingCents = Value(openingCents),
       cashSalesCents = Value(cashSalesCents),
       abonosCents = Value(abonosCents),
       purchasesCents = Value(purchasesCents),
       inCents = Value(inCents),
       outCents = Value(outCents),
       countedCents = Value(countedCents),
       leftCents = Value(leftCents);
  static Insertable<CashCloseRow> custom({
    Expression<String>? id,
    Expression<DateTime>? fromDate,
    Expression<DateTime>? closedAt,
    Expression<int>? openingCents,
    Expression<int>? cashSalesCents,
    Expression<int>? abonosCents,
    Expression<int>? purchasesCents,
    Expression<int>? inCents,
    Expression<int>? outCents,
    Expression<int>? countedCents,
    Expression<int>? leftCents,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromDate != null) 'from_date': fromDate,
      if (closedAt != null) 'closed_at': closedAt,
      if (openingCents != null) 'opening_cents': openingCents,
      if (cashSalesCents != null) 'cash_sales_cents': cashSalesCents,
      if (abonosCents != null) 'abonos_cents': abonosCents,
      if (purchasesCents != null) 'purchases_cents': purchasesCents,
      if (inCents != null) 'in_cents': inCents,
      if (outCents != null) 'out_cents': outCents,
      if (countedCents != null) 'counted_cents': countedCents,
      if (leftCents != null) 'left_cents': leftCents,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashClosesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? fromDate,
    Value<DateTime>? closedAt,
    Value<int>? openingCents,
    Value<int>? cashSalesCents,
    Value<int>? abonosCents,
    Value<int>? purchasesCents,
    Value<int>? inCents,
    Value<int>? outCents,
    Value<int>? countedCents,
    Value<int>? leftCents,
    Value<int>? rowid,
  }) {
    return CashClosesCompanion(
      id: id ?? this.id,
      fromDate: fromDate ?? this.fromDate,
      closedAt: closedAt ?? this.closedAt,
      openingCents: openingCents ?? this.openingCents,
      cashSalesCents: cashSalesCents ?? this.cashSalesCents,
      abonosCents: abonosCents ?? this.abonosCents,
      purchasesCents: purchasesCents ?? this.purchasesCents,
      inCents: inCents ?? this.inCents,
      outCents: outCents ?? this.outCents,
      countedCents: countedCents ?? this.countedCents,
      leftCents: leftCents ?? this.leftCents,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fromDate.present) {
      map['from_date'] = Variable<DateTime>(fromDate.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (openingCents.present) {
      map['opening_cents'] = Variable<int>(openingCents.value);
    }
    if (cashSalesCents.present) {
      map['cash_sales_cents'] = Variable<int>(cashSalesCents.value);
    }
    if (abonosCents.present) {
      map['abonos_cents'] = Variable<int>(abonosCents.value);
    }
    if (purchasesCents.present) {
      map['purchases_cents'] = Variable<int>(purchasesCents.value);
    }
    if (inCents.present) {
      map['in_cents'] = Variable<int>(inCents.value);
    }
    if (outCents.present) {
      map['out_cents'] = Variable<int>(outCents.value);
    }
    if (countedCents.present) {
      map['counted_cents'] = Variable<int>(countedCents.value);
    }
    if (leftCents.present) {
      map['left_cents'] = Variable<int>(leftCents.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashClosesCompanion(')
          ..write('id: $id, ')
          ..write('fromDate: $fromDate, ')
          ..write('closedAt: $closedAt, ')
          ..write('openingCents: $openingCents, ')
          ..write('cashSalesCents: $cashSalesCents, ')
          ..write('abonosCents: $abonosCents, ')
          ..write('purchasesCents: $purchasesCents, ')
          ..write('inCents: $inCents, ')
          ..write('outCents: $outCents, ')
          ..write('countedCents: $countedCents, ')
          ..write('leftCents: $leftCents, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$CaseritoDatabase extends GeneratedDatabase {
  _$CaseritoDatabase(QueryExecutor e) : super(e);
  $CaseritoDatabaseManager get managers => $CaseritoDatabaseManager(this);
  late final $ProductTypesTable productTypes = $ProductTypesTable(this);
  late final $PresentationsTable presentations = $PresentationsTable(this);
  late final $LotsTable lots = $LotsTable(this);
  late final $PurchasesTable purchases = $PurchasesTable(this);
  late final $PurchaseLinesTable purchaseLines = $PurchaseLinesTable(this);
  late final $SalesTable sales = $SalesTable(this);
  late final $SaleLinesTable saleLines = $SaleLinesTable(this);
  late final $SaleLotTakesTable saleLotTakes = $SaleLotTakesTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $CreditMovementsTable creditMovements = $CreditMovementsTable(
    this,
  );
  late final $EncargosTable encargos = $EncargosTable(this);
  late final $EncargoItemsTable encargoItems = $EncargoItemsTable(this);
  late final $ShoppingItemsTable shoppingItems = $ShoppingItemsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $StockOutsTable stockOuts = $StockOutsTable(this);
  late final $CashMovesTable cashMoves = $CashMovesTable(this);
  late final $CashClosesTable cashCloses = $CashClosesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    productTypes,
    presentations,
    lots,
    purchases,
    purchaseLines,
    sales,
    saleLines,
    saleLotTakes,
    customers,
    creditMovements,
    encargos,
    encargoItems,
    shoppingItems,
    settings,
    stockOuts,
    cashMoves,
    cashCloses,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_types',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('presentations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'purchases',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('purchase_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sale_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sale_lot_takes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'customers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('credit_movements', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'encargos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('encargo_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProductTypesTableCreateCompanionBuilder =
    ProductTypesCompanion Function({
      required String id,
      required String name,
      required String category,
      Value<String?> art,
      Value<String?> imagePath,
      Value<bool> fictitious,
      Value<int> position,
      Value<String?> expiryKind,
      Value<int?> shelfLifeDays,
      Value<int?> alertDays,
      Value<int> rowid,
    });
typedef $$ProductTypesTableUpdateCompanionBuilder =
    ProductTypesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> category,
      Value<String?> art,
      Value<String?> imagePath,
      Value<bool> fictitious,
      Value<int> position,
      Value<String?> expiryKind,
      Value<int?> shelfLifeDays,
      Value<int?> alertDays,
      Value<int> rowid,
    });

final class $$ProductTypesTableReferences
    extends
        BaseReferences<_$CaseritoDatabase, $ProductTypesTable, ProductTypeRow> {
  $$ProductTypesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PresentationsTable, List<PresentationRow>>
  _presentationsRefsTable(_$CaseritoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.presentations,
        aliasName: 'product_types__id__presentations__type_id',
      );

  $$PresentationsTableProcessedTableManager get presentationsRefs {
    final manager = $$PresentationsTableTableManager(
      $_db,
      $_db.presentations,
    ).filter((f) => f.typeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_presentationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductTypesTableFilterComposer
    extends Composer<_$CaseritoDatabase, $ProductTypesTable> {
  $$ProductTypesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fictitious => $composableBuilder(
    column: $table.fictitious,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryKind => $composableBuilder(
    column: $table.expiryKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shelfLifeDays => $composableBuilder(
    column: $table.shelfLifeDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alertDays => $composableBuilder(
    column: $table.alertDays,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> presentationsRefs(
    Expression<bool> Function($$PresentationsTableFilterComposer f) f,
  ) {
    final $$PresentationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.presentations,
      getReferencedColumn: (t) => t.typeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PresentationsTableFilterComposer(
            $db: $db,
            $table: $db.presentations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductTypesTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $ProductTypesTable> {
  $$ProductTypesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fictitious => $composableBuilder(
    column: $table.fictitious,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryKind => $composableBuilder(
    column: $table.expiryKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shelfLifeDays => $composableBuilder(
    column: $table.shelfLifeDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alertDays => $composableBuilder(
    column: $table.alertDays,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductTypesTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $ProductTypesTable> {
  $$ProductTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get art =>
      $composableBuilder(column: $table.art, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get fictitious => $composableBuilder(
    column: $table.fictitious,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get expiryKind => $composableBuilder(
    column: $table.expiryKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shelfLifeDays => $composableBuilder(
    column: $table.shelfLifeDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get alertDays =>
      $composableBuilder(column: $table.alertDays, builder: (column) => column);

  Expression<T> presentationsRefs<T extends Object>(
    Expression<T> Function($$PresentationsTableAnnotationComposer a) f,
  ) {
    final $$PresentationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.presentations,
      getReferencedColumn: (t) => t.typeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PresentationsTableAnnotationComposer(
            $db: $db,
            $table: $db.presentations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductTypesTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $ProductTypesTable,
          ProductTypeRow,
          $$ProductTypesTableFilterComposer,
          $$ProductTypesTableOrderingComposer,
          $$ProductTypesTableAnnotationComposer,
          $$ProductTypesTableCreateCompanionBuilder,
          $$ProductTypesTableUpdateCompanionBuilder,
          (ProductTypeRow, $$ProductTypesTableReferences),
          ProductTypeRow,
          PrefetchHooks Function({bool presentationsRefs})
        > {
  $$ProductTypesTableTableManager(
    _$CaseritoDatabase db,
    $ProductTypesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> art = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> fictitious = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> expiryKind = const Value.absent(),
                Value<int?> shelfLifeDays = const Value.absent(),
                Value<int?> alertDays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductTypesCompanion(
                id: id,
                name: name,
                category: category,
                art: art,
                imagePath: imagePath,
                fictitious: fictitious,
                position: position,
                expiryKind: expiryKind,
                shelfLifeDays: shelfLifeDays,
                alertDays: alertDays,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String category,
                Value<String?> art = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<bool> fictitious = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> expiryKind = const Value.absent(),
                Value<int?> shelfLifeDays = const Value.absent(),
                Value<int?> alertDays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductTypesCompanion.insert(
                id: id,
                name: name,
                category: category,
                art: art,
                imagePath: imagePath,
                fictitious: fictitious,
                position: position,
                expiryKind: expiryKind,
                shelfLifeDays: shelfLifeDays,
                alertDays: alertDays,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductTypesTable, ProductTypeRow>(table),
                  $$ProductTypesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({presentationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (presentationsRefs) db.presentations,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (presentationsRefs)
                    await $_getPrefetchedDataByColumns<
                      ProductTypeRow,
                      $ProductTypesTable,
                      PresentationRow,
                      $PresentationsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ProductTypesTableReferences
                          ._presentationsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ProductTypesTableReferences(
                            db,
                            table,
                            p0,
                          ).presentationsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'type_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProductTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $ProductTypesTable,
      ProductTypeRow,
      $$ProductTypesTableFilterComposer,
      $$ProductTypesTableOrderingComposer,
      $$ProductTypesTableAnnotationComposer,
      $$ProductTypesTableCreateCompanionBuilder,
      $$ProductTypesTableUpdateCompanionBuilder,
      (ProductTypeRow, $$ProductTypesTableReferences),
      ProductTypeRow,
      PrefetchHooks Function({bool presentationsRefs})
    >;
typedef $$PresentationsTableCreateCompanionBuilder =
    PresentationsCompanion Function({
      required String id,
      required String typeId,
      required String label,
      required String unit,
      required int priceCents,
      required double stock,
      required double minStock,
      Value<String?> barcode,
      Value<DateTime?> nearestExpiry,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$PresentationsTableUpdateCompanionBuilder =
    PresentationsCompanion Function({
      Value<String> id,
      Value<String> typeId,
      Value<String> label,
      Value<String> unit,
      Value<int> priceCents,
      Value<double> stock,
      Value<double> minStock,
      Value<String?> barcode,
      Value<DateTime?> nearestExpiry,
      Value<int> position,
      Value<int> rowid,
    });

final class $$PresentationsTableReferences
    extends
        BaseReferences<
          _$CaseritoDatabase,
          $PresentationsTable,
          PresentationRow
        > {
  $$PresentationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductTypesTable _typeIdTable(_$CaseritoDatabase db) =>
      db.productTypes.createAlias('presentations__type_id__product_types__id');

  $$ProductTypesTableProcessedTableManager get typeId {
    final $_column = $_itemColumn<String>('type_id')!;

    final manager = $$ProductTypesTableTableManager(
      $_db,
      $_db.productTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_typeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PresentationsTableFilterComposer
    extends Composer<_$CaseritoDatabase, $PresentationsTable> {
  $$PresentationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceCents => $composableBuilder(
    column: $table.priceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minStock => $composableBuilder(
    column: $table.minStock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nearestExpiry => $composableBuilder(
    column: $table.nearestExpiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductTypesTableFilterComposer get typeId {
    final $$ProductTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.productTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductTypesTableFilterComposer(
            $db: $db,
            $table: $db.productTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PresentationsTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $PresentationsTable> {
  $$PresentationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceCents => $composableBuilder(
    column: $table.priceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minStock => $composableBuilder(
    column: $table.minStock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nearestExpiry => $composableBuilder(
    column: $table.nearestExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductTypesTableOrderingComposer get typeId {
    final $$ProductTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.productTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductTypesTableOrderingComposer(
            $db: $db,
            $table: $db.productTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PresentationsTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $PresentationsTable> {
  $$PresentationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get priceCents => $composableBuilder(
    column: $table.priceCents,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stock =>
      $composableBuilder(column: $table.stock, builder: (column) => column);

  GeneratedColumn<double> get minStock =>
      $composableBuilder(column: $table.minStock, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<DateTime> get nearestExpiry => $composableBuilder(
    column: $table.nearestExpiry,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$ProductTypesTableAnnotationComposer get typeId {
    final $$ProductTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.productTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.productTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PresentationsTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $PresentationsTable,
          PresentationRow,
          $$PresentationsTableFilterComposer,
          $$PresentationsTableOrderingComposer,
          $$PresentationsTableAnnotationComposer,
          $$PresentationsTableCreateCompanionBuilder,
          $$PresentationsTableUpdateCompanionBuilder,
          (PresentationRow, $$PresentationsTableReferences),
          PresentationRow,
          PrefetchHooks Function({bool typeId})
        > {
  $$PresentationsTableTableManager(
    _$CaseritoDatabase db,
    $PresentationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PresentationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PresentationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PresentationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> typeId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> priceCents = const Value.absent(),
                Value<double> stock = const Value.absent(),
                Value<double> minStock = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<DateTime?> nearestExpiry = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PresentationsCompanion(
                id: id,
                typeId: typeId,
                label: label,
                unit: unit,
                priceCents: priceCents,
                stock: stock,
                minStock: minStock,
                barcode: barcode,
                nearestExpiry: nearestExpiry,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String typeId,
                required String label,
                required String unit,
                required int priceCents,
                required double stock,
                required double minStock,
                Value<String?> barcode = const Value.absent(),
                Value<DateTime?> nearestExpiry = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PresentationsCompanion.insert(
                id: id,
                typeId: typeId,
                label: label,
                unit: unit,
                priceCents: priceCents,
                stock: stock,
                minStock: minStock,
                barcode: barcode,
                nearestExpiry: nearestExpiry,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PresentationsTable, PresentationRow>(table),
                  $$PresentationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({typeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (typeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.typeId,
                        referencedTable: $$PresentationsTableReferences
                            ._typeIdTable(db),
                        referencedColumn: $$PresentationsTableReferences
                            ._typeIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PresentationsTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $PresentationsTable,
      PresentationRow,
      $$PresentationsTableFilterComposer,
      $$PresentationsTableOrderingComposer,
      $$PresentationsTableAnnotationComposer,
      $$PresentationsTableCreateCompanionBuilder,
      $$PresentationsTableUpdateCompanionBuilder,
      (PresentationRow, $$PresentationsTableReferences),
      PresentationRow,
      PrefetchHooks Function({bool typeId})
    >;
typedef $$LotsTableCreateCompanionBuilder = LotsCompanion Function({
  required String id,
  required String presentationId,
  required double quantity,
  required double remaining,
  required int unitCostCents,
  required DateTime receivedAt,
  Value<DateTime?> expiry,
  Value<String?> purchaseId,
  Value<double?> tolerance,
  Value<int> rowid,
});
typedef $$LotsTableUpdateCompanionBuilder = LotsCompanion Function({
  Value<String> id,
  Value<String> presentationId,
  Value<double> quantity,
  Value<double> remaining,
  Value<int> unitCostCents,
  Value<DateTime> receivedAt,
  Value<DateTime?> expiry,
  Value<String?> purchaseId,
  Value<double?> tolerance,
  Value<int> rowid,
});

class $$LotsTableFilterComposer
    extends Composer<_$CaseritoDatabase, $LotsTable> {
  $$LotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get remaining => $composableBuilder(
    column: $table.remaining,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCostCents => $composableBuilder(
    column: $table.unitCostCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiry => $composableBuilder(
    column: $table.expiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tolerance => $composableBuilder(
    column: $table.tolerance,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LotsTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $LotsTable> {
  $$LotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get remaining => $composableBuilder(
    column: $table.remaining,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCostCents => $composableBuilder(
    column: $table.unitCostCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiry => $composableBuilder(
    column: $table.expiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tolerance => $composableBuilder(
    column: $table.tolerance,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LotsTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $LotsTable> {
  $$LotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get remaining =>
      $composableBuilder(column: $table.remaining, builder: (column) => column);

  GeneratedColumn<int> get unitCostCents => $composableBuilder(
    column: $table.unitCostCents,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiry =>
      $composableBuilder(column: $table.expiry, builder: (column) => column);

  GeneratedColumn<String> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get tolerance =>
      $composableBuilder(column: $table.tolerance, builder: (column) => column);
}

class $$LotsTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $LotsTable,
          LotRow,
          $$LotsTableFilterComposer,
          $$LotsTableOrderingComposer,
          $$LotsTableAnnotationComposer,
          $$LotsTableCreateCompanionBuilder,
          $$LotsTableUpdateCompanionBuilder,
          (LotRow, BaseReferences<_$CaseritoDatabase, $LotsTable, LotRow>),
          LotRow,
          PrefetchHooks Function()
        > {
  $$LotsTableTableManager(_$CaseritoDatabase db, $LotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> presentationId = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double> remaining = const Value.absent(),
                Value<int> unitCostCents = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<DateTime?> expiry = const Value.absent(),
                Value<String?> purchaseId = const Value.absent(),
                Value<double?> tolerance = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotsCompanion(
                id: id,
                presentationId: presentationId,
                quantity: quantity,
                remaining: remaining,
                unitCostCents: unitCostCents,
                receivedAt: receivedAt,
                expiry: expiry,
                purchaseId: purchaseId,
                tolerance: tolerance,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String presentationId,
                required double quantity,
                required double remaining,
                required int unitCostCents,
                required DateTime receivedAt,
                Value<DateTime?> expiry = const Value.absent(),
                Value<String?> purchaseId = const Value.absent(),
                Value<double?> tolerance = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotsCompanion.insert(
                id: id,
                presentationId: presentationId,
                quantity: quantity,
                remaining: remaining,
                unitCostCents: unitCostCents,
                receivedAt: receivedAt,
                expiry: expiry,
                purchaseId: purchaseId,
                tolerance: tolerance,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LotsTable, LotRow>(table),
                  BaseReferences<_$CaseritoDatabase, $LotsTable, LotRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LotsTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $LotsTable,
      LotRow,
      $$LotsTableFilterComposer,
      $$LotsTableOrderingComposer,
      $$LotsTableAnnotationComposer,
      $$LotsTableCreateCompanionBuilder,
      $$LotsTableUpdateCompanionBuilder,
      (LotRow, BaseReferences<_$CaseritoDatabase, $LotsTable, LotRow>),
      LotRow,
      PrefetchHooks Function()
    >;
typedef $$PurchasesTableCreateCompanionBuilder = PurchasesCompanion Function({
  required String id,
  required DateTime date,
  Value<String?> supplier,
  Value<int> rowid,
});
typedef $$PurchasesTableUpdateCompanionBuilder = PurchasesCompanion Function({
  Value<String> id,
  Value<DateTime> date,
  Value<String?> supplier,
  Value<int> rowid,
});

final class $$PurchasesTableReferences
    extends BaseReferences<_$CaseritoDatabase, $PurchasesTable, PurchaseRow> {
  $$PurchasesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PurchaseLinesTable, List<PurchaseLineRow>>
  _purchaseLinesRefsTable(_$CaseritoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.purchaseLines,
        aliasName: 'purchases__id__purchase_lines__purchase_id',
      );

  $$PurchaseLinesTableProcessedTableManager get purchaseLinesRefs {
    final manager = $$PurchaseLinesTableTableManager(
      $_db,
      $_db.purchaseLines,
    ).filter((f) => f.purchaseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_purchaseLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PurchasesTableFilterComposer
    extends Composer<_$CaseritoDatabase, $PurchasesTable> {
  $$PurchasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> purchaseLinesRefs(
    Expression<bool> Function($$PurchaseLinesTableFilterComposer f) f,
  ) {
    final $$PurchaseLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseLines,
      getReferencedColumn: (t) => t.purchaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseLinesTableFilterComposer(
            $db: $db,
            $table: $db.purchaseLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PurchasesTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $PurchasesTable> {
  $$PurchasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplier => $composableBuilder(
    column: $table.supplier,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchasesTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $PurchasesTable> {
  $$PurchasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get supplier =>
      $composableBuilder(column: $table.supplier, builder: (column) => column);

  Expression<T> purchaseLinesRefs<T extends Object>(
    Expression<T> Function($$PurchaseLinesTableAnnotationComposer a) f,
  ) {
    final $$PurchaseLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.purchaseLines,
      getReferencedColumn: (t) => t.purchaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchaseLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.purchaseLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PurchasesTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $PurchasesTable,
          PurchaseRow,
          $$PurchasesTableFilterComposer,
          $$PurchasesTableOrderingComposer,
          $$PurchasesTableAnnotationComposer,
          $$PurchasesTableCreateCompanionBuilder,
          $$PurchasesTableUpdateCompanionBuilder,
          (PurchaseRow, $$PurchasesTableReferences),
          PurchaseRow,
          PrefetchHooks Function({bool purchaseLinesRefs})
        > {
  $$PurchasesTableTableManager(_$CaseritoDatabase db, $PurchasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> supplier = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchasesCompanion(
                id: id,
                date: date,
                supplier: supplier,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime date,
                Value<String?> supplier = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchasesCompanion.insert(
                id: id,
                date: date,
                supplier: supplier,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchasesTable, PurchaseRow>(table),
                  $$PurchasesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({purchaseLinesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (purchaseLinesRefs) db.purchaseLines,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (purchaseLinesRefs)
                    await $_getPrefetchedDataByColumns<
                      PurchaseRow,
                      $PurchasesTable,
                      PurchaseLineRow,
                      $PurchaseLinesTable
                    >(
                      currentTable: table,
                      referencedTable: $$PurchasesTableReferences
                          ._purchaseLinesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PurchasesTableReferences(
                            db,
                            table,
                            p0,
                          ).purchaseLinesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'purchase_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PurchasesTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $PurchasesTable,
      PurchaseRow,
      $$PurchasesTableFilterComposer,
      $$PurchasesTableOrderingComposer,
      $$PurchasesTableAnnotationComposer,
      $$PurchasesTableCreateCompanionBuilder,
      $$PurchasesTableUpdateCompanionBuilder,
      (PurchaseRow, $$PurchasesTableReferences),
      PurchaseRow,
      PrefetchHooks Function({bool purchaseLinesRefs})
    >;
typedef $$PurchaseLinesTableCreateCompanionBuilder =
    PurchaseLinesCompanion Function({
      required String purchaseId,
      required int position,
      required String presentationId,
      required String productName,
      required String purchaseUnit,
      required double factor,
      required double purchaseQuantity,
      required int totalCostCents,
      required String saleUnitShort,
      Value<DateTime?> expiry,
      Value<int> rowid,
    });
typedef $$PurchaseLinesTableUpdateCompanionBuilder =
    PurchaseLinesCompanion Function({
      Value<String> purchaseId,
      Value<int> position,
      Value<String> presentationId,
      Value<String> productName,
      Value<String> purchaseUnit,
      Value<double> factor,
      Value<double> purchaseQuantity,
      Value<int> totalCostCents,
      Value<String> saleUnitShort,
      Value<DateTime?> expiry,
      Value<int> rowid,
    });

final class $$PurchaseLinesTableReferences
    extends
        BaseReferences<
          _$CaseritoDatabase,
          $PurchaseLinesTable,
          PurchaseLineRow
        > {
  $$PurchaseLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PurchasesTable _purchaseIdTable(_$CaseritoDatabase db) =>
      db.purchases.createAlias('purchase_lines__purchase_id__purchases__id');

  $$PurchasesTableProcessedTableManager get purchaseId {
    final $_column = $_itemColumn<String>('purchase_id')!;

    final manager = $$PurchasesTableTableManager(
      $_db,
      $_db.purchases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_purchaseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PurchaseLinesTableFilterComposer
    extends Composer<_$CaseritoDatabase, $PurchaseLinesTable> {
  $$PurchaseLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchaseUnit => $composableBuilder(
    column: $table.purchaseUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get purchaseQuantity => $composableBuilder(
    column: $table.purchaseQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCostCents => $composableBuilder(
    column: $table.totalCostCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saleUnitShort => $composableBuilder(
    column: $table.saleUnitShort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiry => $composableBuilder(
    column: $table.expiry,
    builder: (column) => ColumnFilters(column),
  );

  $$PurchasesTableFilterComposer get purchaseId {
    final $$PurchasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableFilterComposer(
            $db: $db,
            $table: $db.purchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseLinesTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $PurchaseLinesTable> {
  $$PurchaseLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchaseUnit => $composableBuilder(
    column: $table.purchaseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get purchaseQuantity => $composableBuilder(
    column: $table.purchaseQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCostCents => $composableBuilder(
    column: $table.totalCostCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saleUnitShort => $composableBuilder(
    column: $table.saleUnitShort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiry => $composableBuilder(
    column: $table.expiry,
    builder: (column) => ColumnOrderings(column),
  );

  $$PurchasesTableOrderingComposer get purchaseId {
    final $$PurchasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableOrderingComposer(
            $db: $db,
            $table: $db.purchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseLinesTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $PurchaseLinesTable> {
  $$PurchaseLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purchaseUnit => $composableBuilder(
    column: $table.purchaseUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get factor =>
      $composableBuilder(column: $table.factor, builder: (column) => column);

  GeneratedColumn<double> get purchaseQuantity => $composableBuilder(
    column: $table.purchaseQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCostCents => $composableBuilder(
    column: $table.totalCostCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get saleUnitShort => $composableBuilder(
    column: $table.saleUnitShort,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiry =>
      $composableBuilder(column: $table.expiry, builder: (column) => column);

  $$PurchasesTableAnnotationComposer get purchaseId {
    final $$PurchasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.purchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PurchasesTableAnnotationComposer(
            $db: $db,
            $table: $db.purchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PurchaseLinesTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $PurchaseLinesTable,
          PurchaseLineRow,
          $$PurchaseLinesTableFilterComposer,
          $$PurchaseLinesTableOrderingComposer,
          $$PurchaseLinesTableAnnotationComposer,
          $$PurchaseLinesTableCreateCompanionBuilder,
          $$PurchaseLinesTableUpdateCompanionBuilder,
          (PurchaseLineRow, $$PurchaseLinesTableReferences),
          PurchaseLineRow,
          PrefetchHooks Function({bool purchaseId})
        > {
  $$PurchaseLinesTableTableManager(
    _$CaseritoDatabase db,
    $PurchaseLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchaseLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> purchaseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> presentationId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String> purchaseUnit = const Value.absent(),
                Value<double> factor = const Value.absent(),
                Value<double> purchaseQuantity = const Value.absent(),
                Value<int> totalCostCents = const Value.absent(),
                Value<String> saleUnitShort = const Value.absent(),
                Value<DateTime?> expiry = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchaseLinesCompanion(
                purchaseId: purchaseId,
                position: position,
                presentationId: presentationId,
                productName: productName,
                purchaseUnit: purchaseUnit,
                factor: factor,
                purchaseQuantity: purchaseQuantity,
                totalCostCents: totalCostCents,
                saleUnitShort: saleUnitShort,
                expiry: expiry,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String purchaseId,
                required int position,
                required String presentationId,
                required String productName,
                required String purchaseUnit,
                required double factor,
                required double purchaseQuantity,
                required int totalCostCents,
                required String saleUnitShort,
                Value<DateTime?> expiry = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PurchaseLinesCompanion.insert(
                purchaseId: purchaseId,
                position: position,
                presentationId: presentationId,
                productName: productName,
                purchaseUnit: purchaseUnit,
                factor: factor,
                purchaseQuantity: purchaseQuantity,
                totalCostCents: totalCostCents,
                saleUnitShort: saleUnitShort,
                expiry: expiry,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PurchaseLinesTable, PurchaseLineRow>(table),
                  $$PurchaseLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({purchaseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (purchaseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.purchaseId,
                        referencedTable: $$PurchaseLinesTableReferences
                            ._purchaseIdTable(db),
                        referencedColumn: $$PurchaseLinesTableReferences
                            ._purchaseIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PurchaseLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $PurchaseLinesTable,
      PurchaseLineRow,
      $$PurchaseLinesTableFilterComposer,
      $$PurchaseLinesTableOrderingComposer,
      $$PurchaseLinesTableAnnotationComposer,
      $$PurchaseLinesTableCreateCompanionBuilder,
      $$PurchaseLinesTableUpdateCompanionBuilder,
      (PurchaseLineRow, $$PurchaseLinesTableReferences),
      PurchaseLineRow,
      PrefetchHooks Function({bool purchaseId})
    >;
typedef $$SalesTableCreateCompanionBuilder = SalesCompanion Function({
  required String id,
  required DateTime createdAt,
  required int totalCents,
  Value<int?> receivedCents,
  Value<String?> fiadoCustomerId,
  Value<int> costCents,
  Value<int> uncostedLines,
  Value<int> rowid,
});
typedef $$SalesTableUpdateCompanionBuilder = SalesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<int> totalCents,
  Value<int?> receivedCents,
  Value<String?> fiadoCustomerId,
  Value<int> costCents,
  Value<int> uncostedLines,
  Value<int> rowid,
});

final class $$SalesTableReferences
    extends BaseReferences<_$CaseritoDatabase, $SalesTable, SaleRow> {
  $$SalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SaleLinesTable, List<SaleLineRow>>
  _saleLinesRefsTable(_$CaseritoDatabase db) => MultiTypedResultKey.fromTable(
    db.saleLines,
    aliasName: 'sales__id__sale_lines__sale_id',
  );

  $$SaleLinesTableProcessedTableManager get saleLinesRefs {
    final manager = $$SaleLinesTableTableManager(
      $_db,
      $_db.saleLines,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SaleLotTakesTable, List<SaleLotTakeRow>>
  _saleLotTakesRefsTable(_$CaseritoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.saleLotTakes,
        aliasName: 'sales__id__sale_lot_takes__sale_id',
      );

  $$SaleLotTakesTableProcessedTableManager get saleLotTakesRefs {
    final manager = $$SaleLotTakesTableTableManager(
      $_db,
      $_db.saleLotTakes,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleLotTakesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SalesTableFilterComposer
    extends Composer<_$CaseritoDatabase, $SalesTable> {
  $$SalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedCents => $composableBuilder(
    column: $table.receivedCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fiadoCustomerId => $composableBuilder(
    column: $table.fiadoCustomerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uncostedLines => $composableBuilder(
    column: $table.uncostedLines,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> saleLinesRefs(
    Expression<bool> Function($$SaleLinesTableFilterComposer f) f,
  ) {
    final $$SaleLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleLines,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleLinesTableFilterComposer(
            $db: $db,
            $table: $db.saleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> saleLotTakesRefs(
    Expression<bool> Function($$SaleLotTakesTableFilterComposer f) f,
  ) {
    final $$SaleLotTakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleLotTakes,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleLotTakesTableFilterComposer(
            $db: $db,
            $table: $db.saleLotTakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SalesTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $SalesTable> {
  $$SalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedCents => $composableBuilder(
    column: $table.receivedCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fiadoCustomerId => $composableBuilder(
    column: $table.fiadoCustomerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uncostedLines => $composableBuilder(
    column: $table.uncostedLines,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SalesTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $SalesTable> {
  $$SalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get receivedCents => $composableBuilder(
    column: $table.receivedCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fiadoCustomerId => $composableBuilder(
    column: $table.fiadoCustomerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costCents =>
      $composableBuilder(column: $table.costCents, builder: (column) => column);

  GeneratedColumn<int> get uncostedLines => $composableBuilder(
    column: $table.uncostedLines,
    builder: (column) => column,
  );

  Expression<T> saleLinesRefs<T extends Object>(
    Expression<T> Function($$SaleLinesTableAnnotationComposer a) f,
  ) {
    final $$SaleLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleLines,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.saleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> saleLotTakesRefs<T extends Object>(
    Expression<T> Function($$SaleLotTakesTableAnnotationComposer a) f,
  ) {
    final $$SaleLotTakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleLotTakes,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleLotTakesTableAnnotationComposer(
            $db: $db,
            $table: $db.saleLotTakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SalesTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $SalesTable,
          SaleRow,
          $$SalesTableFilterComposer,
          $$SalesTableOrderingComposer,
          $$SalesTableAnnotationComposer,
          $$SalesTableCreateCompanionBuilder,
          $$SalesTableUpdateCompanionBuilder,
          (SaleRow, $$SalesTableReferences),
          SaleRow,
          PrefetchHooks Function({bool saleLinesRefs, bool saleLotTakesRefs})
        > {
  $$SalesTableTableManager(_$CaseritoDatabase db, $SalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> totalCents = const Value.absent(),
                Value<int?> receivedCents = const Value.absent(),
                Value<String?> fiadoCustomerId = const Value.absent(),
                Value<int> costCents = const Value.absent(),
                Value<int> uncostedLines = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion(
                id: id,
                createdAt: createdAt,
                totalCents: totalCents,
                receivedCents: receivedCents,
                fiadoCustomerId: fiadoCustomerId,
                costCents: costCents,
                uncostedLines: uncostedLines,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required int totalCents,
                Value<int?> receivedCents = const Value.absent(),
                Value<String?> fiadoCustomerId = const Value.absent(),
                Value<int> costCents = const Value.absent(),
                Value<int> uncostedLines = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion.insert(
                id: id,
                createdAt: createdAt,
                totalCents: totalCents,
                receivedCents: receivedCents,
                fiadoCustomerId: fiadoCustomerId,
                costCents: costCents,
                uncostedLines: uncostedLines,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SalesTable, SaleRow>(table),
                  $$SalesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({saleLinesRefs = false, saleLotTakesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (saleLinesRefs) db.saleLines,
                    if (saleLotTakesRefs) db.saleLotTakes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (saleLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          SaleRow,
                          $SalesTable,
                          SaleLineRow,
                          $SaleLinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SalesTableReferences
                              ._saleLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SalesTableReferences(
                                db,
                                table,
                                p0,
                              ).saleLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sale_id',
                          typedResults: items,
                        ),
                      if (saleLotTakesRefs)
                        await $_getPrefetchedDataByColumns<
                          SaleRow,
                          $SalesTable,
                          SaleLotTakeRow,
                          $SaleLotTakesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SalesTableReferences
                              ._saleLotTakesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SalesTableReferences(
                                db,
                                table,
                                p0,
                              ).saleLotTakesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sale_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SalesTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $SalesTable,
      SaleRow,
      $$SalesTableFilterComposer,
      $$SalesTableOrderingComposer,
      $$SalesTableAnnotationComposer,
      $$SalesTableCreateCompanionBuilder,
      $$SalesTableUpdateCompanionBuilder,
      (SaleRow, $$SalesTableReferences),
      SaleRow,
      PrefetchHooks Function({bool saleLinesRefs, bool saleLotTakesRefs})
    >;
typedef $$SaleLinesTableCreateCompanionBuilder = SaleLinesCompanion Function({
  required String saleId,
  required int position,
  required String productId,
  required String productName,
  required String unit,
  required int priceCents,
  required double quantity,
  Value<String?> category,
  Value<String?> typeId,
  Value<int> rowid,
});
typedef $$SaleLinesTableUpdateCompanionBuilder = SaleLinesCompanion Function({
  Value<String> saleId,
  Value<int> position,
  Value<String> productId,
  Value<String> productName,
  Value<String> unit,
  Value<int> priceCents,
  Value<double> quantity,
  Value<String?> category,
  Value<String?> typeId,
  Value<int> rowid,
});

final class $$SaleLinesTableReferences
    extends BaseReferences<_$CaseritoDatabase, $SaleLinesTable, SaleLineRow> {
  $$SaleLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SalesTable _saleIdTable(_$CaseritoDatabase db) =>
      db.sales.createAlias('sale_lines__sale_id__sales__id');

  $$SalesTableProcessedTableManager get saleId {
    final $_column = $_itemColumn<String>('sale_id')!;

    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SaleLinesTableFilterComposer
    extends Composer<_$CaseritoDatabase, $SaleLinesTable> {
  $$SaleLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceCents => $composableBuilder(
    column: $table.priceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnFilters(column),
  );

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleLinesTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $SaleLinesTable> {
  $$SaleLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceCents => $composableBuilder(
    column: $table.priceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnOrderings(column),
  );

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableOrderingComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleLinesTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $SaleLinesTable> {
  $$SaleLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get priceCents => $composableBuilder(
    column: $table.priceCents,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get typeId =>
      $composableBuilder(column: $table.typeId, builder: (column) => column);

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleLinesTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $SaleLinesTable,
          SaleLineRow,
          $$SaleLinesTableFilterComposer,
          $$SaleLinesTableOrderingComposer,
          $$SaleLinesTableAnnotationComposer,
          $$SaleLinesTableCreateCompanionBuilder,
          $$SaleLinesTableUpdateCompanionBuilder,
          (SaleLineRow, $$SaleLinesTableReferences),
          SaleLineRow,
          PrefetchHooks Function({bool saleId})
        > {
  $$SaleLinesTableTableManager(_$CaseritoDatabase db, $SaleLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> saleId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> priceCents = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> typeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleLinesCompanion(
                saleId: saleId,
                position: position,
                productId: productId,
                productName: productName,
                unit: unit,
                priceCents: priceCents,
                quantity: quantity,
                category: category,
                typeId: typeId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String saleId,
                required int position,
                required String productId,
                required String productName,
                required String unit,
                required int priceCents,
                required double quantity,
                Value<String?> category = const Value.absent(),
                Value<String?> typeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleLinesCompanion.insert(
                saleId: saleId,
                position: position,
                productId: productId,
                productName: productName,
                unit: unit,
                priceCents: priceCents,
                quantity: quantity,
                category: category,
                typeId: typeId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SaleLinesTable, SaleLineRow>(table),
                  $$SaleLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({saleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (saleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.saleId,
                        referencedTable: $$SaleLinesTableReferences
                            ._saleIdTable(db),
                        referencedColumn: $$SaleLinesTableReferences
                            ._saleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SaleLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $SaleLinesTable,
      SaleLineRow,
      $$SaleLinesTableFilterComposer,
      $$SaleLinesTableOrderingComposer,
      $$SaleLinesTableAnnotationComposer,
      $$SaleLinesTableCreateCompanionBuilder,
      $$SaleLinesTableUpdateCompanionBuilder,
      (SaleLineRow, $$SaleLinesTableReferences),
      SaleLineRow,
      PrefetchHooks Function({bool saleId})
    >;
typedef $$SaleLotTakesTableCreateCompanionBuilder =
    SaleLotTakesCompanion Function({
      required String saleId,
      required int position,
      required String presentationId,
      required String lotId,
      required double quantity,
      required int unitCostCents,
      Value<int> rowid,
    });
typedef $$SaleLotTakesTableUpdateCompanionBuilder =
    SaleLotTakesCompanion Function({
      Value<String> saleId,
      Value<int> position,
      Value<String> presentationId,
      Value<String> lotId,
      Value<double> quantity,
      Value<int> unitCostCents,
      Value<int> rowid,
    });

final class $$SaleLotTakesTableReferences
    extends
        BaseReferences<_$CaseritoDatabase, $SaleLotTakesTable, SaleLotTakeRow> {
  $$SaleLotTakesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SalesTable _saleIdTable(_$CaseritoDatabase db) =>
      db.sales.createAlias('sale_lot_takes__sale_id__sales__id');

  $$SalesTableProcessedTableManager get saleId {
    final $_column = $_itemColumn<String>('sale_id')!;

    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SaleLotTakesTableFilterComposer
    extends Composer<_$CaseritoDatabase, $SaleLotTakesTable> {
  $$SaleLotTakesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCostCents => $composableBuilder(
    column: $table.unitCostCents,
    builder: (column) => ColumnFilters(column),
  );

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleLotTakesTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $SaleLotTakesTable> {
  $$SaleLotTakesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lotId => $composableBuilder(
    column: $table.lotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCostCents => $composableBuilder(
    column: $table.unitCostCents,
    builder: (column) => ColumnOrderings(column),
  );

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableOrderingComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleLotTakesTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $SaleLotTakesTable> {
  $$SaleLotTakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lotId =>
      $composableBuilder(column: $table.lotId, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get unitCostCents => $composableBuilder(
    column: $table.unitCostCents,
    builder: (column) => column,
  );

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleLotTakesTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $SaleLotTakesTable,
          SaleLotTakeRow,
          $$SaleLotTakesTableFilterComposer,
          $$SaleLotTakesTableOrderingComposer,
          $$SaleLotTakesTableAnnotationComposer,
          $$SaleLotTakesTableCreateCompanionBuilder,
          $$SaleLotTakesTableUpdateCompanionBuilder,
          (SaleLotTakeRow, $$SaleLotTakesTableReferences),
          SaleLotTakeRow,
          PrefetchHooks Function({bool saleId})
        > {
  $$SaleLotTakesTableTableManager(
    _$CaseritoDatabase db,
    $SaleLotTakesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleLotTakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleLotTakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleLotTakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> saleId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> presentationId = const Value.absent(),
                Value<String> lotId = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<int> unitCostCents = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleLotTakesCompanion(
                saleId: saleId,
                position: position,
                presentationId: presentationId,
                lotId: lotId,
                quantity: quantity,
                unitCostCents: unitCostCents,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String saleId,
                required int position,
                required String presentationId,
                required String lotId,
                required double quantity,
                required int unitCostCents,
                Value<int> rowid = const Value.absent(),
              }) => SaleLotTakesCompanion.insert(
                saleId: saleId,
                position: position,
                presentationId: presentationId,
                lotId: lotId,
                quantity: quantity,
                unitCostCents: unitCostCents,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SaleLotTakesTable, SaleLotTakeRow>(table),
                  $$SaleLotTakesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({saleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (saleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.saleId,
                        referencedTable: $$SaleLotTakesTableReferences
                            ._saleIdTable(db),
                        referencedColumn: $$SaleLotTakesTableReferences
                            ._saleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SaleLotTakesTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $SaleLotTakesTable,
      SaleLotTakeRow,
      $$SaleLotTakesTableFilterComposer,
      $$SaleLotTakesTableOrderingComposer,
      $$SaleLotTakesTableAnnotationComposer,
      $$SaleLotTakesTableCreateCompanionBuilder,
      $$SaleLotTakesTableUpdateCompanionBuilder,
      (SaleLotTakeRow, $$SaleLotTakesTableReferences),
      SaleLotTakeRow,
      PrefetchHooks Function({bool saleId})
    >;
typedef $$CustomersTableCreateCompanionBuilder = CustomersCompanion Function({
  required String id,
  required String name,
  Value<String?> phone,
  Value<String?> note,
  Value<int?> creditLimitCents,
  Value<bool> fictitious,
  Value<DateTime?> consentAt,
  Value<int> rowid,
});
typedef $$CustomersTableUpdateCompanionBuilder = CustomersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> phone,
  Value<String?> note,
  Value<int?> creditLimitCents,
  Value<bool> fictitious,
  Value<DateTime?> consentAt,
  Value<int> rowid,
});

final class $$CustomersTableReferences
    extends BaseReferences<_$CaseritoDatabase, $CustomersTable, CustomerRow> {
  $$CustomersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CreditMovementsTable, List<CreditMovementRow>>
  _creditMovementsRefsTable(_$CaseritoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.creditMovements,
        aliasName: 'customers__id__credit_movements__customer_id',
      );

  $$CreditMovementsTableProcessedTableManager get creditMovementsRefs {
    final manager = $$CreditMovementsTableTableManager(
      $_db,
      $_db.creditMovements,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _creditMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CustomersTableFilterComposer
    extends Composer<_$CaseritoDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimitCents => $composableBuilder(
    column: $table.creditLimitCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fictitious => $composableBuilder(
    column: $table.fictitious,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get consentAt => $composableBuilder(
    column: $table.consentAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> creditMovementsRefs(
    Expression<bool> Function($$CreditMovementsTableFilterComposer f) f,
  ) {
    final $$CreditMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.creditMovements,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditMovementsTableFilterComposer(
            $db: $db,
            $table: $db.creditMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimitCents => $composableBuilder(
    column: $table.creditLimitCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fictitious => $composableBuilder(
    column: $table.fictitious,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get consentAt => $composableBuilder(
    column: $table.consentAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get creditLimitCents => $composableBuilder(
    column: $table.creditLimitCents,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get fictitious => $composableBuilder(
    column: $table.fictitious,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get consentAt =>
      $composableBuilder(column: $table.consentAt, builder: (column) => column);

  Expression<T> creditMovementsRefs<T extends Object>(
    Expression<T> Function($$CreditMovementsTableAnnotationComposer a) f,
  ) {
    final $$CreditMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.creditMovements,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $CustomersTable,
          CustomerRow,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (CustomerRow, $$CustomersTableReferences),
          CustomerRow,
          PrefetchHooks Function({bool creditMovementsRefs})
        > {
  $$CustomersTableTableManager(_$CaseritoDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> creditLimitCents = const Value.absent(),
                Value<bool> fictitious = const Value.absent(),
                Value<DateTime?> consentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                name: name,
                phone: phone,
                note: note,
                creditLimitCents: creditLimitCents,
                fictitious: fictitious,
                consentAt: consentAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> phone = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> creditLimitCents = const Value.absent(),
                Value<bool> fictitious = const Value.absent(),
                Value<DateTime?> consentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                note: note,
                creditLimitCents: creditLimitCents,
                fictitious: fictitious,
                consentAt: consentAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomersTable, CustomerRow>(table),
                  $$CustomersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({creditMovementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (creditMovementsRefs) db.creditMovements,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (creditMovementsRefs)
                    await $_getPrefetchedDataByColumns<
                      CustomerRow,
                      $CustomersTable,
                      CreditMovementRow,
                      $CreditMovementsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CustomersTableReferences
                          ._creditMovementsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CustomersTableReferences(
                            db,
                            table,
                            p0,
                          ).creditMovementsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'customer_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $CustomersTable,
      CustomerRow,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (CustomerRow, $$CustomersTableReferences),
      CustomerRow,
      PrefetchHooks Function({bool creditMovementsRefs})
    >;
typedef $$CreditMovementsTableCreateCompanionBuilder =
    CreditMovementsCompanion Function({
      required String id,
      required String customerId,
      required String kind,
      required int amountCents,
      required DateTime date,
      Value<String?> detail,
      Value<String?> saleId,
      Value<int> rowid,
    });
typedef $$CreditMovementsTableUpdateCompanionBuilder =
    CreditMovementsCompanion Function({
      Value<String> id,
      Value<String> customerId,
      Value<String> kind,
      Value<int> amountCents,
      Value<DateTime> date,
      Value<String?> detail,
      Value<String?> saleId,
      Value<int> rowid,
    });

final class $$CreditMovementsTableReferences
    extends
        BaseReferences<
          _$CaseritoDatabase,
          $CreditMovementsTable,
          CreditMovementRow
        > {
  $$CreditMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CustomersTable _customerIdTable(_$CaseritoDatabase db) =>
      db.customers.createAlias('credit_movements__customer_id__customers__id');

  $$CustomersTableProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CreditMovementsTableFilterComposer
    extends Composer<_$CaseritoDatabase, $CreditMovementsTable> {
  $$CreditMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CreditMovementsTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $CreditMovementsTable> {
  $$CreditMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CreditMovementsTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $CreditMovementsTable> {
  $$CreditMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CreditMovementsTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $CreditMovementsTable,
          CreditMovementRow,
          $$CreditMovementsTableFilterComposer,
          $$CreditMovementsTableOrderingComposer,
          $$CreditMovementsTableAnnotationComposer,
          $$CreditMovementsTableCreateCompanionBuilder,
          $$CreditMovementsTableUpdateCompanionBuilder,
          (CreditMovementRow, $$CreditMovementsTableReferences),
          CreditMovementRow,
          PrefetchHooks Function({bool customerId})
        > {
  $$CreditMovementsTableTableManager(
    _$CaseritoDatabase db,
    $CreditMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<String?> saleId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CreditMovementsCompanion(
                id: id,
                customerId: customerId,
                kind: kind,
                amountCents: amountCents,
                date: date,
                detail: detail,
                saleId: saleId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String customerId,
                required String kind,
                required int amountCents,
                required DateTime date,
                Value<String?> detail = const Value.absent(),
                Value<String?> saleId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CreditMovementsCompanion.insert(
                id: id,
                customerId: customerId,
                kind: kind,
                amountCents: amountCents,
                date: date,
                detail: detail,
                saleId: saleId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CreditMovementsTable, CreditMovementRow>(table),
                  $$CreditMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $$CreditMovementsTableReferences
                            ._customerIdTable(db),
                        referencedColumn: $$CreditMovementsTableReferences
                            ._customerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CreditMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $CreditMovementsTable,
      CreditMovementRow,
      $$CreditMovementsTableFilterComposer,
      $$CreditMovementsTableOrderingComposer,
      $$CreditMovementsTableAnnotationComposer,
      $$CreditMovementsTableCreateCompanionBuilder,
      $$CreditMovementsTableUpdateCompanionBuilder,
      (CreditMovementRow, $$CreditMovementsTableReferences),
      CreditMovementRow,
      PrefetchHooks Function({bool customerId})
    >;
typedef $$EncargosTableCreateCompanionBuilder = EncargosCompanion Function({
  required String id,
  required String customerName,
  Value<String?> customerId,
  Value<String?> phone,
  required DateTime createdAt,
  Value<DateTime?> due,
  Value<String?> note,
  required String status,
  Value<String?> saleId,
  Value<DateTime?> closedAt,
  Value<bool> fictitious,
  Value<DateTime?> consentAt,
  Value<int> rowid,
});
typedef $$EncargosTableUpdateCompanionBuilder = EncargosCompanion Function({
  Value<String> id,
  Value<String> customerName,
  Value<String?> customerId,
  Value<String?> phone,
  Value<DateTime> createdAt,
  Value<DateTime?> due,
  Value<String?> note,
  Value<String> status,
  Value<String?> saleId,
  Value<DateTime?> closedAt,
  Value<bool> fictitious,
  Value<DateTime?> consentAt,
  Value<int> rowid,
});

final class $$EncargosTableReferences
    extends BaseReferences<_$CaseritoDatabase, $EncargosTable, EncargoRow> {
  $$EncargosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EncargoItemsTable, List<EncargoItemRow>>
  _encargoItemsRefsTable(_$CaseritoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.encargoItems,
        aliasName: 'encargos__id__encargo_items__encargo_id',
      );

  $$EncargoItemsTableProcessedTableManager get encargoItemsRefs {
    final manager = $$EncargoItemsTableTableManager(
      $_db,
      $_db.encargoItems,
    ).filter((f) => f.encargoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_encargoItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EncargosTableFilterComposer
    extends Composer<_$CaseritoDatabase, $EncargosTable> {
  $$EncargosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fictitious => $composableBuilder(
    column: $table.fictitious,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get consentAt => $composableBuilder(
    column: $table.consentAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> encargoItemsRefs(
    Expression<bool> Function($$EncargoItemsTableFilterComposer f) f,
  ) {
    final $$EncargoItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encargoItems,
      getReferencedColumn: (t) => t.encargoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncargoItemsTableFilterComposer(
            $db: $db,
            $table: $db.encargoItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EncargosTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $EncargosTable> {
  $$EncargosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fictitious => $composableBuilder(
    column: $table.fictitious,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get consentAt => $composableBuilder(
    column: $table.consentAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EncargosTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $EncargosTable> {
  $$EncargosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<bool> get fictitious => $composableBuilder(
    column: $table.fictitious,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get consentAt =>
      $composableBuilder(column: $table.consentAt, builder: (column) => column);

  Expression<T> encargoItemsRefs<T extends Object>(
    Expression<T> Function($$EncargoItemsTableAnnotationComposer a) f,
  ) {
    final $$EncargoItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encargoItems,
      getReferencedColumn: (t) => t.encargoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncargoItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.encargoItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EncargosTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $EncargosTable,
          EncargoRow,
          $$EncargosTableFilterComposer,
          $$EncargosTableOrderingComposer,
          $$EncargosTableAnnotationComposer,
          $$EncargosTableCreateCompanionBuilder,
          $$EncargosTableUpdateCompanionBuilder,
          (EncargoRow, $$EncargosTableReferences),
          EncargoRow,
          PrefetchHooks Function({bool encargoItemsRefs})
        > {
  $$EncargosTableTableManager(_$CaseritoDatabase db, $EncargosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EncargosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EncargosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EncargosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> due = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> saleId = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<bool> fictitious = const Value.absent(),
                Value<DateTime?> consentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EncargosCompanion(
                id: id,
                customerName: customerName,
                customerId: customerId,
                phone: phone,
                createdAt: createdAt,
                due: due,
                note: note,
                status: status,
                saleId: saleId,
                closedAt: closedAt,
                fictitious: fictitious,
                consentAt: consentAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String customerName,
                Value<String?> customerId = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> due = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required String status,
                Value<String?> saleId = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<bool> fictitious = const Value.absent(),
                Value<DateTime?> consentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EncargosCompanion.insert(
                id: id,
                customerName: customerName,
                customerId: customerId,
                phone: phone,
                createdAt: createdAt,
                due: due,
                note: note,
                status: status,
                saleId: saleId,
                closedAt: closedAt,
                fictitious: fictitious,
                consentAt: consentAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EncargosTable, EncargoRow>(table),
                  $$EncargosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({encargoItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (encargoItemsRefs) db.encargoItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (encargoItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      EncargoRow,
                      $EncargosTable,
                      EncargoItemRow,
                      $EncargoItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$EncargosTableReferences
                          ._encargoItemsRefsTable(db),
                      managerFromTypedResult: (p0) => $$EncargosTableReferences(
                        db,
                        table,
                        p0,
                      ).encargoItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'encargo_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EncargosTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $EncargosTable,
      EncargoRow,
      $$EncargosTableFilterComposer,
      $$EncargosTableOrderingComposer,
      $$EncargosTableAnnotationComposer,
      $$EncargosTableCreateCompanionBuilder,
      $$EncargosTableUpdateCompanionBuilder,
      (EncargoRow, $$EncargosTableReferences),
      EncargoRow,
      PrefetchHooks Function({bool encargoItemsRefs})
    >;
typedef $$EncargoItemsTableCreateCompanionBuilder =
    EncargoItemsCompanion Function({
      required String encargoId,
      required int position,
      required String name,
      required double quantity,
      required String unitShort,
      Value<String?> presentationId,
      Value<String?> typeId,
      Value<int> rowid,
    });
typedef $$EncargoItemsTableUpdateCompanionBuilder =
    EncargoItemsCompanion Function({
      Value<String> encargoId,
      Value<int> position,
      Value<String> name,
      Value<double> quantity,
      Value<String> unitShort,
      Value<String?> presentationId,
      Value<String?> typeId,
      Value<int> rowid,
    });

final class $$EncargoItemsTableReferences
    extends
        BaseReferences<_$CaseritoDatabase, $EncargoItemsTable, EncargoItemRow> {
  $$EncargoItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EncargosTable _encargoIdTable(_$CaseritoDatabase db) =>
      db.encargos.createAlias('encargo_items__encargo_id__encargos__id');

  $$EncargosTableProcessedTableManager get encargoId {
    final $_column = $_itemColumn<String>('encargo_id')!;

    final manager = $$EncargosTableTableManager(
      $_db,
      $_db.encargos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_encargoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EncargoItemsTableFilterComposer
    extends Composer<_$CaseritoDatabase, $EncargoItemsTable> {
  $$EncargoItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitShort => $composableBuilder(
    column: $table.unitShort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnFilters(column),
  );

  $$EncargosTableFilterComposer get encargoId {
    final $$EncargosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.encargoId,
      referencedTable: $db.encargos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncargosTableFilterComposer(
            $db: $db,
            $table: $db.encargos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EncargoItemsTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $EncargoItemsTable> {
  $$EncargoItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitShort => $composableBuilder(
    column: $table.unitShort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnOrderings(column),
  );

  $$EncargosTableOrderingComposer get encargoId {
    final $$EncargosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.encargoId,
      referencedTable: $db.encargos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncargosTableOrderingComposer(
            $db: $db,
            $table: $db.encargos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EncargoItemsTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $EncargoItemsTable> {
  $$EncargoItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unitShort =>
      $composableBuilder(column: $table.unitShort, builder: (column) => column);

  GeneratedColumn<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get typeId =>
      $composableBuilder(column: $table.typeId, builder: (column) => column);

  $$EncargosTableAnnotationComposer get encargoId {
    final $$EncargosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.encargoId,
      referencedTable: $db.encargos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncargosTableAnnotationComposer(
            $db: $db,
            $table: $db.encargos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EncargoItemsTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $EncargoItemsTable,
          EncargoItemRow,
          $$EncargoItemsTableFilterComposer,
          $$EncargoItemsTableOrderingComposer,
          $$EncargoItemsTableAnnotationComposer,
          $$EncargoItemsTableCreateCompanionBuilder,
          $$EncargoItemsTableUpdateCompanionBuilder,
          (EncargoItemRow, $$EncargoItemsTableReferences),
          EncargoItemRow,
          PrefetchHooks Function({bool encargoId})
        > {
  $$EncargoItemsTableTableManager(
    _$CaseritoDatabase db,
    $EncargoItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EncargoItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EncargoItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EncargoItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> encargoId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> unitShort = const Value.absent(),
                Value<String?> presentationId = const Value.absent(),
                Value<String?> typeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EncargoItemsCompanion(
                encargoId: encargoId,
                position: position,
                name: name,
                quantity: quantity,
                unitShort: unitShort,
                presentationId: presentationId,
                typeId: typeId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String encargoId,
                required int position,
                required String name,
                required double quantity,
                required String unitShort,
                Value<String?> presentationId = const Value.absent(),
                Value<String?> typeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EncargoItemsCompanion.insert(
                encargoId: encargoId,
                position: position,
                name: name,
                quantity: quantity,
                unitShort: unitShort,
                presentationId: presentationId,
                typeId: typeId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EncargoItemsTable, EncargoItemRow>(table),
                  $$EncargoItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({encargoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (encargoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.encargoId,
                        referencedTable: $$EncargoItemsTableReferences
                            ._encargoIdTable(db),
                        referencedColumn: $$EncargoItemsTableReferences
                            ._encargoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EncargoItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $EncargoItemsTable,
      EncargoItemRow,
      $$EncargoItemsTableFilterComposer,
      $$EncargoItemsTableOrderingComposer,
      $$EncargoItemsTableAnnotationComposer,
      $$EncargoItemsTableCreateCompanionBuilder,
      $$EncargoItemsTableUpdateCompanionBuilder,
      (EncargoItemRow, $$EncargoItemsTableReferences),
      EncargoItemRow,
      PrefetchHooks Function({bool encargoId})
    >;
typedef $$ShoppingItemsTableCreateCompanionBuilder =
    ShoppingItemsCompanion Function({
      required String id,
      required int position,
      required String name,
      required double quantity,
      required String unitShort,
      Value<String?> presentationId,
      Value<String?> typeId,
      required bool suggested,
      required bool checked,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$ShoppingItemsTableUpdateCompanionBuilder =
    ShoppingItemsCompanion Function({
      Value<String> id,
      Value<int> position,
      Value<String> name,
      Value<double> quantity,
      Value<String> unitShort,
      Value<String?> presentationId,
      Value<String?> typeId,
      Value<bool> suggested,
      Value<bool> checked,
      Value<String?> note,
      Value<int> rowid,
    });

class $$ShoppingItemsTableFilterComposer
    extends Composer<_$CaseritoDatabase, $ShoppingItemsTable> {
  $$ShoppingItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitShort => $composableBuilder(
    column: $table.unitShort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get suggested => $composableBuilder(
    column: $table.suggested,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShoppingItemsTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $ShoppingItemsTable> {
  $$ShoppingItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitShort => $composableBuilder(
    column: $table.unitShort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get suggested => $composableBuilder(
    column: $table.suggested,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShoppingItemsTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $ShoppingItemsTable> {
  $$ShoppingItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unitShort =>
      $composableBuilder(column: $table.unitShort, builder: (column) => column);

  GeneratedColumn<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get typeId =>
      $composableBuilder(column: $table.typeId, builder: (column) => column);

  GeneratedColumn<bool> get suggested =>
      $composableBuilder(column: $table.suggested, builder: (column) => column);

  GeneratedColumn<bool> get checked =>
      $composableBuilder(column: $table.checked, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$ShoppingItemsTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $ShoppingItemsTable,
          ShoppingItemRow,
          $$ShoppingItemsTableFilterComposer,
          $$ShoppingItemsTableOrderingComposer,
          $$ShoppingItemsTableAnnotationComposer,
          $$ShoppingItemsTableCreateCompanionBuilder,
          $$ShoppingItemsTableUpdateCompanionBuilder,
          (
            ShoppingItemRow,
            BaseReferences<
              _$CaseritoDatabase,
              $ShoppingItemsTable,
              ShoppingItemRow
            >,
          ),
          ShoppingItemRow,
          PrefetchHooks Function()
        > {
  $$ShoppingItemsTableTableManager(
    _$CaseritoDatabase db,
    $ShoppingItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> unitShort = const Value.absent(),
                Value<String?> presentationId = const Value.absent(),
                Value<String?> typeId = const Value.absent(),
                Value<bool> suggested = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShoppingItemsCompanion(
                id: id,
                position: position,
                name: name,
                quantity: quantity,
                unitShort: unitShort,
                presentationId: presentationId,
                typeId: typeId,
                suggested: suggested,
                checked: checked,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int position,
                required String name,
                required double quantity,
                required String unitShort,
                Value<String?> presentationId = const Value.absent(),
                Value<String?> typeId = const Value.absent(),
                required bool suggested,
                required bool checked,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShoppingItemsCompanion.insert(
                id: id,
                position: position,
                name: name,
                quantity: quantity,
                unitShort: unitShort,
                presentationId: presentationId,
                typeId: typeId,
                suggested: suggested,
                checked: checked,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShoppingItemsTable, ShoppingItemRow>(table),
                  BaseReferences<
                    _$CaseritoDatabase,
                    $ShoppingItemsTable,
                    ShoppingItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShoppingItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $ShoppingItemsTable,
      ShoppingItemRow,
      $$ShoppingItemsTableFilterComposer,
      $$ShoppingItemsTableOrderingComposer,
      $$ShoppingItemsTableAnnotationComposer,
      $$ShoppingItemsTableCreateCompanionBuilder,
      $$ShoppingItemsTableUpdateCompanionBuilder,
      (
        ShoppingItemRow,
        BaseReferences<
          _$CaseritoDatabase,
          $ShoppingItemsTable,
          ShoppingItemRow
        >,
      ),
      ShoppingItemRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$CaseritoDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$CaseritoDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$CaseritoDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<
                    _$CaseritoDatabase,
                    $SettingsTable,
                    SettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$CaseritoDatabase, $SettingsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$StockOutsTableCreateCompanionBuilder = StockOutsCompanion Function({
  required String id,
  required DateTime date,
  required String presentationId,
  Value<String?> typeId,
  required String productName,
  required String unitShort,
  required double quantity,
  required int costCents,
  required String reason,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$StockOutsTableUpdateCompanionBuilder = StockOutsCompanion Function({
  Value<String> id,
  Value<DateTime> date,
  Value<String> presentationId,
  Value<String?> typeId,
  Value<String> productName,
  Value<String> unitShort,
  Value<double> quantity,
  Value<int> costCents,
  Value<String> reason,
  Value<String?> note,
  Value<int> rowid,
});

class $$StockOutsTableFilterComposer
    extends Composer<_$CaseritoDatabase, $StockOutsTable> {
  $$StockOutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitShort => $composableBuilder(
    column: $table.unitShort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockOutsTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $StockOutsTable> {
  $$StockOutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeId => $composableBuilder(
    column: $table.typeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitShort => $composableBuilder(
    column: $table.unitShort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockOutsTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $StockOutsTable> {
  $$StockOutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get presentationId => $composableBuilder(
    column: $table.presentationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get typeId =>
      $composableBuilder(column: $table.typeId, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitShort =>
      $composableBuilder(column: $table.unitShort, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get costCents =>
      $composableBuilder(column: $table.costCents, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$StockOutsTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $StockOutsTable,
          StockOutRow,
          $$StockOutsTableFilterComposer,
          $$StockOutsTableOrderingComposer,
          $$StockOutsTableAnnotationComposer,
          $$StockOutsTableCreateCompanionBuilder,
          $$StockOutsTableUpdateCompanionBuilder,
          (
            StockOutRow,
            BaseReferences<_$CaseritoDatabase, $StockOutsTable, StockOutRow>,
          ),
          StockOutRow,
          PrefetchHooks Function()
        > {
  $$StockOutsTableTableManager(_$CaseritoDatabase db, $StockOutsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockOutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockOutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockOutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> presentationId = const Value.absent(),
                Value<String?> typeId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String> unitShort = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<int> costCents = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockOutsCompanion(
                id: id,
                date: date,
                presentationId: presentationId,
                typeId: typeId,
                productName: productName,
                unitShort: unitShort,
                quantity: quantity,
                costCents: costCents,
                reason: reason,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime date,
                required String presentationId,
                Value<String?> typeId = const Value.absent(),
                required String productName,
                required String unitShort,
                required double quantity,
                required int costCents,
                required String reason,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockOutsCompanion.insert(
                id: id,
                date: date,
                presentationId: presentationId,
                typeId: typeId,
                productName: productName,
                unitShort: unitShort,
                quantity: quantity,
                costCents: costCents,
                reason: reason,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockOutsTable, StockOutRow>(table),
                  BaseReferences<
                    _$CaseritoDatabase,
                    $StockOutsTable,
                    StockOutRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockOutsTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $StockOutsTable,
      StockOutRow,
      $$StockOutsTableFilterComposer,
      $$StockOutsTableOrderingComposer,
      $$StockOutsTableAnnotationComposer,
      $$StockOutsTableCreateCompanionBuilder,
      $$StockOutsTableUpdateCompanionBuilder,
      (
        StockOutRow,
        BaseReferences<_$CaseritoDatabase, $StockOutsTable, StockOutRow>,
      ),
      StockOutRow,
      PrefetchHooks Function()
    >;
typedef $$CashMovesTableCreateCompanionBuilder = CashMovesCompanion Function({
  required String id,
  required DateTime date,
  required String kind,
  required int amountCents,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$CashMovesTableUpdateCompanionBuilder = CashMovesCompanion Function({
  Value<String> id,
  Value<DateTime> date,
  Value<String> kind,
  Value<int> amountCents,
  Value<String?> note,
  Value<int> rowid,
});

class $$CashMovesTableFilterComposer
    extends Composer<_$CaseritoDatabase, $CashMovesTable> {
  $$CashMovesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashMovesTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $CashMovesTable> {
  $$CashMovesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashMovesTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $CashMovesTable> {
  $$CashMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$CashMovesTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $CashMovesTable,
          CashMoveRow,
          $$CashMovesTableFilterComposer,
          $$CashMovesTableOrderingComposer,
          $$CashMovesTableAnnotationComposer,
          $$CashMovesTableCreateCompanionBuilder,
          $$CashMovesTableUpdateCompanionBuilder,
          (
            CashMoveRow,
            BaseReferences<_$CaseritoDatabase, $CashMovesTable, CashMoveRow>,
          ),
          CashMoveRow,
          PrefetchHooks Function()
        > {
  $$CashMovesTableTableManager(_$CaseritoDatabase db, $CashMovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashMovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashMovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashMovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashMovesCompanion(
                id: id,
                date: date,
                kind: kind,
                amountCents: amountCents,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime date,
                required String kind,
                required int amountCents,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashMovesCompanion.insert(
                id: id,
                date: date,
                kind: kind,
                amountCents: amountCents,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashMovesTable, CashMoveRow>(table),
                  BaseReferences<
                    _$CaseritoDatabase,
                    $CashMovesTable,
                    CashMoveRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashMovesTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $CashMovesTable,
      CashMoveRow,
      $$CashMovesTableFilterComposer,
      $$CashMovesTableOrderingComposer,
      $$CashMovesTableAnnotationComposer,
      $$CashMovesTableCreateCompanionBuilder,
      $$CashMovesTableUpdateCompanionBuilder,
      (
        CashMoveRow,
        BaseReferences<_$CaseritoDatabase, $CashMovesTable, CashMoveRow>,
      ),
      CashMoveRow,
      PrefetchHooks Function()
    >;
typedef $$CashClosesTableCreateCompanionBuilder = CashClosesCompanion Function({
  required String id,
  required DateTime fromDate,
  required DateTime closedAt,
  required int openingCents,
  required int cashSalesCents,
  required int abonosCents,
  required int purchasesCents,
  required int inCents,
  required int outCents,
  required int countedCents,
  required int leftCents,
  Value<int> rowid,
});
typedef $$CashClosesTableUpdateCompanionBuilder = CashClosesCompanion Function({
  Value<String> id,
  Value<DateTime> fromDate,
  Value<DateTime> closedAt,
  Value<int> openingCents,
  Value<int> cashSalesCents,
  Value<int> abonosCents,
  Value<int> purchasesCents,
  Value<int> inCents,
  Value<int> outCents,
  Value<int> countedCents,
  Value<int> leftCents,
  Value<int> rowid,
});

class $$CashClosesTableFilterComposer
    extends Composer<_$CaseritoDatabase, $CashClosesTable> {
  $$CashClosesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fromDate => $composableBuilder(
    column: $table.fromDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingCents => $composableBuilder(
    column: $table.openingCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashSalesCents => $composableBuilder(
    column: $table.cashSalesCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get abonosCents => $composableBuilder(
    column: $table.abonosCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchasesCents => $composableBuilder(
    column: $table.purchasesCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inCents => $composableBuilder(
    column: $table.inCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outCents => $composableBuilder(
    column: $table.outCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get countedCents => $composableBuilder(
    column: $table.countedCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftCents => $composableBuilder(
    column: $table.leftCents,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashClosesTableOrderingComposer
    extends Composer<_$CaseritoDatabase, $CashClosesTable> {
  $$CashClosesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fromDate => $composableBuilder(
    column: $table.fromDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingCents => $composableBuilder(
    column: $table.openingCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashSalesCents => $composableBuilder(
    column: $table.cashSalesCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get abonosCents => $composableBuilder(
    column: $table.abonosCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchasesCents => $composableBuilder(
    column: $table.purchasesCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inCents => $composableBuilder(
    column: $table.inCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outCents => $composableBuilder(
    column: $table.outCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get countedCents => $composableBuilder(
    column: $table.countedCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftCents => $composableBuilder(
    column: $table.leftCents,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashClosesTableAnnotationComposer
    extends Composer<_$CaseritoDatabase, $CashClosesTable> {
  $$CashClosesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fromDate =>
      $composableBuilder(column: $table.fromDate, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<int> get openingCents => $composableBuilder(
    column: $table.openingCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cashSalesCents => $composableBuilder(
    column: $table.cashSalesCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get abonosCents => $composableBuilder(
    column: $table.abonosCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get purchasesCents => $composableBuilder(
    column: $table.purchasesCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get inCents =>
      $composableBuilder(column: $table.inCents, builder: (column) => column);

  GeneratedColumn<int> get outCents =>
      $composableBuilder(column: $table.outCents, builder: (column) => column);

  GeneratedColumn<int> get countedCents => $composableBuilder(
    column: $table.countedCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get leftCents =>
      $composableBuilder(column: $table.leftCents, builder: (column) => column);
}

class $$CashClosesTableTableManager
    extends
        RootTableManager<
          _$CaseritoDatabase,
          $CashClosesTable,
          CashCloseRow,
          $$CashClosesTableFilterComposer,
          $$CashClosesTableOrderingComposer,
          $$CashClosesTableAnnotationComposer,
          $$CashClosesTableCreateCompanionBuilder,
          $$CashClosesTableUpdateCompanionBuilder,
          (
            CashCloseRow,
            BaseReferences<_$CaseritoDatabase, $CashClosesTable, CashCloseRow>,
          ),
          CashCloseRow,
          PrefetchHooks Function()
        > {
  $$CashClosesTableTableManager(_$CaseritoDatabase db, $CashClosesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashClosesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashClosesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashClosesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> fromDate = const Value.absent(),
                Value<DateTime> closedAt = const Value.absent(),
                Value<int> openingCents = const Value.absent(),
                Value<int> cashSalesCents = const Value.absent(),
                Value<int> abonosCents = const Value.absent(),
                Value<int> purchasesCents = const Value.absent(),
                Value<int> inCents = const Value.absent(),
                Value<int> outCents = const Value.absent(),
                Value<int> countedCents = const Value.absent(),
                Value<int> leftCents = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashClosesCompanion(
                id: id,
                fromDate: fromDate,
                closedAt: closedAt,
                openingCents: openingCents,
                cashSalesCents: cashSalesCents,
                abonosCents: abonosCents,
                purchasesCents: purchasesCents,
                inCents: inCents,
                outCents: outCents,
                countedCents: countedCents,
                leftCents: leftCents,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime fromDate,
                required DateTime closedAt,
                required int openingCents,
                required int cashSalesCents,
                required int abonosCents,
                required int purchasesCents,
                required int inCents,
                required int outCents,
                required int countedCents,
                required int leftCents,
                Value<int> rowid = const Value.absent(),
              }) => CashClosesCompanion.insert(
                id: id,
                fromDate: fromDate,
                closedAt: closedAt,
                openingCents: openingCents,
                cashSalesCents: cashSalesCents,
                abonosCents: abonosCents,
                purchasesCents: purchasesCents,
                inCents: inCents,
                outCents: outCents,
                countedCents: countedCents,
                leftCents: leftCents,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashClosesTable, CashCloseRow>(table),
                  BaseReferences<
                    _$CaseritoDatabase,
                    $CashClosesTable,
                    CashCloseRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashClosesTableProcessedTableManager =
    ProcessedTableManager<
      _$CaseritoDatabase,
      $CashClosesTable,
      CashCloseRow,
      $$CashClosesTableFilterComposer,
      $$CashClosesTableOrderingComposer,
      $$CashClosesTableAnnotationComposer,
      $$CashClosesTableCreateCompanionBuilder,
      $$CashClosesTableUpdateCompanionBuilder,
      (
        CashCloseRow,
        BaseReferences<_$CaseritoDatabase, $CashClosesTable, CashCloseRow>,
      ),
      CashCloseRow,
      PrefetchHooks Function()
    >;

class $CaseritoDatabaseManager {
  final _$CaseritoDatabase _db;
  $CaseritoDatabaseManager(this._db);
  $$ProductTypesTableTableManager get productTypes =>
      $$ProductTypesTableTableManager(_db, _db.productTypes);
  $$PresentationsTableTableManager get presentations =>
      $$PresentationsTableTableManager(_db, _db.presentations);
  $$LotsTableTableManager get lots => $$LotsTableTableManager(_db, _db.lots);
  $$PurchasesTableTableManager get purchases =>
      $$PurchasesTableTableManager(_db, _db.purchases);
  $$PurchaseLinesTableTableManager get purchaseLines =>
      $$PurchaseLinesTableTableManager(_db, _db.purchaseLines);
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db, _db.sales);
  $$SaleLinesTableTableManager get saleLines =>
      $$SaleLinesTableTableManager(_db, _db.saleLines);
  $$SaleLotTakesTableTableManager get saleLotTakes =>
      $$SaleLotTakesTableTableManager(_db, _db.saleLotTakes);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$CreditMovementsTableTableManager get creditMovements =>
      $$CreditMovementsTableTableManager(_db, _db.creditMovements);
  $$EncargosTableTableManager get encargos =>
      $$EncargosTableTableManager(_db, _db.encargos);
  $$EncargoItemsTableTableManager get encargoItems =>
      $$EncargoItemsTableTableManager(_db, _db.encargoItems);
  $$ShoppingItemsTableTableManager get shoppingItems =>
      $$ShoppingItemsTableTableManager(_db, _db.shoppingItems);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$StockOutsTableTableManager get stockOuts =>
      $$StockOutsTableTableManager(_db, _db.stockOuts);
  $$CashMovesTableTableManager get cashMoves =>
      $$CashMovesTableTableManager(_db, _db.cashMoves);
  $$CashClosesTableTableManager get cashCloses =>
      $$CashClosesTableTableManager(_db, _db.cashCloses);
}
