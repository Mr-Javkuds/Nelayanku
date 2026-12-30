// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_lokal.dart';

// ignore_for_file: type=lint
class $AntreanSinkronTable extends AntreanSinkron
    with TableInfo<$AntreanSinkronTable, ItemAntreanSinkron> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AntreanSinkronTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nomorUrutMeta = const VerificationMeta(
    'nomorUrut',
  );
  @override
  late final GeneratedColumn<int> nomorUrut = GeneratedColumn<int>(
    'nomor_urut',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _idOperasiMeta = const VerificationMeta(
    'idOperasi',
  );
  @override
  late final GeneratedColumn<String> idOperasi = GeneratedColumn<String>(
    'id_operasi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntitasSinkron, String> entitas =
      GeneratedColumn<String>(
        'entitas',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntitasSinkron>($AntreanSinkronTable.$converterentitas);
  @override
  late final GeneratedColumnWithTypeConverter<OperasiSinkron, String> operasi =
      GeneratedColumn<String>(
        'operasi',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OperasiSinkron>($AntreanSinkronTable.$converteroperasi);
  static const VerificationMeta _idLokalMeta = const VerificationMeta(
    'idLokal',
  );
  @override
  late final GeneratedColumn<String> idLokal = GeneratedColumn<String>(
    'id_lokal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> waktuPerubahan =
      GeneratedColumn<String>(
        'waktu_perubahan',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AntreanSinkronTable.$converterwaktuPerubahan);
  @override
  late final GeneratedColumnWithTypeConverter<StatusSinkron, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(StatusSinkron.menunggu.nilai),
      ).withConverter<StatusSinkron>($AntreanSinkronTable.$converterstatus);
  static const VerificationMeta _kodePenolakanMeta = const VerificationMeta(
    'kodePenolakan',
  );
  @override
  late final GeneratedColumn<String> kodePenolakan = GeneratedColumn<String>(
    'kode_penolakan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesanPenolakanMeta = const VerificationMeta(
    'pesanPenolakan',
  );
  @override
  late final GeneratedColumn<String> pesanPenolakan = GeneratedColumn<String>(
    'pesan_penolakan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    nomorUrut,
    idOperasi,
    entitas,
    operasi,
    idLokal,
    data,
    waktuPerubahan,
    status,
    kodePenolakan,
    pesanPenolakan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'antrean_sinkron';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemAntreanSinkron> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('nomor_urut')) {
      context.handle(
        _nomorUrutMeta,
        nomorUrut.isAcceptableOrUnknown(data['nomor_urut']!, _nomorUrutMeta),
      );
    }
    if (data.containsKey('id_operasi')) {
      context.handle(
        _idOperasiMeta,
        idOperasi.isAcceptableOrUnknown(data['id_operasi']!, _idOperasiMeta),
      );
    } else if (isInserting) {
      context.missing(_idOperasiMeta);
    }
    if (data.containsKey('id_lokal')) {
      context.handle(
        _idLokalMeta,
        idLokal.isAcceptableOrUnknown(data['id_lokal']!, _idLokalMeta),
      );
    } else if (isInserting) {
      context.missing(_idLokalMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    }
    if (data.containsKey('kode_penolakan')) {
      context.handle(
        _kodePenolakanMeta,
        kodePenolakan.isAcceptableOrUnknown(
          data['kode_penolakan']!,
          _kodePenolakanMeta,
        ),
      );
    }
    if (data.containsKey('pesan_penolakan')) {
      context.handle(
        _pesanPenolakanMeta,
        pesanPenolakan.isAcceptableOrUnknown(
          data['pesan_penolakan']!,
          _pesanPenolakanMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nomorUrut};
  @override
  ItemAntreanSinkron map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemAntreanSinkron(
      nomorUrut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nomor_urut'],
      )!,
      idOperasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_operasi'],
      )!,
      entitas: $AntreanSinkronTable.$converterentitas.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}entitas'],
        )!,
      ),
      operasi: $AntreanSinkronTable.$converteroperasi.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}operasi'],
        )!,
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      ),
      waktuPerubahan: $AntreanSinkronTable.$converterwaktuPerubahan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}waktu_perubahan'],
        )!,
      ),
      status: $AntreanSinkronTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      kodePenolakan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode_penolakan'],
      ),
      pesanPenolakan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesan_penolakan'],
      ),
    );
  }

  @override
  $AntreanSinkronTable createAlias(String alias) {
    return $AntreanSinkronTable(attachedDatabase, alias);
  }

  static TypeConverter<EntitasSinkron, String> $converterentitas =
      const KonverterEntitasSinkron();
  static TypeConverter<OperasiSinkron, String> $converteroperasi =
      const KonverterOperasiSinkron();
  static TypeConverter<DateTime, String> $converterwaktuPerubahan =
      const KonverterWaktuUtc();
  static TypeConverter<StatusSinkron, String> $converterstatus =
      const KonverterStatusSinkron();
}

