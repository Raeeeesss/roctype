// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roc_database.dart';

// ignore_for_file: type=lint
class $MemoryVocabularyTable extends MemoryVocabulary
    with TableInfo<$MemoryVocabularyTable, MemoryVocabularyEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoryVocabularyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalTermMeta = const VerificationMeta(
    'canonicalTerm',
  );
  @override
  late final GeneratedColumn<String> canonicalTerm = GeneratedColumn<String>(
    'canonical_term',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('CUSTOM'),
  );
  static const VerificationMeta _phoneticCuesJsonMeta = const VerificationMeta(
    'phoneticCuesJson',
  );
  @override
  late final GeneratedColumn<String> phoneticCuesJson = GeneratedColumn<String>(
    'phonetic_cues_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _metaphoneKeyMeta = const VerificationMeta(
    'metaphoneKey',
  );
  @override
  late final GeneratedColumn<String> metaphoneKey = GeneratedColumn<String>(
    'metaphone_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usageCountMeta = const VerificationMeta(
    'usageCount',
  );
  @override
  late final GeneratedColumn<int> usageCount = GeneratedColumn<int>(
    'usage_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<int> isPinned = GeneratedColumn<int>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    canonicalTerm,
    category,
    phoneticCuesJson,
    metaphoneKey,
    usageCount,
    isPinned,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memory_vocabulary';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemoryVocabularyEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('canonical_term')) {
      context.handle(
        _canonicalTermMeta,
        canonicalTerm.isAcceptableOrUnknown(
          data['canonical_term']!,
          _canonicalTermMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalTermMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('phonetic_cues_json')) {
      context.handle(
        _phoneticCuesJsonMeta,
        phoneticCuesJson.isAcceptableOrUnknown(
          data['phonetic_cues_json']!,
          _phoneticCuesJsonMeta,
        ),
      );
    }
    if (data.containsKey('metaphone_key')) {
      context.handle(
        _metaphoneKeyMeta,
        metaphoneKey.isAcceptableOrUnknown(
          data['metaphone_key']!,
          _metaphoneKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_metaphoneKeyMeta);
    }
    if (data.containsKey('usage_count')) {
      context.handle(
        _usageCountMeta,
        usageCount.isAcceptableOrUnknown(data['usage_count']!, _usageCountMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemoryVocabularyEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoryVocabularyEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      canonicalTerm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_term'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      phoneticCuesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic_cues_json'],
      )!,
      metaphoneKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metaphone_key'],
      )!,
      usageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usage_count'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_pinned'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $MemoryVocabularyTable createAlias(String alias) {
    return $MemoryVocabularyTable(attachedDatabase, alias);
  }
}

class MemoryVocabularyEntry extends DataClass
    implements Insertable<MemoryVocabularyEntry> {
  final String id;
  final String canonicalTerm;
  final String category;
  final String phoneticCuesJson;
  final String metaphoneKey;
  final int usageCount;
  final int isPinned;
  final int updatedAtMs;
  const MemoryVocabularyEntry({
    required this.id,
    required this.canonicalTerm,
    required this.category,
    required this.phoneticCuesJson,
    required this.metaphoneKey,
    required this.usageCount,
    required this.isPinned,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['canonical_term'] = Variable<String>(canonicalTerm);
    map['category'] = Variable<String>(category);
    map['phonetic_cues_json'] = Variable<String>(phoneticCuesJson);
    map['metaphone_key'] = Variable<String>(metaphoneKey);
    map['usage_count'] = Variable<int>(usageCount);
    map['is_pinned'] = Variable<int>(isPinned);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  MemoryVocabularyCompanion toCompanion(bool nullToAbsent) {
    return MemoryVocabularyCompanion(
      id: Value(id),
      canonicalTerm: Value(canonicalTerm),
      category: Value(category),
      phoneticCuesJson: Value(phoneticCuesJson),
      metaphoneKey: Value(metaphoneKey),
      usageCount: Value(usageCount),
      isPinned: Value(isPinned),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory MemoryVocabularyEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoryVocabularyEntry(
      id: serializer.fromJson<String>(json['id']),
      canonicalTerm: serializer.fromJson<String>(json['canonicalTerm']),
      category: serializer.fromJson<String>(json['category']),
      phoneticCuesJson: serializer.fromJson<String>(json['phoneticCuesJson']),
      metaphoneKey: serializer.fromJson<String>(json['metaphoneKey']),
      usageCount: serializer.fromJson<int>(json['usageCount']),
      isPinned: serializer.fromJson<int>(json['isPinned']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'canonicalTerm': serializer.toJson<String>(canonicalTerm),
      'category': serializer.toJson<String>(category),
      'phoneticCuesJson': serializer.toJson<String>(phoneticCuesJson),
      'metaphoneKey': serializer.toJson<String>(metaphoneKey),
      'usageCount': serializer.toJson<int>(usageCount),
      'isPinned': serializer.toJson<int>(isPinned),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  MemoryVocabularyEntry copyWith({
    String? id,
    String? canonicalTerm,
    String? category,
    String? phoneticCuesJson,
    String? metaphoneKey,
    int? usageCount,
    int? isPinned,
    int? updatedAtMs,
  }) => MemoryVocabularyEntry(
    id: id ?? this.id,
    canonicalTerm: canonicalTerm ?? this.canonicalTerm,
    category: category ?? this.category,
    phoneticCuesJson: phoneticCuesJson ?? this.phoneticCuesJson,
    metaphoneKey: metaphoneKey ?? this.metaphoneKey,
    usageCount: usageCount ?? this.usageCount,
    isPinned: isPinned ?? this.isPinned,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  MemoryVocabularyEntry copyWithCompanion(MemoryVocabularyCompanion data) {
    return MemoryVocabularyEntry(
      id: data.id.present ? data.id.value : this.id,
      canonicalTerm: data.canonicalTerm.present
          ? data.canonicalTerm.value
          : this.canonicalTerm,
      category: data.category.present ? data.category.value : this.category,
      phoneticCuesJson: data.phoneticCuesJson.present
          ? data.phoneticCuesJson.value
          : this.phoneticCuesJson,
      metaphoneKey: data.metaphoneKey.present
          ? data.metaphoneKey.value
          : this.metaphoneKey,
      usageCount: data.usageCount.present
          ? data.usageCount.value
          : this.usageCount,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemoryVocabularyEntry(')
          ..write('id: $id, ')
          ..write('canonicalTerm: $canonicalTerm, ')
          ..write('category: $category, ')
          ..write('phoneticCuesJson: $phoneticCuesJson, ')
          ..write('metaphoneKey: $metaphoneKey, ')
          ..write('usageCount: $usageCount, ')
          ..write('isPinned: $isPinned, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    canonicalTerm,
    category,
    phoneticCuesJson,
    metaphoneKey,
    usageCount,
    isPinned,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoryVocabularyEntry &&
          other.id == this.id &&
          other.canonicalTerm == this.canonicalTerm &&
          other.category == this.category &&
          other.phoneticCuesJson == this.phoneticCuesJson &&
          other.metaphoneKey == this.metaphoneKey &&
          other.usageCount == this.usageCount &&
          other.isPinned == this.isPinned &&
          other.updatedAtMs == this.updatedAtMs);
}

class MemoryVocabularyCompanion extends UpdateCompanion<MemoryVocabularyEntry> {
  final Value<String> id;
  final Value<String> canonicalTerm;
  final Value<String> category;
  final Value<String> phoneticCuesJson;
  final Value<String> metaphoneKey;
  final Value<int> usageCount;
  final Value<int> isPinned;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const MemoryVocabularyCompanion({
    this.id = const Value.absent(),
    this.canonicalTerm = const Value.absent(),
    this.category = const Value.absent(),
    this.phoneticCuesJson = const Value.absent(),
    this.metaphoneKey = const Value.absent(),
    this.usageCount = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemoryVocabularyCompanion.insert({
    required String id,
    required String canonicalTerm,
    this.category = const Value.absent(),
    this.phoneticCuesJson = const Value.absent(),
    required String metaphoneKey,
    this.usageCount = const Value.absent(),
    this.isPinned = const Value.absent(),
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       canonicalTerm = Value(canonicalTerm),
       metaphoneKey = Value(metaphoneKey),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<MemoryVocabularyEntry> custom({
    Expression<String>? id,
    Expression<String>? canonicalTerm,
    Expression<String>? category,
    Expression<String>? phoneticCuesJson,
    Expression<String>? metaphoneKey,
    Expression<int>? usageCount,
    Expression<int>? isPinned,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (canonicalTerm != null) 'canonical_term': canonicalTerm,
      if (category != null) 'category': category,
      if (phoneticCuesJson != null) 'phonetic_cues_json': phoneticCuesJson,
      if (metaphoneKey != null) 'metaphone_key': metaphoneKey,
      if (usageCount != null) 'usage_count': usageCount,
      if (isPinned != null) 'is_pinned': isPinned,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemoryVocabularyCompanion copyWith({
    Value<String>? id,
    Value<String>? canonicalTerm,
    Value<String>? category,
    Value<String>? phoneticCuesJson,
    Value<String>? metaphoneKey,
    Value<int>? usageCount,
    Value<int>? isPinned,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return MemoryVocabularyCompanion(
      id: id ?? this.id,
      canonicalTerm: canonicalTerm ?? this.canonicalTerm,
      category: category ?? this.category,
      phoneticCuesJson: phoneticCuesJson ?? this.phoneticCuesJson,
      metaphoneKey: metaphoneKey ?? this.metaphoneKey,
      usageCount: usageCount ?? this.usageCount,
      isPinned: isPinned ?? this.isPinned,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (canonicalTerm.present) {
      map['canonical_term'] = Variable<String>(canonicalTerm.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (phoneticCuesJson.present) {
      map['phonetic_cues_json'] = Variable<String>(phoneticCuesJson.value);
    }
    if (metaphoneKey.present) {
      map['metaphone_key'] = Variable<String>(metaphoneKey.value);
    }
    if (usageCount.present) {
      map['usage_count'] = Variable<int>(usageCount.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<int>(isPinned.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoryVocabularyCompanion(')
          ..write('id: $id, ')
          ..write('canonicalTerm: $canonicalTerm, ')
          ..write('category: $category, ')
          ..write('phoneticCuesJson: $phoneticCuesJson, ')
          ..write('metaphoneKey: $metaphoneKey, ')
          ..write('usageCount: $usageCount, ')
          ..write('isPinned: $isPinned, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemoryCorrectionPatternsTable extends MemoryCorrectionPatterns
    with
        TableInfo<
          $MemoryCorrectionPatternsTable,
          MemoryCorrectionPatternEntry
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoryCorrectionPatternsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spokenPatternMeta = const VerificationMeta(
    'spokenPattern',
  );
  @override
  late final GeneratedColumn<String> spokenPattern = GeneratedColumn<String>(
    'spoken_pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preferredReplacementMeta =
      const VerificationMeta('preferredReplacement');
  @override
  late final GeneratedColumn<String> preferredReplacement =
      GeneratedColumn<String>(
        'preferred_replacement',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.8),
  );
  static const VerificationMeta _occurrenceCountMeta = const VerificationMeta(
    'occurrenceCount',
  );
  @override
  late final GeneratedColumn<int> occurrenceCount = GeneratedColumn<int>(
    'occurrence_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<int> isEnabled = GeneratedColumn<int>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    spokenPattern,
    preferredReplacement,
    confidence,
    occurrenceCount,
    isEnabled,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memory_correction_patterns';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemoryCorrectionPatternEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('spoken_pattern')) {
      context.handle(
        _spokenPatternMeta,
        spokenPattern.isAcceptableOrUnknown(
          data['spoken_pattern']!,
          _spokenPatternMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_spokenPatternMeta);
    }
    if (data.containsKey('preferred_replacement')) {
      context.handle(
        _preferredReplacementMeta,
        preferredReplacement.isAcceptableOrUnknown(
          data['preferred_replacement']!,
          _preferredReplacementMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_preferredReplacementMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('occurrence_count')) {
      context.handle(
        _occurrenceCountMeta,
        occurrenceCount.isAcceptableOrUnknown(
          data['occurrence_count']!,
          _occurrenceCountMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemoryCorrectionPatternEntry map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoryCorrectionPatternEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      spokenPattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spoken_pattern'],
      )!,
      preferredReplacement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_replacement'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      occurrenceCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurrence_count'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_enabled'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $MemoryCorrectionPatternsTable createAlias(String alias) {
    return $MemoryCorrectionPatternsTable(attachedDatabase, alias);
  }
}

class MemoryCorrectionPatternEntry extends DataClass
    implements Insertable<MemoryCorrectionPatternEntry> {
  final String id;
  final String spokenPattern;
  final String preferredReplacement;
  final double confidence;
  final int occurrenceCount;
  final int isEnabled;
  final int updatedAtMs;
  const MemoryCorrectionPatternEntry({
    required this.id,
    required this.spokenPattern,
    required this.preferredReplacement,
    required this.confidence,
    required this.occurrenceCount,
    required this.isEnabled,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['spoken_pattern'] = Variable<String>(spokenPattern);
    map['preferred_replacement'] = Variable<String>(preferredReplacement);
    map['confidence'] = Variable<double>(confidence);
    map['occurrence_count'] = Variable<int>(occurrenceCount);
    map['is_enabled'] = Variable<int>(isEnabled);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  MemoryCorrectionPatternsCompanion toCompanion(bool nullToAbsent) {
    return MemoryCorrectionPatternsCompanion(
      id: Value(id),
      spokenPattern: Value(spokenPattern),
      preferredReplacement: Value(preferredReplacement),
      confidence: Value(confidence),
      occurrenceCount: Value(occurrenceCount),
      isEnabled: Value(isEnabled),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory MemoryCorrectionPatternEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoryCorrectionPatternEntry(
      id: serializer.fromJson<String>(json['id']),
      spokenPattern: serializer.fromJson<String>(json['spokenPattern']),
      preferredReplacement: serializer.fromJson<String>(
        json['preferredReplacement'],
      ),
      confidence: serializer.fromJson<double>(json['confidence']),
      occurrenceCount: serializer.fromJson<int>(json['occurrenceCount']),
      isEnabled: serializer.fromJson<int>(json['isEnabled']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'spokenPattern': serializer.toJson<String>(spokenPattern),
      'preferredReplacement': serializer.toJson<String>(preferredReplacement),
      'confidence': serializer.toJson<double>(confidence),
      'occurrenceCount': serializer.toJson<int>(occurrenceCount),
      'isEnabled': serializer.toJson<int>(isEnabled),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  MemoryCorrectionPatternEntry copyWith({
    String? id,
    String? spokenPattern,
    String? preferredReplacement,
    double? confidence,
    int? occurrenceCount,
    int? isEnabled,
    int? updatedAtMs,
  }) => MemoryCorrectionPatternEntry(
    id: id ?? this.id,
    spokenPattern: spokenPattern ?? this.spokenPattern,
    preferredReplacement: preferredReplacement ?? this.preferredReplacement,
    confidence: confidence ?? this.confidence,
    occurrenceCount: occurrenceCount ?? this.occurrenceCount,
    isEnabled: isEnabled ?? this.isEnabled,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  MemoryCorrectionPatternEntry copyWithCompanion(
    MemoryCorrectionPatternsCompanion data,
  ) {
    return MemoryCorrectionPatternEntry(
      id: data.id.present ? data.id.value : this.id,
      spokenPattern: data.spokenPattern.present
          ? data.spokenPattern.value
          : this.spokenPattern,
      preferredReplacement: data.preferredReplacement.present
          ? data.preferredReplacement.value
          : this.preferredReplacement,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      occurrenceCount: data.occurrenceCount.present
          ? data.occurrenceCount.value
          : this.occurrenceCount,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemoryCorrectionPatternEntry(')
          ..write('id: $id, ')
          ..write('spokenPattern: $spokenPattern, ')
          ..write('preferredReplacement: $preferredReplacement, ')
          ..write('confidence: $confidence, ')
          ..write('occurrenceCount: $occurrenceCount, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    spokenPattern,
    preferredReplacement,
    confidence,
    occurrenceCount,
    isEnabled,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoryCorrectionPatternEntry &&
          other.id == this.id &&
          other.spokenPattern == this.spokenPattern &&
          other.preferredReplacement == this.preferredReplacement &&
          other.confidence == this.confidence &&
          other.occurrenceCount == this.occurrenceCount &&
          other.isEnabled == this.isEnabled &&
          other.updatedAtMs == this.updatedAtMs);
}

class MemoryCorrectionPatternsCompanion
    extends UpdateCompanion<MemoryCorrectionPatternEntry> {
  final Value<String> id;
  final Value<String> spokenPattern;
  final Value<String> preferredReplacement;
  final Value<double> confidence;
  final Value<int> occurrenceCount;
  final Value<int> isEnabled;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const MemoryCorrectionPatternsCompanion({
    this.id = const Value.absent(),
    this.spokenPattern = const Value.absent(),
    this.preferredReplacement = const Value.absent(),
    this.confidence = const Value.absent(),
    this.occurrenceCount = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemoryCorrectionPatternsCompanion.insert({
    required String id,
    required String spokenPattern,
    required String preferredReplacement,
    this.confidence = const Value.absent(),
    this.occurrenceCount = const Value.absent(),
    this.isEnabled = const Value.absent(),
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       spokenPattern = Value(spokenPattern),
       preferredReplacement = Value(preferredReplacement),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<MemoryCorrectionPatternEntry> custom({
    Expression<String>? id,
    Expression<String>? spokenPattern,
    Expression<String>? preferredReplacement,
    Expression<double>? confidence,
    Expression<int>? occurrenceCount,
    Expression<int>? isEnabled,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spokenPattern != null) 'spoken_pattern': spokenPattern,
      if (preferredReplacement != null)
        'preferred_replacement': preferredReplacement,
      if (confidence != null) 'confidence': confidence,
      if (occurrenceCount != null) 'occurrence_count': occurrenceCount,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemoryCorrectionPatternsCompanion copyWith({
    Value<String>? id,
    Value<String>? spokenPattern,
    Value<String>? preferredReplacement,
    Value<double>? confidence,
    Value<int>? occurrenceCount,
    Value<int>? isEnabled,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return MemoryCorrectionPatternsCompanion(
      id: id ?? this.id,
      spokenPattern: spokenPattern ?? this.spokenPattern,
      preferredReplacement: preferredReplacement ?? this.preferredReplacement,
      confidence: confidence ?? this.confidence,
      occurrenceCount: occurrenceCount ?? this.occurrenceCount,
      isEnabled: isEnabled ?? this.isEnabled,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (spokenPattern.present) {
      map['spoken_pattern'] = Variable<String>(spokenPattern.value);
    }
    if (preferredReplacement.present) {
      map['preferred_replacement'] = Variable<String>(
        preferredReplacement.value,
      );
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (occurrenceCount.present) {
      map['occurrence_count'] = Variable<int>(occurrenceCount.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<int>(isEnabled.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoryCorrectionPatternsCompanion(')
          ..write('id: $id, ')
          ..write('spokenPattern: $spokenPattern, ')
          ..write('preferredReplacement: $preferredReplacement, ')
          ..write('confidence: $confidence, ')
          ..write('occurrenceCount: $occurrenceCount, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemoryAppStylesTable extends MemoryAppStyles
    with TableInfo<$MemoryAppStylesTable, MemoryAppStyleEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoryAppStylesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hostPackageIdMeta = const VerificationMeta(
    'hostPackageId',
  );
  @override
  late final GeneratedColumn<String> hostPackageId = GeneratedColumn<String>(
    'host_package_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayAppNameMeta = const VerificationMeta(
    'displayAppName',
  );
  @override
  late final GeneratedColumn<String> displayAppName = GeneratedColumn<String>(
    'display_app_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preferredToneMeta = const VerificationMeta(
    'preferredTone',
  );
  @override
  late final GeneratedColumn<String> preferredTone = GeneratedColumn<String>(
    'preferred_tone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EXECUTIVE'),
  );
  static const VerificationMeta _englishVariantMeta = const VerificationMeta(
    'englishVariant',
  );
  @override
  late final GeneratedColumn<String> englishVariant = GeneratedColumn<String>(
    'english_variant',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EN_IN'),
  );
  static const VerificationMeta _customStyleNoteMeta = const VerificationMeta(
    'customStyleNote',
  );
  @override
  late final GeneratedColumn<String> customStyleNote = GeneratedColumn<String>(
    'custom_style_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    hostPackageId,
    displayAppName,
    preferredTone,
    englishVariant,
    customStyleNote,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memory_app_styles';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemoryAppStyleEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('host_package_id')) {
      context.handle(
        _hostPackageIdMeta,
        hostPackageId.isAcceptableOrUnknown(
          data['host_package_id']!,
          _hostPackageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hostPackageIdMeta);
    }
    if (data.containsKey('display_app_name')) {
      context.handle(
        _displayAppNameMeta,
        displayAppName.isAcceptableOrUnknown(
          data['display_app_name']!,
          _displayAppNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayAppNameMeta);
    }
    if (data.containsKey('preferred_tone')) {
      context.handle(
        _preferredToneMeta,
        preferredTone.isAcceptableOrUnknown(
          data['preferred_tone']!,
          _preferredToneMeta,
        ),
      );
    }
    if (data.containsKey('english_variant')) {
      context.handle(
        _englishVariantMeta,
        englishVariant.isAcceptableOrUnknown(
          data['english_variant']!,
          _englishVariantMeta,
        ),
      );
    }
    if (data.containsKey('custom_style_note')) {
      context.handle(
        _customStyleNoteMeta,
        customStyleNote.isAcceptableOrUnknown(
          data['custom_style_note']!,
          _customStyleNoteMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {hostPackageId};
  @override
  MemoryAppStyleEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoryAppStyleEntry(
      hostPackageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host_package_id'],
      )!,
      displayAppName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_app_name'],
      )!,
      preferredTone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_tone'],
      )!,
      englishVariant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}english_variant'],
      )!,
      customStyleNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_style_note'],
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $MemoryAppStylesTable createAlias(String alias) {
    return $MemoryAppStylesTable(attachedDatabase, alias);
  }
}

class MemoryAppStyleEntry extends DataClass
    implements Insertable<MemoryAppStyleEntry> {
  final String hostPackageId;
  final String displayAppName;
  final String preferredTone;
  final String englishVariant;
  final String? customStyleNote;
  final int updatedAtMs;
  const MemoryAppStyleEntry({
    required this.hostPackageId,
    required this.displayAppName,
    required this.preferredTone,
    required this.englishVariant,
    this.customStyleNote,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['host_package_id'] = Variable<String>(hostPackageId);
    map['display_app_name'] = Variable<String>(displayAppName);
    map['preferred_tone'] = Variable<String>(preferredTone);
    map['english_variant'] = Variable<String>(englishVariant);
    if (!nullToAbsent || customStyleNote != null) {
      map['custom_style_note'] = Variable<String>(customStyleNote);
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  MemoryAppStylesCompanion toCompanion(bool nullToAbsent) {
    return MemoryAppStylesCompanion(
      hostPackageId: Value(hostPackageId),
      displayAppName: Value(displayAppName),
      preferredTone: Value(preferredTone),
      englishVariant: Value(englishVariant),
      customStyleNote: customStyleNote == null && nullToAbsent
          ? const Value.absent()
          : Value(customStyleNote),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory MemoryAppStyleEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoryAppStyleEntry(
      hostPackageId: serializer.fromJson<String>(json['hostPackageId']),
      displayAppName: serializer.fromJson<String>(json['displayAppName']),
      preferredTone: serializer.fromJson<String>(json['preferredTone']),
      englishVariant: serializer.fromJson<String>(json['englishVariant']),
      customStyleNote: serializer.fromJson<String?>(json['customStyleNote']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hostPackageId': serializer.toJson<String>(hostPackageId),
      'displayAppName': serializer.toJson<String>(displayAppName),
      'preferredTone': serializer.toJson<String>(preferredTone),
      'englishVariant': serializer.toJson<String>(englishVariant),
      'customStyleNote': serializer.toJson<String?>(customStyleNote),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  MemoryAppStyleEntry copyWith({
    String? hostPackageId,
    String? displayAppName,
    String? preferredTone,
    String? englishVariant,
    Value<String?> customStyleNote = const Value.absent(),
    int? updatedAtMs,
  }) => MemoryAppStyleEntry(
    hostPackageId: hostPackageId ?? this.hostPackageId,
    displayAppName: displayAppName ?? this.displayAppName,
    preferredTone: preferredTone ?? this.preferredTone,
    englishVariant: englishVariant ?? this.englishVariant,
    customStyleNote: customStyleNote.present
        ? customStyleNote.value
        : this.customStyleNote,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  MemoryAppStyleEntry copyWithCompanion(MemoryAppStylesCompanion data) {
    return MemoryAppStyleEntry(
      hostPackageId: data.hostPackageId.present
          ? data.hostPackageId.value
          : this.hostPackageId,
      displayAppName: data.displayAppName.present
          ? data.displayAppName.value
          : this.displayAppName,
      preferredTone: data.preferredTone.present
          ? data.preferredTone.value
          : this.preferredTone,
      englishVariant: data.englishVariant.present
          ? data.englishVariant.value
          : this.englishVariant,
      customStyleNote: data.customStyleNote.present
          ? data.customStyleNote.value
          : this.customStyleNote,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemoryAppStyleEntry(')
          ..write('hostPackageId: $hostPackageId, ')
          ..write('displayAppName: $displayAppName, ')
          ..write('preferredTone: $preferredTone, ')
          ..write('englishVariant: $englishVariant, ')
          ..write('customStyleNote: $customStyleNote, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    hostPackageId,
    displayAppName,
    preferredTone,
    englishVariant,
    customStyleNote,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoryAppStyleEntry &&
          other.hostPackageId == this.hostPackageId &&
          other.displayAppName == this.displayAppName &&
          other.preferredTone == this.preferredTone &&
          other.englishVariant == this.englishVariant &&
          other.customStyleNote == this.customStyleNote &&
          other.updatedAtMs == this.updatedAtMs);
}

class MemoryAppStylesCompanion extends UpdateCompanion<MemoryAppStyleEntry> {
  final Value<String> hostPackageId;
  final Value<String> displayAppName;
  final Value<String> preferredTone;
  final Value<String> englishVariant;
  final Value<String?> customStyleNote;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const MemoryAppStylesCompanion({
    this.hostPackageId = const Value.absent(),
    this.displayAppName = const Value.absent(),
    this.preferredTone = const Value.absent(),
    this.englishVariant = const Value.absent(),
    this.customStyleNote = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemoryAppStylesCompanion.insert({
    required String hostPackageId,
    required String displayAppName,
    this.preferredTone = const Value.absent(),
    this.englishVariant = const Value.absent(),
    this.customStyleNote = const Value.absent(),
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : hostPackageId = Value(hostPackageId),
       displayAppName = Value(displayAppName),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<MemoryAppStyleEntry> custom({
    Expression<String>? hostPackageId,
    Expression<String>? displayAppName,
    Expression<String>? preferredTone,
    Expression<String>? englishVariant,
    Expression<String>? customStyleNote,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hostPackageId != null) 'host_package_id': hostPackageId,
      if (displayAppName != null) 'display_app_name': displayAppName,
      if (preferredTone != null) 'preferred_tone': preferredTone,
      if (englishVariant != null) 'english_variant': englishVariant,
      if (customStyleNote != null) 'custom_style_note': customStyleNote,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemoryAppStylesCompanion copyWith({
    Value<String>? hostPackageId,
    Value<String>? displayAppName,
    Value<String>? preferredTone,
    Value<String>? englishVariant,
    Value<String?>? customStyleNote,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return MemoryAppStylesCompanion(
      hostPackageId: hostPackageId ?? this.hostPackageId,
      displayAppName: displayAppName ?? this.displayAppName,
      preferredTone: preferredTone ?? this.preferredTone,
      englishVariant: englishVariant ?? this.englishVariant,
      customStyleNote: customStyleNote ?? this.customStyleNote,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hostPackageId.present) {
      map['host_package_id'] = Variable<String>(hostPackageId.value);
    }
    if (displayAppName.present) {
      map['display_app_name'] = Variable<String>(displayAppName.value);
    }
    if (preferredTone.present) {
      map['preferred_tone'] = Variable<String>(preferredTone.value);
    }
    if (englishVariant.present) {
      map['english_variant'] = Variable<String>(englishVariant.value);
    }
    if (customStyleNote.present) {
      map['custom_style_note'] = Variable<String>(customStyleNote.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoryAppStylesCompanion(')
          ..write('hostPackageId: $hostPackageId, ')
          ..write('displayAppName: $displayAppName, ')
          ..write('preferredTone: $preferredTone, ')
          ..write('englishVariant: $englishVariant, ')
          ..write('customStyleNote: $customStyleNote, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemorySnippetsTable extends MemorySnippets
    with TableInfo<$MemorySnippetsTable, MemorySnippetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemorySnippetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerPhraseMeta = const VerificationMeta(
    'triggerPhrase',
  );
  @override
  late final GeneratedColumn<String> triggerPhrase = GeneratedColumn<String>(
    'trigger_phrase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _expansionTextMeta = const VerificationMeta(
    'expansionText',
  );
  @override
  late final GeneratedColumn<String> expansionText = GeneratedColumn<String>(
    'expansion_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usageCountMeta = const VerificationMeta(
    'usageCount',
  );
  @override
  late final GeneratedColumn<int> usageCount = GeneratedColumn<int>(
    'usage_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    triggerPhrase,
    expansionText,
    usageCount,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memory_snippets';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemorySnippetEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trigger_phrase')) {
      context.handle(
        _triggerPhraseMeta,
        triggerPhrase.isAcceptableOrUnknown(
          data['trigger_phrase']!,
          _triggerPhraseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggerPhraseMeta);
    }
    if (data.containsKey('expansion_text')) {
      context.handle(
        _expansionTextMeta,
        expansionText.isAcceptableOrUnknown(
          data['expansion_text']!,
          _expansionTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expansionTextMeta);
    }
    if (data.containsKey('usage_count')) {
      context.handle(
        _usageCountMeta,
        usageCount.isAcceptableOrUnknown(data['usage_count']!, _usageCountMeta),
      );
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemorySnippetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemorySnippetEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      triggerPhrase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_phrase'],
      )!,
      expansionText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expansion_text'],
      )!,
      usageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usage_count'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $MemorySnippetsTable createAlias(String alias) {
    return $MemorySnippetsTable(attachedDatabase, alias);
  }
}

class MemorySnippetEntry extends DataClass
    implements Insertable<MemorySnippetEntry> {
  final String id;
  final String triggerPhrase;
  final String expansionText;
  final int usageCount;
  final int updatedAtMs;
  const MemorySnippetEntry({
    required this.id,
    required this.triggerPhrase,
    required this.expansionText,
    required this.usageCount,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trigger_phrase'] = Variable<String>(triggerPhrase);
    map['expansion_text'] = Variable<String>(expansionText);
    map['usage_count'] = Variable<int>(usageCount);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  MemorySnippetsCompanion toCompanion(bool nullToAbsent) {
    return MemorySnippetsCompanion(
      id: Value(id),
      triggerPhrase: Value(triggerPhrase),
      expansionText: Value(expansionText),
      usageCount: Value(usageCount),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory MemorySnippetEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemorySnippetEntry(
      id: serializer.fromJson<String>(json['id']),
      triggerPhrase: serializer.fromJson<String>(json['triggerPhrase']),
      expansionText: serializer.fromJson<String>(json['expansionText']),
      usageCount: serializer.fromJson<int>(json['usageCount']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'triggerPhrase': serializer.toJson<String>(triggerPhrase),
      'expansionText': serializer.toJson<String>(expansionText),
      'usageCount': serializer.toJson<int>(usageCount),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  MemorySnippetEntry copyWith({
    String? id,
    String? triggerPhrase,
    String? expansionText,
    int? usageCount,
    int? updatedAtMs,
  }) => MemorySnippetEntry(
    id: id ?? this.id,
    triggerPhrase: triggerPhrase ?? this.triggerPhrase,
    expansionText: expansionText ?? this.expansionText,
    usageCount: usageCount ?? this.usageCount,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  MemorySnippetEntry copyWithCompanion(MemorySnippetsCompanion data) {
    return MemorySnippetEntry(
      id: data.id.present ? data.id.value : this.id,
      triggerPhrase: data.triggerPhrase.present
          ? data.triggerPhrase.value
          : this.triggerPhrase,
      expansionText: data.expansionText.present
          ? data.expansionText.value
          : this.expansionText,
      usageCount: data.usageCount.present
          ? data.usageCount.value
          : this.usageCount,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemorySnippetEntry(')
          ..write('id: $id, ')
          ..write('triggerPhrase: $triggerPhrase, ')
          ..write('expansionText: $expansionText, ')
          ..write('usageCount: $usageCount, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, triggerPhrase, expansionText, usageCount, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemorySnippetEntry &&
          other.id == this.id &&
          other.triggerPhrase == this.triggerPhrase &&
          other.expansionText == this.expansionText &&
          other.usageCount == this.usageCount &&
          other.updatedAtMs == this.updatedAtMs);
}

class MemorySnippetsCompanion extends UpdateCompanion<MemorySnippetEntry> {
  final Value<String> id;
  final Value<String> triggerPhrase;
  final Value<String> expansionText;
  final Value<int> usageCount;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const MemorySnippetsCompanion({
    this.id = const Value.absent(),
    this.triggerPhrase = const Value.absent(),
    this.expansionText = const Value.absent(),
    this.usageCount = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemorySnippetsCompanion.insert({
    required String id,
    required String triggerPhrase,
    required String expansionText,
    this.usageCount = const Value.absent(),
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       triggerPhrase = Value(triggerPhrase),
       expansionText = Value(expansionText),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<MemorySnippetEntry> custom({
    Expression<String>? id,
    Expression<String>? triggerPhrase,
    Expression<String>? expansionText,
    Expression<int>? usageCount,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (triggerPhrase != null) 'trigger_phrase': triggerPhrase,
      if (expansionText != null) 'expansion_text': expansionText,
      if (usageCount != null) 'usage_count': usageCount,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemorySnippetsCompanion copyWith({
    Value<String>? id,
    Value<String>? triggerPhrase,
    Value<String>? expansionText,
    Value<int>? usageCount,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return MemorySnippetsCompanion(
      id: id ?? this.id,
      triggerPhrase: triggerPhrase ?? this.triggerPhrase,
      expansionText: expansionText ?? this.expansionText,
      usageCount: usageCount ?? this.usageCount,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (triggerPhrase.present) {
      map['trigger_phrase'] = Variable<String>(triggerPhrase.value);
    }
    if (expansionText.present) {
      map['expansion_text'] = Variable<String>(expansionText.value);
    }
    if (usageCount.present) {
      map['usage_count'] = Variable<int>(usageCount.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemorySnippetsCompanion(')
          ..write('id: $id, ')
          ..write('triggerPhrase: $triggerPhrase, ')
          ..write('expansionText: $expansionText, ')
          ..write('usageCount: $usageCount, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DictationHistoryTable extends DictationHistory
    with TableInfo<$DictationHistoryTable, DictationHistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictationHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawSpokenTextMeta = const VerificationMeta(
    'rawSpokenText',
  );
  @override
  late final GeneratedColumn<String> rawSpokenText = GeneratedColumn<String>(
    'raw_spoken_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _polishedTextMeta = const VerificationMeta(
    'polishedText',
  );
  @override
  late final GeneratedColumn<String> polishedText = GeneratedColumn<String>(
    'polished_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toneUsedMeta = const VerificationMeta(
    'toneUsed',
  );
  @override
  late final GeneratedColumn<String> toneUsed = GeneratedColumn<String>(
    'tone_used',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceLanguageMeta = const VerificationMeta(
    'sourceLanguage',
  );
  @override
  late final GeneratedColumn<String> sourceLanguage = GeneratedColumn<String>(
    'source_language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('AUTO'),
  );
  static const VerificationMeta _targetLanguageMeta = const VerificationMeta(
    'targetLanguage',
  );
  @override
  late final GeneratedColumn<String> targetLanguage = GeneratedColumn<String>(
    'target_language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _hostAppPackageMeta = const VerificationMeta(
    'hostAppPackage',
  );
  @override
  late final GeneratedColumn<String> hostAppPackage = GeneratedColumn<String>(
    'host_app_package',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _latencyMsMeta = const VerificationMeta(
    'latencyMs',
  );
  @override
  late final GeneratedColumn<int> latencyMs = GeneratedColumn<int>(
    'latency_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _userEditedFinalMeta = const VerificationMeta(
    'userEditedFinal',
  );
  @override
  late final GeneratedColumn<String> userEditedFinal = GeneratedColumn<String>(
    'user_edited_final',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    rawSpokenText,
    polishedText,
    toneUsed,
    sourceLanguage,
    targetLanguage,
    hostAppPackage,
    wordCount,
    latencyMs,
    userEditedFinal,
    createdAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictation_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<DictationHistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('raw_spoken_text')) {
      context.handle(
        _rawSpokenTextMeta,
        rawSpokenText.isAcceptableOrUnknown(
          data['raw_spoken_text']!,
          _rawSpokenTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rawSpokenTextMeta);
    }
    if (data.containsKey('polished_text')) {
      context.handle(
        _polishedTextMeta,
        polishedText.isAcceptableOrUnknown(
          data['polished_text']!,
          _polishedTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_polishedTextMeta);
    }
    if (data.containsKey('tone_used')) {
      context.handle(
        _toneUsedMeta,
        toneUsed.isAcceptableOrUnknown(data['tone_used']!, _toneUsedMeta),
      );
    } else if (isInserting) {
      context.missing(_toneUsedMeta);
    }
    if (data.containsKey('source_language')) {
      context.handle(
        _sourceLanguageMeta,
        sourceLanguage.isAcceptableOrUnknown(
          data['source_language']!,
          _sourceLanguageMeta,
        ),
      );
    }
    if (data.containsKey('target_language')) {
      context.handle(
        _targetLanguageMeta,
        targetLanguage.isAcceptableOrUnknown(
          data['target_language']!,
          _targetLanguageMeta,
        ),
      );
    }
    if (data.containsKey('host_app_package')) {
      context.handle(
        _hostAppPackageMeta,
        hostAppPackage.isAcceptableOrUnknown(
          data['host_app_package']!,
          _hostAppPackageMeta,
        ),
      );
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    if (data.containsKey('latency_ms')) {
      context.handle(
        _latencyMsMeta,
        latencyMs.isAcceptableOrUnknown(data['latency_ms']!, _latencyMsMeta),
      );
    }
    if (data.containsKey('user_edited_final')) {
      context.handle(
        _userEditedFinalMeta,
        userEditedFinal.isAcceptableOrUnknown(
          data['user_edited_final']!,
          _userEditedFinalMeta,
        ),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DictationHistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictationHistoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      rawSpokenText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_spoken_text'],
      )!,
      polishedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}polished_text'],
      )!,
      toneUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tone_used'],
      )!,
      sourceLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_language'],
      )!,
      targetLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_language'],
      )!,
      hostAppPackage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host_app_package'],
      ),
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      )!,
      latencyMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}latency_ms'],
      )!,
      userEditedFinal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_edited_final'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
    );
  }

  @override
  $DictationHistoryTable createAlias(String alias) {
    return $DictationHistoryTable(attachedDatabase, alias);
  }
}

class DictationHistoryEntry extends DataClass
    implements Insertable<DictationHistoryEntry> {
  final String id;
  final String rawSpokenText;
  final String polishedText;
  final String toneUsed;
  final String sourceLanguage;
  final String targetLanguage;
  final String? hostAppPackage;
  final int wordCount;
  final int latencyMs;
  final String? userEditedFinal;
  final int createdAtMs;
  const DictationHistoryEntry({
    required this.id,
    required this.rawSpokenText,
    required this.polishedText,
    required this.toneUsed,
    required this.sourceLanguage,
    required this.targetLanguage,
    this.hostAppPackage,
    required this.wordCount,
    required this.latencyMs,
    this.userEditedFinal,
    required this.createdAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['raw_spoken_text'] = Variable<String>(rawSpokenText);
    map['polished_text'] = Variable<String>(polishedText);
    map['tone_used'] = Variable<String>(toneUsed);
    map['source_language'] = Variable<String>(sourceLanguage);
    map['target_language'] = Variable<String>(targetLanguage);
    if (!nullToAbsent || hostAppPackage != null) {
      map['host_app_package'] = Variable<String>(hostAppPackage);
    }
    map['word_count'] = Variable<int>(wordCount);
    map['latency_ms'] = Variable<int>(latencyMs);
    if (!nullToAbsent || userEditedFinal != null) {
      map['user_edited_final'] = Variable<String>(userEditedFinal);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    return map;
  }

  DictationHistoryCompanion toCompanion(bool nullToAbsent) {
    return DictationHistoryCompanion(
      id: Value(id),
      rawSpokenText: Value(rawSpokenText),
      polishedText: Value(polishedText),
      toneUsed: Value(toneUsed),
      sourceLanguage: Value(sourceLanguage),
      targetLanguage: Value(targetLanguage),
      hostAppPackage: hostAppPackage == null && nullToAbsent
          ? const Value.absent()
          : Value(hostAppPackage),
      wordCount: Value(wordCount),
      latencyMs: Value(latencyMs),
      userEditedFinal: userEditedFinal == null && nullToAbsent
          ? const Value.absent()
          : Value(userEditedFinal),
      createdAtMs: Value(createdAtMs),
    );
  }

  factory DictationHistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictationHistoryEntry(
      id: serializer.fromJson<String>(json['id']),
      rawSpokenText: serializer.fromJson<String>(json['rawSpokenText']),
      polishedText: serializer.fromJson<String>(json['polishedText']),
      toneUsed: serializer.fromJson<String>(json['toneUsed']),
      sourceLanguage: serializer.fromJson<String>(json['sourceLanguage']),
      targetLanguage: serializer.fromJson<String>(json['targetLanguage']),
      hostAppPackage: serializer.fromJson<String?>(json['hostAppPackage']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      latencyMs: serializer.fromJson<int>(json['latencyMs']),
      userEditedFinal: serializer.fromJson<String?>(json['userEditedFinal']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'rawSpokenText': serializer.toJson<String>(rawSpokenText),
      'polishedText': serializer.toJson<String>(polishedText),
      'toneUsed': serializer.toJson<String>(toneUsed),
      'sourceLanguage': serializer.toJson<String>(sourceLanguage),
      'targetLanguage': serializer.toJson<String>(targetLanguage),
      'hostAppPackage': serializer.toJson<String?>(hostAppPackage),
      'wordCount': serializer.toJson<int>(wordCount),
      'latencyMs': serializer.toJson<int>(latencyMs),
      'userEditedFinal': serializer.toJson<String?>(userEditedFinal),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
    };
  }

  DictationHistoryEntry copyWith({
    String? id,
    String? rawSpokenText,
    String? polishedText,
    String? toneUsed,
    String? sourceLanguage,
    String? targetLanguage,
    Value<String?> hostAppPackage = const Value.absent(),
    int? wordCount,
    int? latencyMs,
    Value<String?> userEditedFinal = const Value.absent(),
    int? createdAtMs,
  }) => DictationHistoryEntry(
    id: id ?? this.id,
    rawSpokenText: rawSpokenText ?? this.rawSpokenText,
    polishedText: polishedText ?? this.polishedText,
    toneUsed: toneUsed ?? this.toneUsed,
    sourceLanguage: sourceLanguage ?? this.sourceLanguage,
    targetLanguage: targetLanguage ?? this.targetLanguage,
    hostAppPackage: hostAppPackage.present
        ? hostAppPackage.value
        : this.hostAppPackage,
    wordCount: wordCount ?? this.wordCount,
    latencyMs: latencyMs ?? this.latencyMs,
    userEditedFinal: userEditedFinal.present
        ? userEditedFinal.value
        : this.userEditedFinal,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );
  DictationHistoryEntry copyWithCompanion(DictationHistoryCompanion data) {
    return DictationHistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      rawSpokenText: data.rawSpokenText.present
          ? data.rawSpokenText.value
          : this.rawSpokenText,
      polishedText: data.polishedText.present
          ? data.polishedText.value
          : this.polishedText,
      toneUsed: data.toneUsed.present ? data.toneUsed.value : this.toneUsed,
      sourceLanguage: data.sourceLanguage.present
          ? data.sourceLanguage.value
          : this.sourceLanguage,
      targetLanguage: data.targetLanguage.present
          ? data.targetLanguage.value
          : this.targetLanguage,
      hostAppPackage: data.hostAppPackage.present
          ? data.hostAppPackage.value
          : this.hostAppPackage,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      latencyMs: data.latencyMs.present ? data.latencyMs.value : this.latencyMs,
      userEditedFinal: data.userEditedFinal.present
          ? data.userEditedFinal.value
          : this.userEditedFinal,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictationHistoryEntry(')
          ..write('id: $id, ')
          ..write('rawSpokenText: $rawSpokenText, ')
          ..write('polishedText: $polishedText, ')
          ..write('toneUsed: $toneUsed, ')
          ..write('sourceLanguage: $sourceLanguage, ')
          ..write('targetLanguage: $targetLanguage, ')
          ..write('hostAppPackage: $hostAppPackage, ')
          ..write('wordCount: $wordCount, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('userEditedFinal: $userEditedFinal, ')
          ..write('createdAtMs: $createdAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    rawSpokenText,
    polishedText,
    toneUsed,
    sourceLanguage,
    targetLanguage,
    hostAppPackage,
    wordCount,
    latencyMs,
    userEditedFinal,
    createdAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictationHistoryEntry &&
          other.id == this.id &&
          other.rawSpokenText == this.rawSpokenText &&
          other.polishedText == this.polishedText &&
          other.toneUsed == this.toneUsed &&
          other.sourceLanguage == this.sourceLanguage &&
          other.targetLanguage == this.targetLanguage &&
          other.hostAppPackage == this.hostAppPackage &&
          other.wordCount == this.wordCount &&
          other.latencyMs == this.latencyMs &&
          other.userEditedFinal == this.userEditedFinal &&
          other.createdAtMs == this.createdAtMs);
}

class DictationHistoryCompanion extends UpdateCompanion<DictationHistoryEntry> {
  final Value<String> id;
  final Value<String> rawSpokenText;
  final Value<String> polishedText;
  final Value<String> toneUsed;
  final Value<String> sourceLanguage;
  final Value<String> targetLanguage;
  final Value<String?> hostAppPackage;
  final Value<int> wordCount;
  final Value<int> latencyMs;
  final Value<String?> userEditedFinal;
  final Value<int> createdAtMs;
  final Value<int> rowid;
  const DictationHistoryCompanion({
    this.id = const Value.absent(),
    this.rawSpokenText = const Value.absent(),
    this.polishedText = const Value.absent(),
    this.toneUsed = const Value.absent(),
    this.sourceLanguage = const Value.absent(),
    this.targetLanguage = const Value.absent(),
    this.hostAppPackage = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.latencyMs = const Value.absent(),
    this.userEditedFinal = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DictationHistoryCompanion.insert({
    required String id,
    required String rawSpokenText,
    required String polishedText,
    required String toneUsed,
    this.sourceLanguage = const Value.absent(),
    this.targetLanguage = const Value.absent(),
    this.hostAppPackage = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.latencyMs = const Value.absent(),
    this.userEditedFinal = const Value.absent(),
    required int createdAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       rawSpokenText = Value(rawSpokenText),
       polishedText = Value(polishedText),
       toneUsed = Value(toneUsed),
       createdAtMs = Value(createdAtMs);
  static Insertable<DictationHistoryEntry> custom({
    Expression<String>? id,
    Expression<String>? rawSpokenText,
    Expression<String>? polishedText,
    Expression<String>? toneUsed,
    Expression<String>? sourceLanguage,
    Expression<String>? targetLanguage,
    Expression<String>? hostAppPackage,
    Expression<int>? wordCount,
    Expression<int>? latencyMs,
    Expression<String>? userEditedFinal,
    Expression<int>? createdAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rawSpokenText != null) 'raw_spoken_text': rawSpokenText,
      if (polishedText != null) 'polished_text': polishedText,
      if (toneUsed != null) 'tone_used': toneUsed,
      if (sourceLanguage != null) 'source_language': sourceLanguage,
      if (targetLanguage != null) 'target_language': targetLanguage,
      if (hostAppPackage != null) 'host_app_package': hostAppPackage,
      if (wordCount != null) 'word_count': wordCount,
      if (latencyMs != null) 'latency_ms': latencyMs,
      if (userEditedFinal != null) 'user_edited_final': userEditedFinal,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DictationHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? rawSpokenText,
    Value<String>? polishedText,
    Value<String>? toneUsed,
    Value<String>? sourceLanguage,
    Value<String>? targetLanguage,
    Value<String?>? hostAppPackage,
    Value<int>? wordCount,
    Value<int>? latencyMs,
    Value<String?>? userEditedFinal,
    Value<int>? createdAtMs,
    Value<int>? rowid,
  }) {
    return DictationHistoryCompanion(
      id: id ?? this.id,
      rawSpokenText: rawSpokenText ?? this.rawSpokenText,
      polishedText: polishedText ?? this.polishedText,
      toneUsed: toneUsed ?? this.toneUsed,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      hostAppPackage: hostAppPackage ?? this.hostAppPackage,
      wordCount: wordCount ?? this.wordCount,
      latencyMs: latencyMs ?? this.latencyMs,
      userEditedFinal: userEditedFinal ?? this.userEditedFinal,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (rawSpokenText.present) {
      map['raw_spoken_text'] = Variable<String>(rawSpokenText.value);
    }
    if (polishedText.present) {
      map['polished_text'] = Variable<String>(polishedText.value);
    }
    if (toneUsed.present) {
      map['tone_used'] = Variable<String>(toneUsed.value);
    }
    if (sourceLanguage.present) {
      map['source_language'] = Variable<String>(sourceLanguage.value);
    }
    if (targetLanguage.present) {
      map['target_language'] = Variable<String>(targetLanguage.value);
    }
    if (hostAppPackage.present) {
      map['host_app_package'] = Variable<String>(hostAppPackage.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (latencyMs.present) {
      map['latency_ms'] = Variable<int>(latencyMs.value);
    }
    if (userEditedFinal.present) {
      map['user_edited_final'] = Variable<String>(userEditedFinal.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictationHistoryCompanion(')
          ..write('id: $id, ')
          ..write('rawSpokenText: $rawSpokenText, ')
          ..write('polishedText: $polishedText, ')
          ..write('toneUsed: $toneUsed, ')
          ..write('sourceLanguage: $sourceLanguage, ')
          ..write('targetLanguage: $targetLanguage, ')
          ..write('hostAppPackage: $hostAppPackage, ')
          ..write('wordCount: $wordCount, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('userEditedFinal: $userEditedFinal, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$RocDatabase extends GeneratedDatabase {
  _$RocDatabase(QueryExecutor e) : super(e);
  $RocDatabaseManager get managers => $RocDatabaseManager(this);
  late final $MemoryVocabularyTable memoryVocabulary = $MemoryVocabularyTable(
    this,
  );
  late final $MemoryCorrectionPatternsTable memoryCorrectionPatterns =
      $MemoryCorrectionPatternsTable(this);
  late final $MemoryAppStylesTable memoryAppStyles = $MemoryAppStylesTable(
    this,
  );
  late final $MemorySnippetsTable memorySnippets = $MemorySnippetsTable(this);
  late final $DictationHistoryTable dictationHistory = $DictationHistoryTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    memoryVocabulary,
    memoryCorrectionPatterns,
    memoryAppStyles,
    memorySnippets,
    dictationHistory,
  ];
}

typedef $$MemoryVocabularyTableCreateCompanionBuilder =
    MemoryVocabularyCompanion Function({
      required String id,
      required String canonicalTerm,
      Value<String> category,
      Value<String> phoneticCuesJson,
      required String metaphoneKey,
      Value<int> usageCount,
      Value<int> isPinned,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$MemoryVocabularyTableUpdateCompanionBuilder =
    MemoryVocabularyCompanion Function({
      Value<String> id,
      Value<String> canonicalTerm,
      Value<String> category,
      Value<String> phoneticCuesJson,
      Value<String> metaphoneKey,
      Value<int> usageCount,
      Value<int> isPinned,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$MemoryVocabularyTableFilterComposer
    extends Composer<_$RocDatabase, $MemoryVocabularyTable> {
  $$MemoryVocabularyTableFilterComposer({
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

  ColumnFilters<String> get canonicalTerm => $composableBuilder(
    column: $table.canonicalTerm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneticCuesJson => $composableBuilder(
    column: $table.phoneticCuesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metaphoneKey => $composableBuilder(
    column: $table.metaphoneKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usageCount => $composableBuilder(
    column: $table.usageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemoryVocabularyTableOrderingComposer
    extends Composer<_$RocDatabase, $MemoryVocabularyTable> {
  $$MemoryVocabularyTableOrderingComposer({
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

  ColumnOrderings<String> get canonicalTerm => $composableBuilder(
    column: $table.canonicalTerm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneticCuesJson => $composableBuilder(
    column: $table.phoneticCuesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metaphoneKey => $composableBuilder(
    column: $table.metaphoneKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usageCount => $composableBuilder(
    column: $table.usageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemoryVocabularyTableAnnotationComposer
    extends Composer<_$RocDatabase, $MemoryVocabularyTable> {
  $$MemoryVocabularyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get canonicalTerm => $composableBuilder(
    column: $table.canonicalTerm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get phoneticCuesJson => $composableBuilder(
    column: $table.phoneticCuesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metaphoneKey => $composableBuilder(
    column: $table.metaphoneKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get usageCount => $composableBuilder(
    column: $table.usageCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$MemoryVocabularyTableTableManager
    extends
        RootTableManager<
          _$RocDatabase,
          $MemoryVocabularyTable,
          MemoryVocabularyEntry,
          $$MemoryVocabularyTableFilterComposer,
          $$MemoryVocabularyTableOrderingComposer,
          $$MemoryVocabularyTableAnnotationComposer,
          $$MemoryVocabularyTableCreateCompanionBuilder,
          $$MemoryVocabularyTableUpdateCompanionBuilder,
          (
            MemoryVocabularyEntry,
            BaseReferences<
              _$RocDatabase,
              $MemoryVocabularyTable,
              MemoryVocabularyEntry
            >,
          ),
          MemoryVocabularyEntry,
          PrefetchHooks Function()
        > {
  $$MemoryVocabularyTableTableManager(
    _$RocDatabase db,
    $MemoryVocabularyTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoryVocabularyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoryVocabularyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoryVocabularyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> canonicalTerm = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> phoneticCuesJson = const Value.absent(),
                Value<String> metaphoneKey = const Value.absent(),
                Value<int> usageCount = const Value.absent(),
                Value<int> isPinned = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemoryVocabularyCompanion(
                id: id,
                canonicalTerm: canonicalTerm,
                category: category,
                phoneticCuesJson: phoneticCuesJson,
                metaphoneKey: metaphoneKey,
                usageCount: usageCount,
                isPinned: isPinned,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String canonicalTerm,
                Value<String> category = const Value.absent(),
                Value<String> phoneticCuesJson = const Value.absent(),
                required String metaphoneKey,
                Value<int> usageCount = const Value.absent(),
                Value<int> isPinned = const Value.absent(),
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => MemoryVocabularyCompanion.insert(
                id: id,
                canonicalTerm: canonicalTerm,
                category: category,
                phoneticCuesJson: phoneticCuesJson,
                metaphoneKey: metaphoneKey,
                usageCount: usageCount,
                isPinned: isPinned,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MemoryVocabularyTable, MemoryVocabularyEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$RocDatabase,
                    $MemoryVocabularyTable,
                    MemoryVocabularyEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemoryVocabularyTableProcessedTableManager =
    ProcessedTableManager<
      _$RocDatabase,
      $MemoryVocabularyTable,
      MemoryVocabularyEntry,
      $$MemoryVocabularyTableFilterComposer,
      $$MemoryVocabularyTableOrderingComposer,
      $$MemoryVocabularyTableAnnotationComposer,
      $$MemoryVocabularyTableCreateCompanionBuilder,
      $$MemoryVocabularyTableUpdateCompanionBuilder,
      (
        MemoryVocabularyEntry,
        BaseReferences<
          _$RocDatabase,
          $MemoryVocabularyTable,
          MemoryVocabularyEntry
        >,
      ),
      MemoryVocabularyEntry,
      PrefetchHooks Function()
    >;
typedef $$MemoryCorrectionPatternsTableCreateCompanionBuilder =
    MemoryCorrectionPatternsCompanion Function({
      required String id,
      required String spokenPattern,
      required String preferredReplacement,
      Value<double> confidence,
      Value<int> occurrenceCount,
      Value<int> isEnabled,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$MemoryCorrectionPatternsTableUpdateCompanionBuilder =
    MemoryCorrectionPatternsCompanion Function({
      Value<String> id,
      Value<String> spokenPattern,
      Value<String> preferredReplacement,
      Value<double> confidence,
      Value<int> occurrenceCount,
      Value<int> isEnabled,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$MemoryCorrectionPatternsTableFilterComposer
    extends Composer<_$RocDatabase, $MemoryCorrectionPatternsTable> {
  $$MemoryCorrectionPatternsTableFilterComposer({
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

  ColumnFilters<String> get spokenPattern => $composableBuilder(
    column: $table.spokenPattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredReplacement => $composableBuilder(
    column: $table.preferredReplacement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurrenceCount => $composableBuilder(
    column: $table.occurrenceCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemoryCorrectionPatternsTableOrderingComposer
    extends Composer<_$RocDatabase, $MemoryCorrectionPatternsTable> {
  $$MemoryCorrectionPatternsTableOrderingComposer({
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

  ColumnOrderings<String> get spokenPattern => $composableBuilder(
    column: $table.spokenPattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredReplacement => $composableBuilder(
    column: $table.preferredReplacement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurrenceCount => $composableBuilder(
    column: $table.occurrenceCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemoryCorrectionPatternsTableAnnotationComposer
    extends Composer<_$RocDatabase, $MemoryCorrectionPatternsTable> {
  $$MemoryCorrectionPatternsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get spokenPattern => $composableBuilder(
    column: $table.spokenPattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredReplacement => $composableBuilder(
    column: $table.preferredReplacement,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurrenceCount => $composableBuilder(
    column: $table.occurrenceCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$MemoryCorrectionPatternsTableTableManager
    extends
        RootTableManager<
          _$RocDatabase,
          $MemoryCorrectionPatternsTable,
          MemoryCorrectionPatternEntry,
          $$MemoryCorrectionPatternsTableFilterComposer,
          $$MemoryCorrectionPatternsTableOrderingComposer,
          $$MemoryCorrectionPatternsTableAnnotationComposer,
          $$MemoryCorrectionPatternsTableCreateCompanionBuilder,
          $$MemoryCorrectionPatternsTableUpdateCompanionBuilder,
          (
            MemoryCorrectionPatternEntry,
            BaseReferences<
              _$RocDatabase,
              $MemoryCorrectionPatternsTable,
              MemoryCorrectionPatternEntry
            >,
          ),
          MemoryCorrectionPatternEntry,
          PrefetchHooks Function()
        > {
  $$MemoryCorrectionPatternsTableTableManager(
    _$RocDatabase db,
    $MemoryCorrectionPatternsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoryCorrectionPatternsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MemoryCorrectionPatternsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MemoryCorrectionPatternsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> spokenPattern = const Value.absent(),
                Value<String> preferredReplacement = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<int> occurrenceCount = const Value.absent(),
                Value<int> isEnabled = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemoryCorrectionPatternsCompanion(
                id: id,
                spokenPattern: spokenPattern,
                preferredReplacement: preferredReplacement,
                confidence: confidence,
                occurrenceCount: occurrenceCount,
                isEnabled: isEnabled,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String spokenPattern,
                required String preferredReplacement,
                Value<double> confidence = const Value.absent(),
                Value<int> occurrenceCount = const Value.absent(),
                Value<int> isEnabled = const Value.absent(),
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => MemoryCorrectionPatternsCompanion.insert(
                id: id,
                spokenPattern: spokenPattern,
                preferredReplacement: preferredReplacement,
                confidence: confidence,
                occurrenceCount: occurrenceCount,
                isEnabled: isEnabled,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MemoryCorrectionPatternsTable,
                    MemoryCorrectionPatternEntry
                  >(table),
                  BaseReferences<
                    _$RocDatabase,
                    $MemoryCorrectionPatternsTable,
                    MemoryCorrectionPatternEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemoryCorrectionPatternsTableProcessedTableManager =
    ProcessedTableManager<
      _$RocDatabase,
      $MemoryCorrectionPatternsTable,
      MemoryCorrectionPatternEntry,
      $$MemoryCorrectionPatternsTableFilterComposer,
      $$MemoryCorrectionPatternsTableOrderingComposer,
      $$MemoryCorrectionPatternsTableAnnotationComposer,
      $$MemoryCorrectionPatternsTableCreateCompanionBuilder,
      $$MemoryCorrectionPatternsTableUpdateCompanionBuilder,
      (
        MemoryCorrectionPatternEntry,
        BaseReferences<
          _$RocDatabase,
          $MemoryCorrectionPatternsTable,
          MemoryCorrectionPatternEntry
        >,
      ),
      MemoryCorrectionPatternEntry,
      PrefetchHooks Function()
    >;
typedef $$MemoryAppStylesTableCreateCompanionBuilder =
    MemoryAppStylesCompanion Function({
      required String hostPackageId,
      required String displayAppName,
      Value<String> preferredTone,
      Value<String> englishVariant,
      Value<String?> customStyleNote,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$MemoryAppStylesTableUpdateCompanionBuilder =
    MemoryAppStylesCompanion Function({
      Value<String> hostPackageId,
      Value<String> displayAppName,
      Value<String> preferredTone,
      Value<String> englishVariant,
      Value<String?> customStyleNote,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$MemoryAppStylesTableFilterComposer
    extends Composer<_$RocDatabase, $MemoryAppStylesTable> {
  $$MemoryAppStylesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get hostPackageId => $composableBuilder(
    column: $table.hostPackageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayAppName => $composableBuilder(
    column: $table.displayAppName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredTone => $composableBuilder(
    column: $table.preferredTone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get englishVariant => $composableBuilder(
    column: $table.englishVariant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customStyleNote => $composableBuilder(
    column: $table.customStyleNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemoryAppStylesTableOrderingComposer
    extends Composer<_$RocDatabase, $MemoryAppStylesTable> {
  $$MemoryAppStylesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get hostPackageId => $composableBuilder(
    column: $table.hostPackageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayAppName => $composableBuilder(
    column: $table.displayAppName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredTone => $composableBuilder(
    column: $table.preferredTone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get englishVariant => $composableBuilder(
    column: $table.englishVariant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customStyleNote => $composableBuilder(
    column: $table.customStyleNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemoryAppStylesTableAnnotationComposer
    extends Composer<_$RocDatabase, $MemoryAppStylesTable> {
  $$MemoryAppStylesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get hostPackageId => $composableBuilder(
    column: $table.hostPackageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayAppName => $composableBuilder(
    column: $table.displayAppName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredTone => $composableBuilder(
    column: $table.preferredTone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get englishVariant => $composableBuilder(
    column: $table.englishVariant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customStyleNote => $composableBuilder(
    column: $table.customStyleNote,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$MemoryAppStylesTableTableManager
    extends
        RootTableManager<
          _$RocDatabase,
          $MemoryAppStylesTable,
          MemoryAppStyleEntry,
          $$MemoryAppStylesTableFilterComposer,
          $$MemoryAppStylesTableOrderingComposer,
          $$MemoryAppStylesTableAnnotationComposer,
          $$MemoryAppStylesTableCreateCompanionBuilder,
          $$MemoryAppStylesTableUpdateCompanionBuilder,
          (
            MemoryAppStyleEntry,
            BaseReferences<
              _$RocDatabase,
              $MemoryAppStylesTable,
              MemoryAppStyleEntry
            >,
          ),
          MemoryAppStyleEntry,
          PrefetchHooks Function()
        > {
  $$MemoryAppStylesTableTableManager(
    _$RocDatabase db,
    $MemoryAppStylesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoryAppStylesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoryAppStylesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoryAppStylesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hostPackageId = const Value.absent(),
                Value<String> displayAppName = const Value.absent(),
                Value<String> preferredTone = const Value.absent(),
                Value<String> englishVariant = const Value.absent(),
                Value<String?> customStyleNote = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemoryAppStylesCompanion(
                hostPackageId: hostPackageId,
                displayAppName: displayAppName,
                preferredTone: preferredTone,
                englishVariant: englishVariant,
                customStyleNote: customStyleNote,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String hostPackageId,
                required String displayAppName,
                Value<String> preferredTone = const Value.absent(),
                Value<String> englishVariant = const Value.absent(),
                Value<String?> customStyleNote = const Value.absent(),
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => MemoryAppStylesCompanion.insert(
                hostPackageId: hostPackageId,
                displayAppName: displayAppName,
                preferredTone: preferredTone,
                englishVariant: englishVariant,
                customStyleNote: customStyleNote,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MemoryAppStylesTable, MemoryAppStyleEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$RocDatabase,
                    $MemoryAppStylesTable,
                    MemoryAppStyleEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemoryAppStylesTableProcessedTableManager =
    ProcessedTableManager<
      _$RocDatabase,
      $MemoryAppStylesTable,
      MemoryAppStyleEntry,
      $$MemoryAppStylesTableFilterComposer,
      $$MemoryAppStylesTableOrderingComposer,
      $$MemoryAppStylesTableAnnotationComposer,
      $$MemoryAppStylesTableCreateCompanionBuilder,
      $$MemoryAppStylesTableUpdateCompanionBuilder,
      (
        MemoryAppStyleEntry,
        BaseReferences<
          _$RocDatabase,
          $MemoryAppStylesTable,
          MemoryAppStyleEntry
        >,
      ),
      MemoryAppStyleEntry,
      PrefetchHooks Function()
    >;
typedef $$MemorySnippetsTableCreateCompanionBuilder =
    MemorySnippetsCompanion Function({
      required String id,
      required String triggerPhrase,
      required String expansionText,
      Value<int> usageCount,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$MemorySnippetsTableUpdateCompanionBuilder =
    MemorySnippetsCompanion Function({
      Value<String> id,
      Value<String> triggerPhrase,
      Value<String> expansionText,
      Value<int> usageCount,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$MemorySnippetsTableFilterComposer
    extends Composer<_$RocDatabase, $MemorySnippetsTable> {
  $$MemorySnippetsTableFilterComposer({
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

  ColumnFilters<String> get triggerPhrase => $composableBuilder(
    column: $table.triggerPhrase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expansionText => $composableBuilder(
    column: $table.expansionText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usageCount => $composableBuilder(
    column: $table.usageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemorySnippetsTableOrderingComposer
    extends Composer<_$RocDatabase, $MemorySnippetsTable> {
  $$MemorySnippetsTableOrderingComposer({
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

  ColumnOrderings<String> get triggerPhrase => $composableBuilder(
    column: $table.triggerPhrase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expansionText => $composableBuilder(
    column: $table.expansionText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usageCount => $composableBuilder(
    column: $table.usageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemorySnippetsTableAnnotationComposer
    extends Composer<_$RocDatabase, $MemorySnippetsTable> {
  $$MemorySnippetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get triggerPhrase => $composableBuilder(
    column: $table.triggerPhrase,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expansionText => $composableBuilder(
    column: $table.expansionText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get usageCount => $composableBuilder(
    column: $table.usageCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$MemorySnippetsTableTableManager
    extends
        RootTableManager<
          _$RocDatabase,
          $MemorySnippetsTable,
          MemorySnippetEntry,
          $$MemorySnippetsTableFilterComposer,
          $$MemorySnippetsTableOrderingComposer,
          $$MemorySnippetsTableAnnotationComposer,
          $$MemorySnippetsTableCreateCompanionBuilder,
          $$MemorySnippetsTableUpdateCompanionBuilder,
          (
            MemorySnippetEntry,
            BaseReferences<
              _$RocDatabase,
              $MemorySnippetsTable,
              MemorySnippetEntry
            >,
          ),
          MemorySnippetEntry,
          PrefetchHooks Function()
        > {
  $$MemorySnippetsTableTableManager(
    _$RocDatabase db,
    $MemorySnippetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemorySnippetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemorySnippetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemorySnippetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> triggerPhrase = const Value.absent(),
                Value<String> expansionText = const Value.absent(),
                Value<int> usageCount = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemorySnippetsCompanion(
                id: id,
                triggerPhrase: triggerPhrase,
                expansionText: expansionText,
                usageCount: usageCount,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String triggerPhrase,
                required String expansionText,
                Value<int> usageCount = const Value.absent(),
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => MemorySnippetsCompanion.insert(
                id: id,
                triggerPhrase: triggerPhrase,
                expansionText: expansionText,
                usageCount: usageCount,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MemorySnippetsTable, MemorySnippetEntry>(table),
                  BaseReferences<
                    _$RocDatabase,
                    $MemorySnippetsTable,
                    MemorySnippetEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemorySnippetsTableProcessedTableManager =
    ProcessedTableManager<
      _$RocDatabase,
      $MemorySnippetsTable,
      MemorySnippetEntry,
      $$MemorySnippetsTableFilterComposer,
      $$MemorySnippetsTableOrderingComposer,
      $$MemorySnippetsTableAnnotationComposer,
      $$MemorySnippetsTableCreateCompanionBuilder,
      $$MemorySnippetsTableUpdateCompanionBuilder,
      (
        MemorySnippetEntry,
        BaseReferences<_$RocDatabase, $MemorySnippetsTable, MemorySnippetEntry>,
      ),
      MemorySnippetEntry,
      PrefetchHooks Function()
    >;
typedef $$DictationHistoryTableCreateCompanionBuilder =
    DictationHistoryCompanion Function({
      required String id,
      required String rawSpokenText,
      required String polishedText,
      required String toneUsed,
      Value<String> sourceLanguage,
      Value<String> targetLanguage,
      Value<String?> hostAppPackage,
      Value<int> wordCount,
      Value<int> latencyMs,
      Value<String?> userEditedFinal,
      required int createdAtMs,
      Value<int> rowid,
    });
typedef $$DictationHistoryTableUpdateCompanionBuilder =
    DictationHistoryCompanion Function({
      Value<String> id,
      Value<String> rawSpokenText,
      Value<String> polishedText,
      Value<String> toneUsed,
      Value<String> sourceLanguage,
      Value<String> targetLanguage,
      Value<String?> hostAppPackage,
      Value<int> wordCount,
      Value<int> latencyMs,
      Value<String?> userEditedFinal,
      Value<int> createdAtMs,
      Value<int> rowid,
    });

class $$DictationHistoryTableFilterComposer
    extends Composer<_$RocDatabase, $DictationHistoryTable> {
  $$DictationHistoryTableFilterComposer({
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

  ColumnFilters<String> get rawSpokenText => $composableBuilder(
    column: $table.rawSpokenText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get polishedText => $composableBuilder(
    column: $table.polishedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toneUsed => $composableBuilder(
    column: $table.toneUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceLanguage => $composableBuilder(
    column: $table.sourceLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetLanguage => $composableBuilder(
    column: $table.targetLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hostAppPackage => $composableBuilder(
    column: $table.hostAppPackage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userEditedFinal => $composableBuilder(
    column: $table.userEditedFinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DictationHistoryTableOrderingComposer
    extends Composer<_$RocDatabase, $DictationHistoryTable> {
  $$DictationHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get rawSpokenText => $composableBuilder(
    column: $table.rawSpokenText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polishedText => $composableBuilder(
    column: $table.polishedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toneUsed => $composableBuilder(
    column: $table.toneUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLanguage => $composableBuilder(
    column: $table.sourceLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetLanguage => $composableBuilder(
    column: $table.targetLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hostAppPackage => $composableBuilder(
    column: $table.hostAppPackage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userEditedFinal => $composableBuilder(
    column: $table.userEditedFinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DictationHistoryTableAnnotationComposer
    extends Composer<_$RocDatabase, $DictationHistoryTable> {
  $$DictationHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rawSpokenText => $composableBuilder(
    column: $table.rawSpokenText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get polishedText => $composableBuilder(
    column: $table.polishedText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toneUsed =>
      $composableBuilder(column: $table.toneUsed, builder: (column) => column);

  GeneratedColumn<String> get sourceLanguage => $composableBuilder(
    column: $table.sourceLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetLanguage => $composableBuilder(
    column: $table.targetLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hostAppPackage => $composableBuilder(
    column: $table.hostAppPackage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<int> get latencyMs =>
      $composableBuilder(column: $table.latencyMs, builder: (column) => column);

  GeneratedColumn<String> get userEditedFinal => $composableBuilder(
    column: $table.userEditedFinal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );
}

class $$DictationHistoryTableTableManager
    extends
        RootTableManager<
          _$RocDatabase,
          $DictationHistoryTable,
          DictationHistoryEntry,
          $$DictationHistoryTableFilterComposer,
          $$DictationHistoryTableOrderingComposer,
          $$DictationHistoryTableAnnotationComposer,
          $$DictationHistoryTableCreateCompanionBuilder,
          $$DictationHistoryTableUpdateCompanionBuilder,
          (
            DictationHistoryEntry,
            BaseReferences<
              _$RocDatabase,
              $DictationHistoryTable,
              DictationHistoryEntry
            >,
          ),
          DictationHistoryEntry,
          PrefetchHooks Function()
        > {
  $$DictationHistoryTableTableManager(
    _$RocDatabase db,
    $DictationHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DictationHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DictationHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DictationHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> rawSpokenText = const Value.absent(),
                Value<String> polishedText = const Value.absent(),
                Value<String> toneUsed = const Value.absent(),
                Value<String> sourceLanguage = const Value.absent(),
                Value<String> targetLanguage = const Value.absent(),
                Value<String?> hostAppPackage = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<int> latencyMs = const Value.absent(),
                Value<String?> userEditedFinal = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DictationHistoryCompanion(
                id: id,
                rawSpokenText: rawSpokenText,
                polishedText: polishedText,
                toneUsed: toneUsed,
                sourceLanguage: sourceLanguage,
                targetLanguage: targetLanguage,
                hostAppPackage: hostAppPackage,
                wordCount: wordCount,
                latencyMs: latencyMs,
                userEditedFinal: userEditedFinal,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String rawSpokenText,
                required String polishedText,
                required String toneUsed,
                Value<String> sourceLanguage = const Value.absent(),
                Value<String> targetLanguage = const Value.absent(),
                Value<String?> hostAppPackage = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<int> latencyMs = const Value.absent(),
                Value<String?> userEditedFinal = const Value.absent(),
                required int createdAtMs,
                Value<int> rowid = const Value.absent(),
              }) => DictationHistoryCompanion.insert(
                id: id,
                rawSpokenText: rawSpokenText,
                polishedText: polishedText,
                toneUsed: toneUsed,
                sourceLanguage: sourceLanguage,
                targetLanguage: targetLanguage,
                hostAppPackage: hostAppPackage,
                wordCount: wordCount,
                latencyMs: latencyMs,
                userEditedFinal: userEditedFinal,
                createdAtMs: createdAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DictationHistoryTable, DictationHistoryEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$RocDatabase,
                    $DictationHistoryTable,
                    DictationHistoryEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DictationHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$RocDatabase,
      $DictationHistoryTable,
      DictationHistoryEntry,
      $$DictationHistoryTableFilterComposer,
      $$DictationHistoryTableOrderingComposer,
      $$DictationHistoryTableAnnotationComposer,
      $$DictationHistoryTableCreateCompanionBuilder,
      $$DictationHistoryTableUpdateCompanionBuilder,
      (
        DictationHistoryEntry,
        BaseReferences<
          _$RocDatabase,
          $DictationHistoryTable,
          DictationHistoryEntry
        >,
      ),
      DictationHistoryEntry,
      PrefetchHooks Function()
    >;

class $RocDatabaseManager {
  final _$RocDatabase _db;
  $RocDatabaseManager(this._db);
  $$MemoryVocabularyTableTableManager get memoryVocabulary =>
      $$MemoryVocabularyTableTableManager(_db, _db.memoryVocabulary);
  $$MemoryCorrectionPatternsTableTableManager get memoryCorrectionPatterns =>
      $$MemoryCorrectionPatternsTableTableManager(
        _db,
        _db.memoryCorrectionPatterns,
      );
  $$MemoryAppStylesTableTableManager get memoryAppStyles =>
      $$MemoryAppStylesTableTableManager(_db, _db.memoryAppStyles);
  $$MemorySnippetsTableTableManager get memorySnippets =>
      $$MemorySnippetsTableTableManager(_db, _db.memorySnippets);
  $$DictationHistoryTableTableManager get dictationHistory =>
      $$DictationHistoryTableTableManager(_db, _db.dictationHistory);
}