class ItemAntreanSinkron extends DataClass
    implements Insertable<ItemAntreanSinkron> {
  /// Nomor urut otomatis untuk menjaga urutan kirim FIFO sesuai waktu dibuat.
  final int nomorUrut;

  /// UUID unik per operasi yang dikirim ke `POST /sync`.
  final String idOperasi;

  /// Nama entitas persis seperti `contracts/openapi.yaml`.
  final EntitasSinkron entitas;

  /// Jenis operasi persis seperti `contracts/openapi.yaml`.
  final OperasiSinkron operasi;

  /// UUID lokal entitas yang diubah.
  final String idLokal;

  /// Isi operasi dalam format JSON teks. Boleh kosong untuk operasi `hapus`.
  final String? data;

  /// Waktu perubahan dalam UTC (ISO 8601).
  final DateTime waktuPerubahan;

  /// Status sinkronisasi operasi.
  final StatusSinkron status;

  /// Kode penolakan dari server bila status [StatusSinkron.ditolak].
  final String? kodePenolakan;

  /// Pesan penolakan dari server untuk layar Perlu diperbaiki.
  final String? pesanPenolakan;
  const ItemAntreanSinkron({
    required this.nomorUrut,
    required this.idOperasi,
    required this.entitas,
    required this.operasi,
    required this.idLokal,
    this.data,
    required this.waktuPerubahan,
    required this.status,
    this.kodePenolakan,
    this.pesanPenolakan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['nomor_urut'] = Variable<int>(nomorUrut);
    map['id_operasi'] = Variable<String>(idOperasi);
    {
      map['entitas'] = Variable<String>(
        $AntreanSinkronTable.$converterentitas.toSql(entitas),
      );
    }
    {
      map['operasi'] = Variable<String>(
        $AntreanSinkronTable.$converteroperasi.toSql(operasi),
      );
    }
    map['id_lokal'] = Variable<String>(idLokal);
    if (!nullToAbsent || data != null) {
      map['data'] = Variable<String>(data);
    }
    {
      map['waktu_perubahan'] = Variable<String>(
        $AntreanSinkronTable.$converterwaktuPerubahan.toSql(waktuPerubahan),
      );
    }
    {
      map['status'] = Variable<String>(
        $AntreanSinkronTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || kodePenolakan != null) {
      map['kode_penolakan'] = Variable<String>(kodePenolakan);
    }
    if (!nullToAbsent || pesanPenolakan != null) {
      map['pesan_penolakan'] = Variable<String>(pesanPenolakan);
    }
    return map;
  }

  AntreanSinkronCompanion toCompanion(bool nullToAbsent) {
    return AntreanSinkronCompanion(
      nomorUrut: Value(nomorUrut),
      idOperasi: Value(idOperasi),
      entitas: Value(entitas),
      operasi: Value(operasi),
      idLokal: Value(idLokal),
      data: data == null && nullToAbsent ? const Value.absent() : Value(data),
      waktuPerubahan: Value(waktuPerubahan),
      status: Value(status),
      kodePenolakan: kodePenolakan == null && nullToAbsent
          ? const Value.absent()
          : Value(kodePenolakan),
      pesanPenolakan: pesanPenolakan == null && nullToAbsent
          ? const Value.absent()
          : Value(pesanPenolakan),
    );
  }

  factory ItemAntreanSinkron.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemAntreanSinkron(
      nomorUrut: serializer.fromJson<int>(json['nomorUrut']),
      idOperasi: serializer.fromJson<String>(json['idOperasi']),
      entitas: serializer.fromJson<EntitasSinkron>(json['entitas']),
      operasi: serializer.fromJson<OperasiSinkron>(json['operasi']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      data: serializer.fromJson<String?>(json['data']),
      waktuPerubahan: serializer.fromJson<DateTime>(json['waktuPerubahan']),
      status: serializer.fromJson<StatusSinkron>(json['status']),
      kodePenolakan: serializer.fromJson<String?>(json['kodePenolakan']),
      pesanPenolakan: serializer.fromJson<String?>(json['pesanPenolakan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nomorUrut': serializer.toJson<int>(nomorUrut),
      'idOperasi': serializer.toJson<String>(idOperasi),
      'entitas': serializer.toJson<EntitasSinkron>(entitas),
      'operasi': serializer.toJson<OperasiSinkron>(operasi),
      'idLokal': serializer.toJson<String>(idLokal),
      'data': serializer.toJson<String?>(data),
      'waktuPerubahan': serializer.toJson<DateTime>(waktuPerubahan),
      'status': serializer.toJson<StatusSinkron>(status),
      'kodePenolakan': serializer.toJson<String?>(kodePenolakan),
      'pesanPenolakan': serializer.toJson<String?>(pesanPenolakan),
    };
  }

  ItemAntreanSinkron copyWith({
    int? nomorUrut,
    String? idOperasi,
    EntitasSinkron? entitas,
    OperasiSinkron? operasi,
    String? idLokal,
    Value<String?> data = const Value.absent(),
    DateTime? waktuPerubahan,
    StatusSinkron? status,
    Value<String?> kodePenolakan = const Value.absent(),
    Value<String?> pesanPenolakan = const Value.absent(),
  }) => ItemAntreanSinkron(
    nomorUrut: nomorUrut ?? this.nomorUrut,
    idOperasi: idOperasi ?? this.idOperasi,
    entitas: entitas ?? this.entitas,
    operasi: operasi ?? this.operasi,
    idLokal: idLokal ?? this.idLokal,
    data: data.present ? data.value : this.data,
    waktuPerubahan: waktuPerubahan ?? this.waktuPerubahan,
    status: status ?? this.status,
    kodePenolakan: kodePenolakan.present
        ? kodePenolakan.value
        : this.kodePenolakan,
    pesanPenolakan: pesanPenolakan.present
        ? pesanPenolakan.value
        : this.pesanPenolakan,
  );
  ItemAntreanSinkron copyWithCompanion(AntreanSinkronCompanion data) {
    return ItemAntreanSinkron(
      nomorUrut: data.nomorUrut.present ? data.nomorUrut.value : this.nomorUrut,
      idOperasi: data.idOperasi.present ? data.idOperasi.value : this.idOperasi,
      entitas: data.entitas.present ? data.entitas.value : this.entitas,
      operasi: data.operasi.present ? data.operasi.value : this.operasi,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      data: data.data.present ? data.data.value : this.data,
      waktuPerubahan: data.waktuPerubahan.present
          ? data.waktuPerubahan.value
          : this.waktuPerubahan,
      status: data.status.present ? data.status.value : this.status,
      kodePenolakan: data.kodePenolakan.present
          ? data.kodePenolakan.value
          : this.kodePenolakan,
      pesanPenolakan: data.pesanPenolakan.present
          ? data.pesanPenolakan.value
          : this.pesanPenolakan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemAntreanSinkron(')
          ..write('nomorUrut: $nomorUrut, ')
          ..write('idOperasi: $idOperasi, ')
          ..write('entitas: $entitas, ')
          ..write('operasi: $operasi, ')
          ..write('idLokal: $idLokal, ')
          ..write('data: $data, ')
          ..write('waktuPerubahan: $waktuPerubahan, ')
          ..write('status: $status, ')
          ..write('kodePenolakan: $kodePenolakan, ')
          ..write('pesanPenolakan: $pesanPenolakan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    nomorUrut,
    idOperasi,
    entitas,
    operasi,
    idLokal,
    data,
    waktuPerubahan,
    status,
    kodePenolakan,
    pesanPenolakan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemAntreanSinkron &&
          other.nomorUrut == this.nomorUrut &&
          other.idOperasi == this.idOperasi &&
          other.entitas == this.entitas &&
          other.operasi == this.operasi &&
          other.idLokal == this.idLokal &&
          other.data == this.data &&
          other.waktuPerubahan == this.waktuPerubahan &&
          other.status == this.status &&
          other.kodePenolakan == this.kodePenolakan &&
          other.pesanPenolakan == this.pesanPenolakan);
}

class AntreanSinkronCompanion extends UpdateCompanion<ItemAntreanSinkron> {
  final Value<int> nomorUrut;
  final Value<String> idOperasi;
  final Value<EntitasSinkron> entitas;
  final Value<OperasiSinkron> operasi;
  final Value<String> idLokal;
  final Value<String?> data;
  final Value<DateTime> waktuPerubahan;
  final Value<StatusSinkron> status;
  final Value<String?> kodePenolakan;
  final Value<String?> pesanPenolakan;
  const AntreanSinkronCompanion({
    this.nomorUrut = const Value.absent(),
    this.idOperasi = const Value.absent(),
    this.entitas = const Value.absent(),
    this.operasi = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.data = const Value.absent(),
    this.waktuPerubahan = const Value.absent(),
    this.status = const Value.absent(),
    this.kodePenolakan = const Value.absent(),
    this.pesanPenolakan = const Value.absent(),
  });
  AntreanSinkronCompanion.insert({
    this.nomorUrut = const Value.absent(),
    required String idOperasi,
    required EntitasSinkron entitas,
    required OperasiSinkron operasi,
    required String idLokal,
    this.data = const Value.absent(),
    required DateTime waktuPerubahan,
    this.status = const Value.absent(),
    this.kodePenolakan = const Value.absent(),
    this.pesanPenolakan = const Value.absent(),
  }) : idOperasi = Value(idOperasi),
       entitas = Value(entitas),
       operasi = Value(operasi),
       idLokal = Value(idLokal),
       waktuPerubahan = Value(waktuPerubahan);
  static Insertable<ItemAntreanSinkron> custom({
    Expression<int>? nomorUrut,
    Expression<String>? idOperasi,
    Expression<String>? entitas,
    Expression<String>? operasi,
    Expression<String>? idLokal,
    Expression<String>? data,
    Expression<String>? waktuPerubahan,
    Expression<String>? status,
    Expression<String>? kodePenolakan,
    Expression<String>? pesanPenolakan,
  }) {
    return RawValuesInsertable({
      if (nomorUrut != null) 'nomor_urut': nomorUrut,
      if (idOperasi != null) 'id_operasi': idOperasi,
      if (entitas != null) 'entitas': entitas,
      if (operasi != null) 'operasi': operasi,
      if (idLokal != null) 'id_lokal': idLokal,
      if (data != null) 'data': data,
      if (waktuPerubahan != null) 'waktu_perubahan': waktuPerubahan,
      if (status != null) 'status': status,
      if (kodePenolakan != null) 'kode_penolakan': kodePenolakan,
      if (pesanPenolakan != null) 'pesan_penolakan': pesanPenolakan,
    });
  }

  AntreanSinkronCompanion copyWith({
    Value<int>? nomorUrut,
    Value<String>? idOperasi,
    Value<EntitasSinkron>? entitas,
    Value<OperasiSinkron>? operasi,
    Value<String>? idLokal,
    Value<String?>? data,
    Value<DateTime>? waktuPerubahan,
    Value<StatusSinkron>? status,
    Value<String?>? kodePenolakan,
    Value<String?>? pesanPenolakan,
  }) {
    return AntreanSinkronCompanion(
      nomorUrut: nomorUrut ?? this.nomorUrut,
      idOperasi: idOperasi ?? this.idOperasi,
      entitas: entitas ?? this.entitas,
      operasi: operasi ?? this.operasi,
      idLokal: idLokal ?? this.idLokal,
      data: data ?? this.data,
      waktuPerubahan: waktuPerubahan ?? this.waktuPerubahan,
      status: status ?? this.status,
      kodePenolakan: kodePenolakan ?? this.kodePenolakan,
      pesanPenolakan: pesanPenolakan ?? this.pesanPenolakan,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nomorUrut.present) {
      map['nomor_urut'] = Variable<int>(nomorUrut.value);
    }
    if (idOperasi.present) {
      map['id_operasi'] = Variable<String>(idOperasi.value);
    }
    if (entitas.present) {
      map['entitas'] = Variable<String>(
        $AntreanSinkronTable.$converterentitas.toSql(entitas.value),
      );
    }
    if (operasi.present) {
      map['operasi'] = Variable<String>(
        $AntreanSinkronTable.$converteroperasi.toSql(operasi.value),
      );
    }
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (waktuPerubahan.present) {
      map['waktu_perubahan'] = Variable<String>(
        $AntreanSinkronTable.$converterwaktuPerubahan.toSql(
          waktuPerubahan.value,
        ),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $AntreanSinkronTable.$converterstatus.toSql(status.value),
      );
    }
    if (kodePenolakan.present) {
      map['kode_penolakan'] = Variable<String>(kodePenolakan.value);
    }
    if (pesanPenolakan.present) {
      map['pesan_penolakan'] = Variable<String>(pesanPenolakan.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AntreanSinkronCompanion(')
          ..write('nomorUrut: $nomorUrut, ')
          ..write('idOperasi: $idOperasi, ')
          ..write('entitas: $entitas, ')
          ..write('operasi: $operasi, ')
          ..write('idLokal: $idLokal, ')
          ..write('data: $data, ')
          ..write('waktuPerubahan: $waktuPerubahan, ')
          ..write('status: $status, ')
          ..write('kodePenolakan: $kodePenolakan, ')
          ..write('pesanPenolakan: $pesanPenolakan')
          ..write(')'))
        .toString();
  }
}

abstract class _$DatabaseLokal extends GeneratedDatabase {
  _$DatabaseLokal(QueryExecutor e) : super(e);
  $DatabaseLokalManager get managers => $DatabaseLokalManager(this);
  late final $AntreanSinkronTable antreanSinkron = $AntreanSinkronTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [antreanSinkron];
}

typedef $$AntreanSinkronTableCreateCompanionBuilder =
    AntreanSinkronCompanion Function({
      Value<int> nomorUrut,
      required String idOperasi,
      required EntitasSinkron entitas,
      required OperasiSinkron operasi,
      required String idLokal,
      Value<String?> data,
      required DateTime waktuPerubahan,
      Value<StatusSinkron> status,
      Value<String?> kodePenolakan,
      Value<String?> pesanPenolakan,
    });
typedef $$AntreanSinkronTableUpdateCompanionBuilder =
    AntreanSinkronCompanion Function({
      Value<int> nomorUrut,
      Value<String> idOperasi,
      Value<EntitasSinkron> entitas,
      Value<OperasiSinkron> operasi,
      Value<String> idLokal,
      Value<String?> data,
      Value<DateTime> waktuPerubahan,
      Value<StatusSinkron> status,
      Value<String?> kodePenolakan,
      Value<String?> pesanPenolakan,
    });

class $$AntreanSinkronTableFilterComposer
    extends Composer<_$DatabaseLokal, $AntreanSinkronTable> {
  $$AntreanSinkronTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get nomorUrut => $composableBuilder(
    column: $table.nomorUrut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idOperasi => $composableBuilder(
    column: $table.idOperasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntitasSinkron, EntitasSinkron, String>
  get entitas => $composableBuilder(
    column: $table.entitas,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<OperasiSinkron, OperasiSinkron, String>
  get operasi => $composableBuilder(
    column: $table.operasi,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String>
  get waktuPerubahan => $composableBuilder(
    column: $table.waktuPerubahan,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<StatusSinkron, StatusSinkron, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get kodePenolakan => $composableBuilder(
    column: $table.kodePenolakan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pesanPenolakan => $composableBuilder(
    column: $table.pesanPenolakan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AntreanSinkronTableOrderingComposer
    extends Composer<_$DatabaseLokal, $AntreanSinkronTable> {
  $$AntreanSinkronTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get nomorUrut => $composableBuilder(
    column: $table.nomorUrut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idOperasi => $composableBuilder(
    column: $table.idOperasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entitas => $composableBuilder(
    column: $table.entitas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operasi => $composableBuilder(
    column: $table.operasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waktuPerubahan => $composableBuilder(
    column: $table.waktuPerubahan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kodePenolakan => $composableBuilder(
    column: $table.kodePenolakan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pesanPenolakan => $composableBuilder(
    column: $table.pesanPenolakan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AntreanSinkronTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $AntreanSinkronTable> {
  $$AntreanSinkronTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get nomorUrut =>
      $composableBuilder(column: $table.nomorUrut, builder: (column) => column);

  GeneratedColumn<String> get idOperasi =>
      $composableBuilder(column: $table.idOperasi, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntitasSinkron, String> get entitas =>
      $composableBuilder(column: $table.entitas, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OperasiSinkron, String> get operasi =>
      $composableBuilder(column: $table.operasi, builder: (column) => column);

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get waktuPerubahan =>
      $composableBuilder(
        column: $table.waktuPerubahan,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<StatusSinkron, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get kodePenolakan => $composableBuilder(
    column: $table.kodePenolakan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pesanPenolakan => $composableBuilder(
    column: $table.pesanPenolakan,
    builder: (column) => column,
  );
}

class $$AntreanSinkronTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $AntreanSinkronTable,
          ItemAntreanSinkron,
          $$AntreanSinkronTableFilterComposer,
          $$AntreanSinkronTableOrderingComposer,
          $$AntreanSinkronTableAnnotationComposer,
          $$AntreanSinkronTableCreateCompanionBuilder,
          $$AntreanSinkronTableUpdateCompanionBuilder,
          (
            ItemAntreanSinkron,
            BaseReferences<
              _$DatabaseLokal,
              $AntreanSinkronTable,
              ItemAntreanSinkron
            >,
          ),
          ItemAntreanSinkron,
          PrefetchHooks Function()
        > {
  $$AntreanSinkronTableTableManager(
    _$DatabaseLokal db,
    $AntreanSinkronTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AntreanSinkronTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AntreanSinkronTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AntreanSinkronTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> nomorUrut = const Value.absent(),
                Value<String> idOperasi = const Value.absent(),
                Value<EntitasSinkron> entitas = const Value.absent(),
                Value<OperasiSinkron> operasi = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String?> data = const Value.absent(),
                Value<DateTime> waktuPerubahan = const Value.absent(),
                Value<StatusSinkron> status = const Value.absent(),
                Value<String?> kodePenolakan = const Value.absent(),
                Value<String?> pesanPenolakan = const Value.absent(),
              }) => AntreanSinkronCompanion(
                nomorUrut: nomorUrut,
                idOperasi: idOperasi,
                entitas: entitas,
                operasi: operasi,
                idLokal: idLokal,
                data: data,
                waktuPerubahan: waktuPerubahan,
                status: status,
                kodePenolakan: kodePenolakan,
                pesanPenolakan: pesanPenolakan,
              ),
          createCompanionCallback:
              ({
                Value<int> nomorUrut = const Value.absent(),
                required String idOperasi,
                required EntitasSinkron entitas,
                required OperasiSinkron operasi,
                required String idLokal,
                Value<String?> data = const Value.absent(),
                required DateTime waktuPerubahan,
                Value<StatusSinkron> status = const Value.absent(),
                Value<String?> kodePenolakan = const Value.absent(),
                Value<String?> pesanPenolakan = const Value.absent(),
              }) => AntreanSinkronCompanion.insert(
                nomorUrut: nomorUrut,
                idOperasi: idOperasi,
                entitas: entitas,
                operasi: operasi,
                idLokal: idLokal,
                data: data,
                waktuPerubahan: waktuPerubahan,
                status: status,
                kodePenolakan: kodePenolakan,
                pesanPenolakan: pesanPenolakan,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AntreanSinkronTable, ItemAntreanSinkron>(table),
                  BaseReferences<
                    _$DatabaseLokal,
                    $AntreanSinkronTable,
                    ItemAntreanSinkron
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AntreanSinkronTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $AntreanSinkronTable,
      ItemAntreanSinkron,
      $$AntreanSinkronTableFilterComposer,
      $$AntreanSinkronTableOrderingComposer,
      $$AntreanSinkronTableAnnotationComposer,
      $$AntreanSinkronTableCreateCompanionBuilder,
      $$AntreanSinkronTableUpdateCompanionBuilder,
      (
        ItemAntreanSinkron,
        BaseReferences<
          _$DatabaseLokal,
          $AntreanSinkronTable,
          ItemAntreanSinkron
        >,
      ),
      ItemAntreanSinkron,
      PrefetchHooks Function()
    >;

class $DatabaseLokalManager {
  final _$DatabaseLokal _db;
  $DatabaseLokalManager(this._db);
  $$AntreanSinkronTableTableManager get antreanSinkron =>
      $$AntreanSinkronTableTableManager(_db, _db.antreanSinkron);
}
