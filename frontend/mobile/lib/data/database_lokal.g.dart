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

class $KapalTable extends Kapal with TableInfo<$KapalTable, DataKapal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KapalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idKapalMeta = const VerificationMeta(
    'idKapal',
  );
  @override
  late final GeneratedColumn<String> idKapal = GeneratedColumn<String>(
    'id_kapal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaKapalMeta = const VerificationMeta(
    'namaKapal',
  );
  @override
  late final GeneratedColumn<String> namaKapal = GeneratedColumn<String>(
    'nama_kapal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomorRegistrasiMeta = const VerificationMeta(
    'nomorRegistrasi',
  );
  @override
  late final GeneratedColumn<String> nomorRegistrasi = GeneratedColumn<String>(
    'nomor_registrasi',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pangkalanMeta = const VerificationMeta(
    'pangkalan',
  );
  @override
  late final GeneratedColumn<String> pangkalan = GeneratedColumn<String>(
    'pangkalan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaPengelolaMeta = const VerificationMeta(
    'namaPengelola',
  );
  @override
  late final GeneratedColumn<String> namaPengelola = GeneratedColumn<String>(
    'nama_pengelola',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaNakhodaMeta = const VerificationMeta(
    'namaNakhoda',
  );
  @override
  late final GeneratedColumn<String> namaNakhoda = GeneratedColumn<String>(
    'nama_nakhoda',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusPelayaranMeta = const VerificationMeta(
    'statusPelayaran',
  );
  @override
  late final GeneratedColumn<String> statusPelayaran = GeneratedColumn<String>(
    'status_pelayaran',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _terlambatMeta = const VerificationMeta(
    'terlambat',
  );
  @override
  late final GeneratedColumn<bool> terlambat = GeneratedColumn<bool>(
    'terlambat',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("terlambat" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  sinkronTerakhir = GeneratedColumn<String>(
    'sinkron_terakhir',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($KapalTable.$convertersinkronTerakhirn);
  @override
  List<GeneratedColumn> get $columns => [
    idKapal,
    namaKapal,
    nomorRegistrasi,
    pangkalan,
    catatan,
    namaPengelola,
    namaNakhoda,
    statusPelayaran,
    terlambat,
    sinkronTerakhir,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kapal';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataKapal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_kapal')) {
      context.handle(
        _idKapalMeta,
        idKapal.isAcceptableOrUnknown(data['id_kapal']!, _idKapalMeta),
      );
    } else if (isInserting) {
      context.missing(_idKapalMeta);
    }
    if (data.containsKey('nama_kapal')) {
      context.handle(
        _namaKapalMeta,
        namaKapal.isAcceptableOrUnknown(data['nama_kapal']!, _namaKapalMeta),
      );
    } else if (isInserting) {
      context.missing(_namaKapalMeta);
    }
    if (data.containsKey('nomor_registrasi')) {
      context.handle(
        _nomorRegistrasiMeta,
        nomorRegistrasi.isAcceptableOrUnknown(
          data['nomor_registrasi']!,
          _nomorRegistrasiMeta,
        ),
      );
    }
    if (data.containsKey('pangkalan')) {
      context.handle(
        _pangkalanMeta,
        pangkalan.isAcceptableOrUnknown(data['pangkalan']!, _pangkalanMeta),
      );
    } else if (isInserting) {
      context.missing(_pangkalanMeta);
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('nama_pengelola')) {
      context.handle(
        _namaPengelolaMeta,
        namaPengelola.isAcceptableOrUnknown(
          data['nama_pengelola']!,
          _namaPengelolaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaPengelolaMeta);
    }
    if (data.containsKey('nama_nakhoda')) {
      context.handle(
        _namaNakhodaMeta,
        namaNakhoda.isAcceptableOrUnknown(
          data['nama_nakhoda']!,
          _namaNakhodaMeta,
        ),
      );
    }
    if (data.containsKey('status_pelayaran')) {
      context.handle(
        _statusPelayaranMeta,
        statusPelayaran.isAcceptableOrUnknown(
          data['status_pelayaran']!,
          _statusPelayaranMeta,
        ),
      );
    }
    if (data.containsKey('terlambat')) {
      context.handle(
        _terlambatMeta,
        terlambat.isAcceptableOrUnknown(data['terlambat']!, _terlambatMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idKapal};
  @override
  DataKapal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataKapal(
      idKapal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_kapal'],
      )!,
      namaKapal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_kapal'],
      )!,
      nomorRegistrasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nomor_registrasi'],
      ),
      pangkalan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pangkalan'],
      )!,
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      namaPengelola: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_pengelola'],
      )!,
      namaNakhoda: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_nakhoda'],
      ),
      statusPelayaran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_pelayaran'],
      ),
      terlambat: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}terlambat'],
      )!,
      sinkronTerakhir: $KapalTable.$convertersinkronTerakhirn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sinkron_terakhir'],
        ),
      ),
    );
  }

  @override
  $KapalTable createAlias(String alias) {
    return $KapalTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertersinkronTerakhir =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $convertersinkronTerakhirn =
      NullAwareTypeConverter.wrap($convertersinkronTerakhir);
}

class DataKapal extends DataClass implements Insertable<DataKapal> {
  final String idKapal;
  final String namaKapal;
  final String? nomorRegistrasi;
  final String pangkalan;
  final String? catatan;
  final String namaPengelola;
  final String? namaNakhoda;
  final String? statusPelayaran;
  final bool terlambat;
  final DateTime? sinkronTerakhir;
  const DataKapal({
    required this.idKapal,
    required this.namaKapal,
    this.nomorRegistrasi,
    required this.pangkalan,
    this.catatan,
    required this.namaPengelola,
    this.namaNakhoda,
    this.statusPelayaran,
    required this.terlambat,
    this.sinkronTerakhir,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id_kapal'] = Variable<String>(idKapal);
    map['nama_kapal'] = Variable<String>(namaKapal);
    if (!nullToAbsent || nomorRegistrasi != null) {
      map['nomor_registrasi'] = Variable<String>(nomorRegistrasi);
    }
    map['pangkalan'] = Variable<String>(pangkalan);
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    map['nama_pengelola'] = Variable<String>(namaPengelola);
    if (!nullToAbsent || namaNakhoda != null) {
      map['nama_nakhoda'] = Variable<String>(namaNakhoda);
    }
    if (!nullToAbsent || statusPelayaran != null) {
      map['status_pelayaran'] = Variable<String>(statusPelayaran);
    }
    map['terlambat'] = Variable<bool>(terlambat);
    if (!nullToAbsent || sinkronTerakhir != null) {
      map['sinkron_terakhir'] = Variable<String>(
        $KapalTable.$convertersinkronTerakhirn.toSql(sinkronTerakhir),
      );
    }
    return map;
  }

  KapalCompanion toCompanion(bool nullToAbsent) {
    return KapalCompanion(
      idKapal: Value(idKapal),
      namaKapal: Value(namaKapal),
      nomorRegistrasi: nomorRegistrasi == null && nullToAbsent
          ? const Value.absent()
          : Value(nomorRegistrasi),
      pangkalan: Value(pangkalan),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      namaPengelola: Value(namaPengelola),
      namaNakhoda: namaNakhoda == null && nullToAbsent
          ? const Value.absent()
          : Value(namaNakhoda),
      statusPelayaran: statusPelayaran == null && nullToAbsent
          ? const Value.absent()
          : Value(statusPelayaran),
      terlambat: Value(terlambat),
      sinkronTerakhir: sinkronTerakhir == null && nullToAbsent
          ? const Value.absent()
          : Value(sinkronTerakhir),
    );
  }

  factory DataKapal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataKapal(
      idKapal: serializer.fromJson<String>(json['idKapal']),
      namaKapal: serializer.fromJson<String>(json['namaKapal']),
      nomorRegistrasi: serializer.fromJson<String?>(json['nomorRegistrasi']),
      pangkalan: serializer.fromJson<String>(json['pangkalan']),
      catatan: serializer.fromJson<String?>(json['catatan']),
      namaPengelola: serializer.fromJson<String>(json['namaPengelola']),
      namaNakhoda: serializer.fromJson<String?>(json['namaNakhoda']),
      statusPelayaran: serializer.fromJson<String?>(json['statusPelayaran']),
      terlambat: serializer.fromJson<bool>(json['terlambat']),
      sinkronTerakhir: serializer.fromJson<DateTime?>(json['sinkronTerakhir']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idKapal': serializer.toJson<String>(idKapal),
      'namaKapal': serializer.toJson<String>(namaKapal),
      'nomorRegistrasi': serializer.toJson<String?>(nomorRegistrasi),
      'pangkalan': serializer.toJson<String>(pangkalan),
      'catatan': serializer.toJson<String?>(catatan),
      'namaPengelola': serializer.toJson<String>(namaPengelola),
      'namaNakhoda': serializer.toJson<String?>(namaNakhoda),
      'statusPelayaran': serializer.toJson<String?>(statusPelayaran),
      'terlambat': serializer.toJson<bool>(terlambat),
      'sinkronTerakhir': serializer.toJson<DateTime?>(sinkronTerakhir),
    };
  }

  DataKapal copyWith({
    String? idKapal,
    String? namaKapal,
    Value<String?> nomorRegistrasi = const Value.absent(),
    String? pangkalan,
    Value<String?> catatan = const Value.absent(),
    String? namaPengelola,
    Value<String?> namaNakhoda = const Value.absent(),
    Value<String?> statusPelayaran = const Value.absent(),
    bool? terlambat,
    Value<DateTime?> sinkronTerakhir = const Value.absent(),
  }) => DataKapal(
    idKapal: idKapal ?? this.idKapal,
    namaKapal: namaKapal ?? this.namaKapal,
    nomorRegistrasi: nomorRegistrasi.present
        ? nomorRegistrasi.value
        : this.nomorRegistrasi,
    pangkalan: pangkalan ?? this.pangkalan,
    catatan: catatan.present ? catatan.value : this.catatan,
    namaPengelola: namaPengelola ?? this.namaPengelola,
    namaNakhoda: namaNakhoda.present ? namaNakhoda.value : this.namaNakhoda,
    statusPelayaran: statusPelayaran.present
        ? statusPelayaran.value
        : this.statusPelayaran,
    terlambat: terlambat ?? this.terlambat,
    sinkronTerakhir: sinkronTerakhir.present
        ? sinkronTerakhir.value
        : this.sinkronTerakhir,
  );
  DataKapal copyWithCompanion(KapalCompanion data) {
    return DataKapal(
      idKapal: data.idKapal.present ? data.idKapal.value : this.idKapal,
      namaKapal: data.namaKapal.present ? data.namaKapal.value : this.namaKapal,
      nomorRegistrasi: data.nomorRegistrasi.present
          ? data.nomorRegistrasi.value
          : this.nomorRegistrasi,
      pangkalan: data.pangkalan.present ? data.pangkalan.value : this.pangkalan,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      namaPengelola: data.namaPengelola.present
          ? data.namaPengelola.value
          : this.namaPengelola,
      namaNakhoda: data.namaNakhoda.present
          ? data.namaNakhoda.value
          : this.namaNakhoda,
      statusPelayaran: data.statusPelayaran.present
          ? data.statusPelayaran.value
          : this.statusPelayaran,
      terlambat: data.terlambat.present ? data.terlambat.value : this.terlambat,
      sinkronTerakhir: data.sinkronTerakhir.present
          ? data.sinkronTerakhir.value
          : this.sinkronTerakhir,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataKapal(')
          ..write('idKapal: $idKapal, ')
          ..write('namaKapal: $namaKapal, ')
          ..write('nomorRegistrasi: $nomorRegistrasi, ')
          ..write('pangkalan: $pangkalan, ')
          ..write('catatan: $catatan, ')
          ..write('namaPengelola: $namaPengelola, ')
          ..write('namaNakhoda: $namaNakhoda, ')
          ..write('statusPelayaran: $statusPelayaran, ')
          ..write('terlambat: $terlambat, ')
          ..write('sinkronTerakhir: $sinkronTerakhir')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idKapal,
    namaKapal,
    nomorRegistrasi,
    pangkalan,
    catatan,
    namaPengelola,
    namaNakhoda,
    statusPelayaran,
    terlambat,
    sinkronTerakhir,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataKapal &&
          other.idKapal == this.idKapal &&
          other.namaKapal == this.namaKapal &&
          other.nomorRegistrasi == this.nomorRegistrasi &&
          other.pangkalan == this.pangkalan &&
          other.catatan == this.catatan &&
          other.namaPengelola == this.namaPengelola &&
          other.namaNakhoda == this.namaNakhoda &&
          other.statusPelayaran == this.statusPelayaran &&
          other.terlambat == this.terlambat &&
          other.sinkronTerakhir == this.sinkronTerakhir);
}

class KapalCompanion extends UpdateCompanion<DataKapal> {
  final Value<String> idKapal;
  final Value<String> namaKapal;
  final Value<String?> nomorRegistrasi;
  final Value<String> pangkalan;
  final Value<String?> catatan;
  final Value<String> namaPengelola;
  final Value<String?> namaNakhoda;
  final Value<String?> statusPelayaran;
  final Value<bool> terlambat;
  final Value<DateTime?> sinkronTerakhir;
  final Value<int> rowid;
  const KapalCompanion({
    this.idKapal = const Value.absent(),
    this.namaKapal = const Value.absent(),
    this.nomorRegistrasi = const Value.absent(),
    this.pangkalan = const Value.absent(),
    this.catatan = const Value.absent(),
    this.namaPengelola = const Value.absent(),
    this.namaNakhoda = const Value.absent(),
    this.statusPelayaran = const Value.absent(),
    this.terlambat = const Value.absent(),
    this.sinkronTerakhir = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KapalCompanion.insert({
    required String idKapal,
    required String namaKapal,
    this.nomorRegistrasi = const Value.absent(),
    required String pangkalan,
    this.catatan = const Value.absent(),
    required String namaPengelola,
    this.namaNakhoda = const Value.absent(),
    this.statusPelayaran = const Value.absent(),
    this.terlambat = const Value.absent(),
    this.sinkronTerakhir = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idKapal = Value(idKapal),
       namaKapal = Value(namaKapal),
       pangkalan = Value(pangkalan),
       namaPengelola = Value(namaPengelola);
  static Insertable<DataKapal> custom({
    Expression<String>? idKapal,
    Expression<String>? namaKapal,
    Expression<String>? nomorRegistrasi,
    Expression<String>? pangkalan,
    Expression<String>? catatan,
    Expression<String>? namaPengelola,
    Expression<String>? namaNakhoda,
    Expression<String>? statusPelayaran,
    Expression<bool>? terlambat,
    Expression<String>? sinkronTerakhir,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idKapal != null) 'id_kapal': idKapal,
      if (namaKapal != null) 'nama_kapal': namaKapal,
      if (nomorRegistrasi != null) 'nomor_registrasi': nomorRegistrasi,
      if (pangkalan != null) 'pangkalan': pangkalan,
      if (catatan != null) 'catatan': catatan,
      if (namaPengelola != null) 'nama_pengelola': namaPengelola,
      if (namaNakhoda != null) 'nama_nakhoda': namaNakhoda,
      if (statusPelayaran != null) 'status_pelayaran': statusPelayaran,
      if (terlambat != null) 'terlambat': terlambat,
      if (sinkronTerakhir != null) 'sinkron_terakhir': sinkronTerakhir,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KapalCompanion copyWith({
    Value<String>? idKapal,
    Value<String>? namaKapal,
    Value<String?>? nomorRegistrasi,
    Value<String>? pangkalan,
    Value<String?>? catatan,
    Value<String>? namaPengelola,
    Value<String?>? namaNakhoda,
    Value<String?>? statusPelayaran,
    Value<bool>? terlambat,
    Value<DateTime?>? sinkronTerakhir,
    Value<int>? rowid,
  }) {
    return KapalCompanion(
      idKapal: idKapal ?? this.idKapal,
      namaKapal: namaKapal ?? this.namaKapal,
      nomorRegistrasi: nomorRegistrasi ?? this.nomorRegistrasi,
      pangkalan: pangkalan ?? this.pangkalan,
      catatan: catatan ?? this.catatan,
      namaPengelola: namaPengelola ?? this.namaPengelola,
      namaNakhoda: namaNakhoda ?? this.namaNakhoda,
      statusPelayaran: statusPelayaran ?? this.statusPelayaran,
      terlambat: terlambat ?? this.terlambat,
      sinkronTerakhir: sinkronTerakhir ?? this.sinkronTerakhir,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idKapal.present) {
      map['id_kapal'] = Variable<String>(idKapal.value);
    }
    if (namaKapal.present) {
      map['nama_kapal'] = Variable<String>(namaKapal.value);
    }
    if (nomorRegistrasi.present) {
      map['nomor_registrasi'] = Variable<String>(nomorRegistrasi.value);
    }
    if (pangkalan.present) {
      map['pangkalan'] = Variable<String>(pangkalan.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (namaPengelola.present) {
      map['nama_pengelola'] = Variable<String>(namaPengelola.value);
    }
    if (namaNakhoda.present) {
      map['nama_nakhoda'] = Variable<String>(namaNakhoda.value);
    }
    if (statusPelayaran.present) {
      map['status_pelayaran'] = Variable<String>(statusPelayaran.value);
    }
    if (terlambat.present) {
      map['terlambat'] = Variable<bool>(terlambat.value);
    }
    if (sinkronTerakhir.present) {
      map['sinkron_terakhir'] = Variable<String>(
        $KapalTable.$convertersinkronTerakhirn.toSql(sinkronTerakhir.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KapalCompanion(')
          ..write('idKapal: $idKapal, ')
          ..write('namaKapal: $namaKapal, ')
          ..write('nomorRegistrasi: $nomorRegistrasi, ')
          ..write('pangkalan: $pangkalan, ')
          ..write('catatan: $catatan, ')
          ..write('namaPengelola: $namaPengelola, ')
          ..write('namaNakhoda: $namaNakhoda, ')
          ..write('statusPelayaran: $statusPelayaran, ')
          ..write('terlambat: $terlambat, ')
          ..write('sinkronTerakhir: $sinkronTerakhir, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PelayaranTable extends Pelayaran
    with TableInfo<$PelayaranTable, DataPelayaran> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PelayaranTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idPelayaranMeta = const VerificationMeta(
    'idPelayaran',
  );
  @override
  late final GeneratedColumn<String> idPelayaran = GeneratedColumn<String>(
    'id_pelayaran',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _idKapalMeta = const VerificationMeta(
    'idKapal',
  );
  @override
  late final GeneratedColumn<String> idKapal = GeneratedColumn<String>(
    'id_kapal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<String> kode = GeneratedColumn<String>(
    'kode',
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
  static const VerificationMeta _denganPengecualianMeta =
      const VerificationMeta('denganPengecualian');
  @override
  late final GeneratedColumn<bool> denganPengecualian = GeneratedColumn<bool>(
    'dengan_pengecualian',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dengan_pengecualian" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tglRencanaBerangkatMeta =
      const VerificationMeta('tglRencanaBerangkat');
  @override
  late final GeneratedColumn<String> tglRencanaBerangkat =
      GeneratedColumn<String>(
        'tgl_rencana_berangkat',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  waktuBerangkat = GeneratedColumn<String>(
    'waktu_berangkat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($PelayaranTable.$converterwaktuBerangkatn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> estimasiPulang =
      GeneratedColumn<String>(
        'estimasi_pulang',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PelayaranTable.$converterestimasiPulang);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  waktuPulangAktual = GeneratedColumn<String>(
    'waktu_pulang_aktual',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($PelayaranTable.$converterwaktuPulangAktualn);
  static const VerificationMeta _alasanBatalMeta = const VerificationMeta(
    'alasanBatal',
  );
  @override
  late final GeneratedColumn<String> alasanBatal = GeneratedColumn<String>(
    'alasan_batal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _terlambatMeta = const VerificationMeta(
    'terlambat',
  );
  @override
  late final GeneratedColumn<bool> terlambat = GeneratedColumn<bool>(
    'terlambat',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("terlambat" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _versiMeta = const VerificationMeta('versi');
  @override
  late final GeneratedColumn<int> versi = GeneratedColumn<int>(
    'versi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idPelayaran,
    idLokal,
    idKapal,
    kode,
    status,
    denganPengecualian,
    tglRencanaBerangkat,
    waktuBerangkat,
    estimasiPulang,
    waktuPulangAktual,
    alasanBatal,
    catatan,
    terlambat,
    versi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pelayaran';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataPelayaran> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_pelayaran')) {
      context.handle(
        _idPelayaranMeta,
        idPelayaran.isAcceptableOrUnknown(
          data['id_pelayaran']!,
          _idPelayaranMeta,
        ),
      );
    }
    if (data.containsKey('id_lokal')) {
      context.handle(
        _idLokalMeta,
        idLokal.isAcceptableOrUnknown(data['id_lokal']!, _idLokalMeta),
      );
    } else if (isInserting) {
      context.missing(_idLokalMeta);
    }
    if (data.containsKey('id_kapal')) {
      context.handle(
        _idKapalMeta,
        idKapal.isAcceptableOrUnknown(data['id_kapal']!, _idKapalMeta),
      );
    } else if (isInserting) {
      context.missing(_idKapalMeta);
    }
    if (data.containsKey('kode')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['kode']!, _kodeMeta),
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
    if (data.containsKey('dengan_pengecualian')) {
      context.handle(
        _denganPengecualianMeta,
        denganPengecualian.isAcceptableOrUnknown(
          data['dengan_pengecualian']!,
          _denganPengecualianMeta,
        ),
      );
    }
    if (data.containsKey('tgl_rencana_berangkat')) {
      context.handle(
        _tglRencanaBerangkatMeta,
        tglRencanaBerangkat.isAcceptableOrUnknown(
          data['tgl_rencana_berangkat']!,
          _tglRencanaBerangkatMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tglRencanaBerangkatMeta);
    }
    if (data.containsKey('alasan_batal')) {
      context.handle(
        _alasanBatalMeta,
        alasanBatal.isAcceptableOrUnknown(
          data['alasan_batal']!,
          _alasanBatalMeta,
        ),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('terlambat')) {
      context.handle(
        _terlambatMeta,
        terlambat.isAcceptableOrUnknown(data['terlambat']!, _terlambatMeta),
      );
    }
    if (data.containsKey('versi')) {
      context.handle(
        _versiMeta,
        versi.isAcceptableOrUnknown(data['versi']!, _versiMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataPelayaran map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataPelayaran(
      idPelayaran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_pelayaran'],
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      idKapal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_kapal'],
      )!,
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      denganPengecualian: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dengan_pengecualian'],
      )!,
      tglRencanaBerangkat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tgl_rencana_berangkat'],
      )!,
      waktuBerangkat: $PelayaranTable.$converterwaktuBerangkatn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}waktu_berangkat'],
        ),
      ),
      estimasiPulang: $PelayaranTable.$converterestimasiPulang.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}estimasi_pulang'],
        )!,
      ),
      waktuPulangAktual: $PelayaranTable.$converterwaktuPulangAktualn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}waktu_pulang_aktual'],
        ),
      ),
      alasanBatal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alasan_batal'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      terlambat: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}terlambat'],
      )!,
      versi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}versi'],
      ),
    );
  }

  @override
  $PelayaranTable createAlias(String alias) {
    return $PelayaranTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterwaktuBerangkat =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterwaktuBerangkatn =
      NullAwareTypeConverter.wrap($converterwaktuBerangkat);
  static TypeConverter<DateTime, String> $converterestimasiPulang =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime, String> $converterwaktuPulangAktual =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterwaktuPulangAktualn =
      NullAwareTypeConverter.wrap($converterwaktuPulangAktual);
}

class DataPelayaran extends DataClass implements Insertable<DataPelayaran> {
  final String? idPelayaran;
  final String idLokal;
  final String idKapal;
  final String? kode;
  final String status;
  final bool denganPengecualian;
  final String tglRencanaBerangkat;
  final DateTime? waktuBerangkat;
  final DateTime estimasiPulang;
  final DateTime? waktuPulangAktual;
  final String? alasanBatal;
  final String? catatan;
  final bool terlambat;
  final int? versi;
  const DataPelayaran({
    this.idPelayaran,
    required this.idLokal,
    required this.idKapal,
    this.kode,
    required this.status,
    required this.denganPengecualian,
    required this.tglRencanaBerangkat,
    this.waktuBerangkat,
    required this.estimasiPulang,
    this.waktuPulangAktual,
    this.alasanBatal,
    this.catatan,
    required this.terlambat,
    this.versi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || idPelayaran != null) {
      map['id_pelayaran'] = Variable<String>(idPelayaran);
    }
    map['id_lokal'] = Variable<String>(idLokal);
    map['id_kapal'] = Variable<String>(idKapal);
    if (!nullToAbsent || kode != null) {
      map['kode'] = Variable<String>(kode);
    }
    map['status'] = Variable<String>(status);
    map['dengan_pengecualian'] = Variable<bool>(denganPengecualian);
    map['tgl_rencana_berangkat'] = Variable<String>(tglRencanaBerangkat);
    if (!nullToAbsent || waktuBerangkat != null) {
      map['waktu_berangkat'] = Variable<String>(
        $PelayaranTable.$converterwaktuBerangkatn.toSql(waktuBerangkat),
      );
    }
    {
      map['estimasi_pulang'] = Variable<String>(
        $PelayaranTable.$converterestimasiPulang.toSql(estimasiPulang),
      );
    }
    if (!nullToAbsent || waktuPulangAktual != null) {
      map['waktu_pulang_aktual'] = Variable<String>(
        $PelayaranTable.$converterwaktuPulangAktualn.toSql(waktuPulangAktual),
      );
    }
    if (!nullToAbsent || alasanBatal != null) {
      map['alasan_batal'] = Variable<String>(alasanBatal);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    map['terlambat'] = Variable<bool>(terlambat);
    if (!nullToAbsent || versi != null) {
      map['versi'] = Variable<int>(versi);
    }
    return map;
  }

  PelayaranCompanion toCompanion(bool nullToAbsent) {
    return PelayaranCompanion(
      idPelayaran: idPelayaran == null && nullToAbsent
          ? const Value.absent()
          : Value(idPelayaran),
      idLokal: Value(idLokal),
      idKapal: Value(idKapal),
      kode: kode == null && nullToAbsent ? const Value.absent() : Value(kode),
      status: Value(status),
      denganPengecualian: Value(denganPengecualian),
      tglRencanaBerangkat: Value(tglRencanaBerangkat),
      waktuBerangkat: waktuBerangkat == null && nullToAbsent
          ? const Value.absent()
          : Value(waktuBerangkat),
      estimasiPulang: Value(estimasiPulang),
      waktuPulangAktual: waktuPulangAktual == null && nullToAbsent
          ? const Value.absent()
          : Value(waktuPulangAktual),
      alasanBatal: alasanBatal == null && nullToAbsent
          ? const Value.absent()
          : Value(alasanBatal),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      terlambat: Value(terlambat),
      versi: versi == null && nullToAbsent
          ? const Value.absent()
          : Value(versi),
    );
  }

  factory DataPelayaran.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataPelayaran(
      idPelayaran: serializer.fromJson<String?>(json['idPelayaran']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      idKapal: serializer.fromJson<String>(json['idKapal']),
      kode: serializer.fromJson<String?>(json['kode']),
      status: serializer.fromJson<String>(json['status']),
      denganPengecualian: serializer.fromJson<bool>(json['denganPengecualian']),
      tglRencanaBerangkat: serializer.fromJson<String>(
        json['tglRencanaBerangkat'],
      ),
      waktuBerangkat: serializer.fromJson<DateTime?>(json['waktuBerangkat']),
      estimasiPulang: serializer.fromJson<DateTime>(json['estimasiPulang']),
      waktuPulangAktual: serializer.fromJson<DateTime?>(
        json['waktuPulangAktual'],
      ),
      alasanBatal: serializer.fromJson<String?>(json['alasanBatal']),
      catatan: serializer.fromJson<String?>(json['catatan']),
      terlambat: serializer.fromJson<bool>(json['terlambat']),
      versi: serializer.fromJson<int?>(json['versi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idPelayaran': serializer.toJson<String?>(idPelayaran),
      'idLokal': serializer.toJson<String>(idLokal),
      'idKapal': serializer.toJson<String>(idKapal),
      'kode': serializer.toJson<String?>(kode),
      'status': serializer.toJson<String>(status),
      'denganPengecualian': serializer.toJson<bool>(denganPengecualian),
      'tglRencanaBerangkat': serializer.toJson<String>(tglRencanaBerangkat),
      'waktuBerangkat': serializer.toJson<DateTime?>(waktuBerangkat),
      'estimasiPulang': serializer.toJson<DateTime>(estimasiPulang),
      'waktuPulangAktual': serializer.toJson<DateTime?>(waktuPulangAktual),
      'alasanBatal': serializer.toJson<String?>(alasanBatal),
      'catatan': serializer.toJson<String?>(catatan),
      'terlambat': serializer.toJson<bool>(terlambat),
      'versi': serializer.toJson<int?>(versi),
    };
  }

  DataPelayaran copyWith({
    Value<String?> idPelayaran = const Value.absent(),
    String? idLokal,
    String? idKapal,
    Value<String?> kode = const Value.absent(),
    String? status,
    bool? denganPengecualian,
    String? tglRencanaBerangkat,
    Value<DateTime?> waktuBerangkat = const Value.absent(),
    DateTime? estimasiPulang,
    Value<DateTime?> waktuPulangAktual = const Value.absent(),
    Value<String?> alasanBatal = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
    bool? terlambat,
    Value<int?> versi = const Value.absent(),
  }) => DataPelayaran(
    idPelayaran: idPelayaran.present ? idPelayaran.value : this.idPelayaran,
    idLokal: idLokal ?? this.idLokal,
    idKapal: idKapal ?? this.idKapal,
    kode: kode.present ? kode.value : this.kode,
    status: status ?? this.status,
    denganPengecualian: denganPengecualian ?? this.denganPengecualian,
    tglRencanaBerangkat: tglRencanaBerangkat ?? this.tglRencanaBerangkat,
    waktuBerangkat: waktuBerangkat.present
        ? waktuBerangkat.value
        : this.waktuBerangkat,
    estimasiPulang: estimasiPulang ?? this.estimasiPulang,
    waktuPulangAktual: waktuPulangAktual.present
        ? waktuPulangAktual.value
        : this.waktuPulangAktual,
    alasanBatal: alasanBatal.present ? alasanBatal.value : this.alasanBatal,
    catatan: catatan.present ? catatan.value : this.catatan,
    terlambat: terlambat ?? this.terlambat,
    versi: versi.present ? versi.value : this.versi,
  );
  DataPelayaran copyWithCompanion(PelayaranCompanion data) {
    return DataPelayaran(
      idPelayaran: data.idPelayaran.present
          ? data.idPelayaran.value
          : this.idPelayaran,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      idKapal: data.idKapal.present ? data.idKapal.value : this.idKapal,
      kode: data.kode.present ? data.kode.value : this.kode,
      status: data.status.present ? data.status.value : this.status,
      denganPengecualian: data.denganPengecualian.present
          ? data.denganPengecualian.value
          : this.denganPengecualian,
      tglRencanaBerangkat: data.tglRencanaBerangkat.present
          ? data.tglRencanaBerangkat.value
          : this.tglRencanaBerangkat,
      waktuBerangkat: data.waktuBerangkat.present
          ? data.waktuBerangkat.value
          : this.waktuBerangkat,
      estimasiPulang: data.estimasiPulang.present
          ? data.estimasiPulang.value
          : this.estimasiPulang,
      waktuPulangAktual: data.waktuPulangAktual.present
          ? data.waktuPulangAktual.value
          : this.waktuPulangAktual,
      alasanBatal: data.alasanBatal.present
          ? data.alasanBatal.value
          : this.alasanBatal,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      terlambat: data.terlambat.present ? data.terlambat.value : this.terlambat,
      versi: data.versi.present ? data.versi.value : this.versi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataPelayaran(')
          ..write('idPelayaran: $idPelayaran, ')
          ..write('idLokal: $idLokal, ')
          ..write('idKapal: $idKapal, ')
          ..write('kode: $kode, ')
          ..write('status: $status, ')
          ..write('denganPengecualian: $denganPengecualian, ')
          ..write('tglRencanaBerangkat: $tglRencanaBerangkat, ')
          ..write('waktuBerangkat: $waktuBerangkat, ')
          ..write('estimasiPulang: $estimasiPulang, ')
          ..write('waktuPulangAktual: $waktuPulangAktual, ')
          ..write('alasanBatal: $alasanBatal, ')
          ..write('catatan: $catatan, ')
          ..write('terlambat: $terlambat, ')
          ..write('versi: $versi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idPelayaran,
    idLokal,
    idKapal,
    kode,
    status,
    denganPengecualian,
    tglRencanaBerangkat,
    waktuBerangkat,
    estimasiPulang,
    waktuPulangAktual,
    alasanBatal,
    catatan,
    terlambat,
    versi,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataPelayaran &&
          other.idPelayaran == this.idPelayaran &&
          other.idLokal == this.idLokal &&
          other.idKapal == this.idKapal &&
          other.kode == this.kode &&
          other.status == this.status &&
          other.denganPengecualian == this.denganPengecualian &&
          other.tglRencanaBerangkat == this.tglRencanaBerangkat &&
          other.waktuBerangkat == this.waktuBerangkat &&
          other.estimasiPulang == this.estimasiPulang &&
          other.waktuPulangAktual == this.waktuPulangAktual &&
          other.alasanBatal == this.alasanBatal &&
          other.catatan == this.catatan &&
          other.terlambat == this.terlambat &&
          other.versi == this.versi);
}

class PelayaranCompanion extends UpdateCompanion<DataPelayaran> {
  final Value<String?> idPelayaran;
  final Value<String> idLokal;
  final Value<String> idKapal;
  final Value<String?> kode;
  final Value<String> status;
  final Value<bool> denganPengecualian;
  final Value<String> tglRencanaBerangkat;
  final Value<DateTime?> waktuBerangkat;
  final Value<DateTime> estimasiPulang;
  final Value<DateTime?> waktuPulangAktual;
  final Value<String?> alasanBatal;
  final Value<String?> catatan;
  final Value<bool> terlambat;
  final Value<int?> versi;
  final Value<int> rowid;
  const PelayaranCompanion({
    this.idPelayaran = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.idKapal = const Value.absent(),
    this.kode = const Value.absent(),
    this.status = const Value.absent(),
    this.denganPengecualian = const Value.absent(),
    this.tglRencanaBerangkat = const Value.absent(),
    this.waktuBerangkat = const Value.absent(),
    this.estimasiPulang = const Value.absent(),
    this.waktuPulangAktual = const Value.absent(),
    this.alasanBatal = const Value.absent(),
    this.catatan = const Value.absent(),
    this.terlambat = const Value.absent(),
    this.versi = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PelayaranCompanion.insert({
    this.idPelayaran = const Value.absent(),
    required String idLokal,
    required String idKapal,
    this.kode = const Value.absent(),
    required String status,
    this.denganPengecualian = const Value.absent(),
    required String tglRencanaBerangkat,
    this.waktuBerangkat = const Value.absent(),
    required DateTime estimasiPulang,
    this.waktuPulangAktual = const Value.absent(),
    this.alasanBatal = const Value.absent(),
    this.catatan = const Value.absent(),
    this.terlambat = const Value.absent(),
    this.versi = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       idKapal = Value(idKapal),
       status = Value(status),
       tglRencanaBerangkat = Value(tglRencanaBerangkat),
       estimasiPulang = Value(estimasiPulang);
  static Insertable<DataPelayaran> custom({
    Expression<String>? idPelayaran,
    Expression<String>? idLokal,
    Expression<String>? idKapal,
    Expression<String>? kode,
    Expression<String>? status,
    Expression<bool>? denganPengecualian,
    Expression<String>? tglRencanaBerangkat,
    Expression<String>? waktuBerangkat,
    Expression<String>? estimasiPulang,
    Expression<String>? waktuPulangAktual,
    Expression<String>? alasanBatal,
    Expression<String>? catatan,
    Expression<bool>? terlambat,
    Expression<int>? versi,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idPelayaran != null) 'id_pelayaran': idPelayaran,
      if (idLokal != null) 'id_lokal': idLokal,
      if (idKapal != null) 'id_kapal': idKapal,
      if (kode != null) 'kode': kode,
      if (status != null) 'status': status,
      if (denganPengecualian != null) 'dengan_pengecualian': denganPengecualian,
      if (tglRencanaBerangkat != null)
        'tgl_rencana_berangkat': tglRencanaBerangkat,
      if (waktuBerangkat != null) 'waktu_berangkat': waktuBerangkat,
      if (estimasiPulang != null) 'estimasi_pulang': estimasiPulang,
      if (waktuPulangAktual != null) 'waktu_pulang_aktual': waktuPulangAktual,
      if (alasanBatal != null) 'alasan_batal': alasanBatal,
      if (catatan != null) 'catatan': catatan,
      if (terlambat != null) 'terlambat': terlambat,
      if (versi != null) 'versi': versi,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PelayaranCompanion copyWith({
    Value<String?>? idPelayaran,
    Value<String>? idLokal,
    Value<String>? idKapal,
    Value<String?>? kode,
    Value<String>? status,
    Value<bool>? denganPengecualian,
    Value<String>? tglRencanaBerangkat,
    Value<DateTime?>? waktuBerangkat,
    Value<DateTime>? estimasiPulang,
    Value<DateTime?>? waktuPulangAktual,
    Value<String?>? alasanBatal,
    Value<String?>? catatan,
    Value<bool>? terlambat,
    Value<int?>? versi,
    Value<int>? rowid,
  }) {
    return PelayaranCompanion(
      idPelayaran: idPelayaran ?? this.idPelayaran,
      idLokal: idLokal ?? this.idLokal,
      idKapal: idKapal ?? this.idKapal,
      kode: kode ?? this.kode,
      status: status ?? this.status,
      denganPengecualian: denganPengecualian ?? this.denganPengecualian,
      tglRencanaBerangkat: tglRencanaBerangkat ?? this.tglRencanaBerangkat,
      waktuBerangkat: waktuBerangkat ?? this.waktuBerangkat,
      estimasiPulang: estimasiPulang ?? this.estimasiPulang,
      waktuPulangAktual: waktuPulangAktual ?? this.waktuPulangAktual,
      alasanBatal: alasanBatal ?? this.alasanBatal,
      catatan: catatan ?? this.catatan,
      terlambat: terlambat ?? this.terlambat,
      versi: versi ?? this.versi,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idPelayaran.present) {
      map['id_pelayaran'] = Variable<String>(idPelayaran.value);
    }
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (idKapal.present) {
      map['id_kapal'] = Variable<String>(idKapal.value);
    }
    if (kode.present) {
      map['kode'] = Variable<String>(kode.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (denganPengecualian.present) {
      map['dengan_pengecualian'] = Variable<bool>(denganPengecualian.value);
    }
    if (tglRencanaBerangkat.present) {
      map['tgl_rencana_berangkat'] = Variable<String>(
        tglRencanaBerangkat.value,
      );
    }
    if (waktuBerangkat.present) {
      map['waktu_berangkat'] = Variable<String>(
        $PelayaranTable.$converterwaktuBerangkatn.toSql(waktuBerangkat.value),
      );
    }
    if (estimasiPulang.present) {
      map['estimasi_pulang'] = Variable<String>(
        $PelayaranTable.$converterestimasiPulang.toSql(estimasiPulang.value),
      );
    }
    if (waktuPulangAktual.present) {
      map['waktu_pulang_aktual'] = Variable<String>(
        $PelayaranTable.$converterwaktuPulangAktualn.toSql(
          waktuPulangAktual.value,
        ),
      );
    }
    if (alasanBatal.present) {
      map['alasan_batal'] = Variable<String>(alasanBatal.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (terlambat.present) {
      map['terlambat'] = Variable<bool>(terlambat.value);
    }
    if (versi.present) {
      map['versi'] = Variable<int>(versi.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PelayaranCompanion(')
          ..write('idPelayaran: $idPelayaran, ')
          ..write('idLokal: $idLokal, ')
          ..write('idKapal: $idKapal, ')
          ..write('kode: $kode, ')
          ..write('status: $status, ')
          ..write('denganPengecualian: $denganPengecualian, ')
          ..write('tglRencanaBerangkat: $tglRencanaBerangkat, ')
          ..write('waktuBerangkat: $waktuBerangkat, ')
          ..write('estimasiPulang: $estimasiPulang, ')
          ..write('waktuPulangAktual: $waktuPulangAktual, ')
          ..write('alasanBatal: $alasanBatal, ')
          ..write('catatan: $catatan, ')
          ..write('terlambat: $terlambat, ')
          ..write('versi: $versi, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RiwayatTable extends Riwayat with TableInfo<$RiwayatTable, DataRiwayat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RiwayatTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idRiwayatMeta = const VerificationMeta(
    'idRiwayat',
  );
  @override
  late final GeneratedColumn<String> idRiwayat = GeneratedColumn<String>(
    'id_riwayat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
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
  static const VerificationMeta _idLokalPelayaranMeta = const VerificationMeta(
    'idLokalPelayaran',
  );
  @override
  late final GeneratedColumn<String> idLokalPelayaran = GeneratedColumn<String>(
    'id_lokal_pelayaran',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jenisMeta = const VerificationMeta('jenis');
  @override
  late final GeneratedColumn<String> jenis = GeneratedColumn<String>(
    'jenis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nilaiLamaMeta = const VerificationMeta(
    'nilaiLama',
  );
  @override
  late final GeneratedColumn<String> nilaiLama = GeneratedColumn<String>(
    'nilai_lama',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nilaiBaruMeta = const VerificationMeta(
    'nilaiBaru',
  );
  @override
  late final GeneratedColumn<String> nilaiBaru = GeneratedColumn<String>(
    'nilai_baru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alasanMeta = const VerificationMeta('alasan');
  @override
  late final GeneratedColumn<String> alasan = GeneratedColumn<String>(
    'alasan',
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
      ).withConverter<DateTime>($RiwayatTable.$converterwaktuPerubahan);
  static const VerificationMeta _namaPelakuMeta = const VerificationMeta(
    'namaPelaku',
  );
  @override
  late final GeneratedColumn<String> namaPelaku = GeneratedColumn<String>(
    'nama_pelaku',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peranPelakuMeta = const VerificationMeta(
    'peranPelaku',
  );
  @override
  late final GeneratedColumn<String> peranPelaku = GeneratedColumn<String>(
    'peran_pelaku',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sumberMeta = const VerificationMeta('sumber');
  @override
  late final GeneratedColumn<String> sumber = GeneratedColumn<String>(
    'sumber',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idRiwayat,
    idLokal,
    idLokalPelayaran,
    jenis,
    nilaiLama,
    nilaiBaru,
    alasan,
    waktuPerubahan,
    namaPelaku,
    peranPelaku,
    sumber,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'riwayat';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataRiwayat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_riwayat')) {
      context.handle(
        _idRiwayatMeta,
        idRiwayat.isAcceptableOrUnknown(data['id_riwayat']!, _idRiwayatMeta),
      );
    }
    if (data.containsKey('id_lokal')) {
      context.handle(
        _idLokalMeta,
        idLokal.isAcceptableOrUnknown(data['id_lokal']!, _idLokalMeta),
      );
    } else if (isInserting) {
      context.missing(_idLokalMeta);
    }
    if (data.containsKey('id_lokal_pelayaran')) {
      context.handle(
        _idLokalPelayaranMeta,
        idLokalPelayaran.isAcceptableOrUnknown(
          data['id_lokal_pelayaran']!,
          _idLokalPelayaranMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idLokalPelayaranMeta);
    }
    if (data.containsKey('jenis')) {
      context.handle(
        _jenisMeta,
        jenis.isAcceptableOrUnknown(data['jenis']!, _jenisMeta),
      );
    } else if (isInserting) {
      context.missing(_jenisMeta);
    }
    if (data.containsKey('nilai_lama')) {
      context.handle(
        _nilaiLamaMeta,
        nilaiLama.isAcceptableOrUnknown(data['nilai_lama']!, _nilaiLamaMeta),
      );
    }
    if (data.containsKey('nilai_baru')) {
      context.handle(
        _nilaiBaruMeta,
        nilaiBaru.isAcceptableOrUnknown(data['nilai_baru']!, _nilaiBaruMeta),
      );
    } else if (isInserting) {
      context.missing(_nilaiBaruMeta);
    }
    if (data.containsKey('alasan')) {
      context.handle(
        _alasanMeta,
        alasan.isAcceptableOrUnknown(data['alasan']!, _alasanMeta),
      );
    }
    if (data.containsKey('nama_pelaku')) {
      context.handle(
        _namaPelakuMeta,
        namaPelaku.isAcceptableOrUnknown(data['nama_pelaku']!, _namaPelakuMeta),
      );
    } else if (isInserting) {
      context.missing(_namaPelakuMeta);
    }
    if (data.containsKey('peran_pelaku')) {
      context.handle(
        _peranPelakuMeta,
        peranPelaku.isAcceptableOrUnknown(
          data['peran_pelaku']!,
          _peranPelakuMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_peranPelakuMeta);
    }
    if (data.containsKey('sumber')) {
      context.handle(
        _sumberMeta,
        sumber.isAcceptableOrUnknown(data['sumber']!, _sumberMeta),
      );
    } else if (isInserting) {
      context.missing(_sumberMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataRiwayat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataRiwayat(
      idRiwayat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_riwayat'],
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      idLokalPelayaran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_pelayaran'],
      )!,
      jenis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis'],
      )!,
      nilaiLama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nilai_lama'],
      ),
      nilaiBaru: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nilai_baru'],
      )!,
      alasan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alasan'],
      ),
      waktuPerubahan: $RiwayatTable.$converterwaktuPerubahan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}waktu_perubahan'],
        )!,
      ),
      namaPelaku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_pelaku'],
      )!,
      peranPelaku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peran_pelaku'],
      )!,
      sumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sumber'],
      )!,
    );
  }

  @override
  $RiwayatTable createAlias(String alias) {
    return $RiwayatTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterwaktuPerubahan =
      const KonverterWaktuUtc();
}

class DataRiwayat extends DataClass implements Insertable<DataRiwayat> {
  final String? idRiwayat;
  final String idLokal;
  final String idLokalPelayaran;
  final String jenis;
  final String? nilaiLama;
  final String nilaiBaru;
  final String? alasan;
  final DateTime waktuPerubahan;
  final String namaPelaku;
  final String peranPelaku;
  final String sumber;
  const DataRiwayat({
    this.idRiwayat,
    required this.idLokal,
    required this.idLokalPelayaran,
    required this.jenis,
    this.nilaiLama,
    required this.nilaiBaru,
    this.alasan,
    required this.waktuPerubahan,
    required this.namaPelaku,
    required this.peranPelaku,
    required this.sumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || idRiwayat != null) {
      map['id_riwayat'] = Variable<String>(idRiwayat);
    }
    map['id_lokal'] = Variable<String>(idLokal);
    map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran);
    map['jenis'] = Variable<String>(jenis);
    if (!nullToAbsent || nilaiLama != null) {
      map['nilai_lama'] = Variable<String>(nilaiLama);
    }
    map['nilai_baru'] = Variable<String>(nilaiBaru);
    if (!nullToAbsent || alasan != null) {
      map['alasan'] = Variable<String>(alasan);
    }
    {
      map['waktu_perubahan'] = Variable<String>(
        $RiwayatTable.$converterwaktuPerubahan.toSql(waktuPerubahan),
      );
    }
    map['nama_pelaku'] = Variable<String>(namaPelaku);
    map['peran_pelaku'] = Variable<String>(peranPelaku);
    map['sumber'] = Variable<String>(sumber);
    return map;
  }

  RiwayatCompanion toCompanion(bool nullToAbsent) {
    return RiwayatCompanion(
      idRiwayat: idRiwayat == null && nullToAbsent
          ? const Value.absent()
          : Value(idRiwayat),
      idLokal: Value(idLokal),
      idLokalPelayaran: Value(idLokalPelayaran),
      jenis: Value(jenis),
      nilaiLama: nilaiLama == null && nullToAbsent
          ? const Value.absent()
          : Value(nilaiLama),
      nilaiBaru: Value(nilaiBaru),
      alasan: alasan == null && nullToAbsent
          ? const Value.absent()
          : Value(alasan),
      waktuPerubahan: Value(waktuPerubahan),
      namaPelaku: Value(namaPelaku),
      peranPelaku: Value(peranPelaku),
      sumber: Value(sumber),
    );
  }

  factory DataRiwayat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataRiwayat(
      idRiwayat: serializer.fromJson<String?>(json['idRiwayat']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      idLokalPelayaran: serializer.fromJson<String>(json['idLokalPelayaran']),
      jenis: serializer.fromJson<String>(json['jenis']),
      nilaiLama: serializer.fromJson<String?>(json['nilaiLama']),
      nilaiBaru: serializer.fromJson<String>(json['nilaiBaru']),
      alasan: serializer.fromJson<String?>(json['alasan']),
      waktuPerubahan: serializer.fromJson<DateTime>(json['waktuPerubahan']),
      namaPelaku: serializer.fromJson<String>(json['namaPelaku']),
      peranPelaku: serializer.fromJson<String>(json['peranPelaku']),
      sumber: serializer.fromJson<String>(json['sumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idRiwayat': serializer.toJson<String?>(idRiwayat),
      'idLokal': serializer.toJson<String>(idLokal),
      'idLokalPelayaran': serializer.toJson<String>(idLokalPelayaran),
      'jenis': serializer.toJson<String>(jenis),
      'nilaiLama': serializer.toJson<String?>(nilaiLama),
      'nilaiBaru': serializer.toJson<String>(nilaiBaru),
      'alasan': serializer.toJson<String?>(alasan),
      'waktuPerubahan': serializer.toJson<DateTime>(waktuPerubahan),
      'namaPelaku': serializer.toJson<String>(namaPelaku),
      'peranPelaku': serializer.toJson<String>(peranPelaku),
      'sumber': serializer.toJson<String>(sumber),
    };
  }

  DataRiwayat copyWith({
    Value<String?> idRiwayat = const Value.absent(),
    String? idLokal,
    String? idLokalPelayaran,
    String? jenis,
    Value<String?> nilaiLama = const Value.absent(),
    String? nilaiBaru,
    Value<String?> alasan = const Value.absent(),
    DateTime? waktuPerubahan,
    String? namaPelaku,
    String? peranPelaku,
    String? sumber,
  }) => DataRiwayat(
    idRiwayat: idRiwayat.present ? idRiwayat.value : this.idRiwayat,
    idLokal: idLokal ?? this.idLokal,
    idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
    jenis: jenis ?? this.jenis,
    nilaiLama: nilaiLama.present ? nilaiLama.value : this.nilaiLama,
    nilaiBaru: nilaiBaru ?? this.nilaiBaru,
    alasan: alasan.present ? alasan.value : this.alasan,
    waktuPerubahan: waktuPerubahan ?? this.waktuPerubahan,
    namaPelaku: namaPelaku ?? this.namaPelaku,
    peranPelaku: peranPelaku ?? this.peranPelaku,
    sumber: sumber ?? this.sumber,
  );
  DataRiwayat copyWithCompanion(RiwayatCompanion data) {
    return DataRiwayat(
      idRiwayat: data.idRiwayat.present ? data.idRiwayat.value : this.idRiwayat,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      idLokalPelayaran: data.idLokalPelayaran.present
          ? data.idLokalPelayaran.value
          : this.idLokalPelayaran,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      nilaiLama: data.nilaiLama.present ? data.nilaiLama.value : this.nilaiLama,
      nilaiBaru: data.nilaiBaru.present ? data.nilaiBaru.value : this.nilaiBaru,
      alasan: data.alasan.present ? data.alasan.value : this.alasan,
      waktuPerubahan: data.waktuPerubahan.present
          ? data.waktuPerubahan.value
          : this.waktuPerubahan,
      namaPelaku: data.namaPelaku.present
          ? data.namaPelaku.value
          : this.namaPelaku,
      peranPelaku: data.peranPelaku.present
          ? data.peranPelaku.value
          : this.peranPelaku,
      sumber: data.sumber.present ? data.sumber.value : this.sumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataRiwayat(')
          ..write('idRiwayat: $idRiwayat, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('jenis: $jenis, ')
          ..write('nilaiLama: $nilaiLama, ')
          ..write('nilaiBaru: $nilaiBaru, ')
          ..write('alasan: $alasan, ')
          ..write('waktuPerubahan: $waktuPerubahan, ')
          ..write('namaPelaku: $namaPelaku, ')
          ..write('peranPelaku: $peranPelaku, ')
          ..write('sumber: $sumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idRiwayat,
    idLokal,
    idLokalPelayaran,
    jenis,
    nilaiLama,
    nilaiBaru,
    alasan,
    waktuPerubahan,
    namaPelaku,
    peranPelaku,
    sumber,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataRiwayat &&
          other.idRiwayat == this.idRiwayat &&
          other.idLokal == this.idLokal &&
          other.idLokalPelayaran == this.idLokalPelayaran &&
          other.jenis == this.jenis &&
          other.nilaiLama == this.nilaiLama &&
          other.nilaiBaru == this.nilaiBaru &&
          other.alasan == this.alasan &&
          other.waktuPerubahan == this.waktuPerubahan &&
          other.namaPelaku == this.namaPelaku &&
          other.peranPelaku == this.peranPelaku &&
          other.sumber == this.sumber);
}

class RiwayatCompanion extends UpdateCompanion<DataRiwayat> {
  final Value<String?> idRiwayat;
  final Value<String> idLokal;
  final Value<String> idLokalPelayaran;
  final Value<String> jenis;
  final Value<String?> nilaiLama;
  final Value<String> nilaiBaru;
  final Value<String?> alasan;
  final Value<DateTime> waktuPerubahan;
  final Value<String> namaPelaku;
  final Value<String> peranPelaku;
  final Value<String> sumber;
  final Value<int> rowid;
  const RiwayatCompanion({
    this.idRiwayat = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.idLokalPelayaran = const Value.absent(),
    this.jenis = const Value.absent(),
    this.nilaiLama = const Value.absent(),
    this.nilaiBaru = const Value.absent(),
    this.alasan = const Value.absent(),
    this.waktuPerubahan = const Value.absent(),
    this.namaPelaku = const Value.absent(),
    this.peranPelaku = const Value.absent(),
    this.sumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RiwayatCompanion.insert({
    this.idRiwayat = const Value.absent(),
    required String idLokal,
    required String idLokalPelayaran,
    required String jenis,
    this.nilaiLama = const Value.absent(),
    required String nilaiBaru,
    this.alasan = const Value.absent(),
    required DateTime waktuPerubahan,
    required String namaPelaku,
    required String peranPelaku,
    required String sumber,
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       idLokalPelayaran = Value(idLokalPelayaran),
       jenis = Value(jenis),
       nilaiBaru = Value(nilaiBaru),
       waktuPerubahan = Value(waktuPerubahan),
       namaPelaku = Value(namaPelaku),
       peranPelaku = Value(peranPelaku),
       sumber = Value(sumber);
  static Insertable<DataRiwayat> custom({
    Expression<String>? idRiwayat,
    Expression<String>? idLokal,
    Expression<String>? idLokalPelayaran,
    Expression<String>? jenis,
    Expression<String>? nilaiLama,
    Expression<String>? nilaiBaru,
    Expression<String>? alasan,
    Expression<String>? waktuPerubahan,
    Expression<String>? namaPelaku,
    Expression<String>? peranPelaku,
    Expression<String>? sumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idRiwayat != null) 'id_riwayat': idRiwayat,
      if (idLokal != null) 'id_lokal': idLokal,
      if (idLokalPelayaran != null) 'id_lokal_pelayaran': idLokalPelayaran,
      if (jenis != null) 'jenis': jenis,
      if (nilaiLama != null) 'nilai_lama': nilaiLama,
      if (nilaiBaru != null) 'nilai_baru': nilaiBaru,
      if (alasan != null) 'alasan': alasan,
      if (waktuPerubahan != null) 'waktu_perubahan': waktuPerubahan,
      if (namaPelaku != null) 'nama_pelaku': namaPelaku,
      if (peranPelaku != null) 'peran_pelaku': peranPelaku,
      if (sumber != null) 'sumber': sumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RiwayatCompanion copyWith({
    Value<String?>? idRiwayat,
    Value<String>? idLokal,
    Value<String>? idLokalPelayaran,
    Value<String>? jenis,
    Value<String?>? nilaiLama,
    Value<String>? nilaiBaru,
    Value<String?>? alasan,
    Value<DateTime>? waktuPerubahan,
    Value<String>? namaPelaku,
    Value<String>? peranPelaku,
    Value<String>? sumber,
    Value<int>? rowid,
  }) {
    return RiwayatCompanion(
      idRiwayat: idRiwayat ?? this.idRiwayat,
      idLokal: idLokal ?? this.idLokal,
      idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
      jenis: jenis ?? this.jenis,
      nilaiLama: nilaiLama ?? this.nilaiLama,
      nilaiBaru: nilaiBaru ?? this.nilaiBaru,
      alasan: alasan ?? this.alasan,
      waktuPerubahan: waktuPerubahan ?? this.waktuPerubahan,
      namaPelaku: namaPelaku ?? this.namaPelaku,
      peranPelaku: peranPelaku ?? this.peranPelaku,
      sumber: sumber ?? this.sumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idRiwayat.present) {
      map['id_riwayat'] = Variable<String>(idRiwayat.value);
    }
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (idLokalPelayaran.present) {
      map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(jenis.value);
    }
    if (nilaiLama.present) {
      map['nilai_lama'] = Variable<String>(nilaiLama.value);
    }
    if (nilaiBaru.present) {
      map['nilai_baru'] = Variable<String>(nilaiBaru.value);
    }
    if (alasan.present) {
      map['alasan'] = Variable<String>(alasan.value);
    }
    if (waktuPerubahan.present) {
      map['waktu_perubahan'] = Variable<String>(
        $RiwayatTable.$converterwaktuPerubahan.toSql(waktuPerubahan.value),
      );
    }
    if (namaPelaku.present) {
      map['nama_pelaku'] = Variable<String>(namaPelaku.value);
    }
    if (peranPelaku.present) {
      map['peran_pelaku'] = Variable<String>(peranPelaku.value);
    }
    if (sumber.present) {
      map['sumber'] = Variable<String>(sumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RiwayatCompanion(')
          ..write('idRiwayat: $idRiwayat, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('jenis: $jenis, ')
          ..write('nilaiLama: $nilaiLama, ')
          ..write('nilaiBaru: $nilaiBaru, ')
          ..write('alasan: $alasan, ')
          ..write('waktuPerubahan: $waktuPerubahan, ')
          ..write('namaPelaku: $namaPelaku, ')
          ..write('peranPelaku: $peranPelaku, ')
          ..write('sumber: $sumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$DatabaseLokal extends GeneratedDatabase {
  _$DatabaseLokal(QueryExecutor e) : super(e);
  $DatabaseLokalManager get managers => $DatabaseLokalManager(this);
  late final $AntreanSinkronTable antreanSinkron = $AntreanSinkronTable(this);
  late final $KapalTable kapal = $KapalTable(this);
  late final $PelayaranTable pelayaran = $PelayaranTable(this);
  late final $RiwayatTable riwayat = $RiwayatTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    antreanSinkron,
    kapal,
    pelayaran,
    riwayat,
  ];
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
typedef $$KapalTableCreateCompanionBuilder = KapalCompanion Function({
  required String idKapal,
  required String namaKapal,
  Value<String?> nomorRegistrasi,
  required String pangkalan,
  Value<String?> catatan,
  required String namaPengelola,
  Value<String?> namaNakhoda,
  Value<String?> statusPelayaran,
  Value<bool> terlambat,
  Value<DateTime?> sinkronTerakhir,
  Value<int> rowid,
});
typedef $$KapalTableUpdateCompanionBuilder = KapalCompanion Function({
  Value<String> idKapal,
  Value<String> namaKapal,
  Value<String?> nomorRegistrasi,
  Value<String> pangkalan,
  Value<String?> catatan,
  Value<String> namaPengelola,
  Value<String?> namaNakhoda,
  Value<String?> statusPelayaran,
  Value<bool> terlambat,
  Value<DateTime?> sinkronTerakhir,
  Value<int> rowid,
});

class $$KapalTableFilterComposer
    extends Composer<_$DatabaseLokal, $KapalTable> {
  $$KapalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idKapal => $composableBuilder(
    column: $table.idKapal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaKapal => $composableBuilder(
    column: $table.namaKapal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomorRegistrasi => $composableBuilder(
    column: $table.nomorRegistrasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pangkalan => $composableBuilder(
    column: $table.pangkalan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaPengelola => $composableBuilder(
    column: $table.namaPengelola,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaNakhoda => $composableBuilder(
    column: $table.namaNakhoda,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusPelayaran => $composableBuilder(
    column: $table.statusPelayaran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get terlambat => $composableBuilder(
    column: $table.terlambat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String>
  get sinkronTerakhir => $composableBuilder(
    column: $table.sinkronTerakhir,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$KapalTableOrderingComposer
    extends Composer<_$DatabaseLokal, $KapalTable> {
  $$KapalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idKapal => $composableBuilder(
    column: $table.idKapal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaKapal => $composableBuilder(
    column: $table.namaKapal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomorRegistrasi => $composableBuilder(
    column: $table.nomorRegistrasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pangkalan => $composableBuilder(
    column: $table.pangkalan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaPengelola => $composableBuilder(
    column: $table.namaPengelola,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaNakhoda => $composableBuilder(
    column: $table.namaNakhoda,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusPelayaran => $composableBuilder(
    column: $table.statusPelayaran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get terlambat => $composableBuilder(
    column: $table.terlambat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sinkronTerakhir => $composableBuilder(
    column: $table.sinkronTerakhir,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KapalTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $KapalTable> {
  $$KapalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idKapal =>
      $composableBuilder(column: $table.idKapal, builder: (column) => column);

  GeneratedColumn<String> get namaKapal =>
      $composableBuilder(column: $table.namaKapal, builder: (column) => column);

  GeneratedColumn<String> get nomorRegistrasi => $composableBuilder(
    column: $table.nomorRegistrasi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pangkalan =>
      $composableBuilder(column: $table.pangkalan, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumn<String> get namaPengelola => $composableBuilder(
    column: $table.namaPengelola,
    builder: (column) => column,
  );

  GeneratedColumn<String> get namaNakhoda => $composableBuilder(
    column: $table.namaNakhoda,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusPelayaran => $composableBuilder(
    column: $table.statusPelayaran,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get terlambat =>
      $composableBuilder(column: $table.terlambat, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get sinkronTerakhir =>
      $composableBuilder(
        column: $table.sinkronTerakhir,
        builder: (column) => column,
      );
}

class $$KapalTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $KapalTable,
          DataKapal,
          $$KapalTableFilterComposer,
          $$KapalTableOrderingComposer,
          $$KapalTableAnnotationComposer,
          $$KapalTableCreateCompanionBuilder,
          $$KapalTableUpdateCompanionBuilder,
          (DataKapal, BaseReferences<_$DatabaseLokal, $KapalTable, DataKapal>),
          DataKapal,
          PrefetchHooks Function()
        > {
  $$KapalTableTableManager(_$DatabaseLokal db, $KapalTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KapalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KapalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KapalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> idKapal = const Value.absent(),
                Value<String> namaKapal = const Value.absent(),
                Value<String?> nomorRegistrasi = const Value.absent(),
                Value<String> pangkalan = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
                Value<String> namaPengelola = const Value.absent(),
                Value<String?> namaNakhoda = const Value.absent(),
                Value<String?> statusPelayaran = const Value.absent(),
                Value<bool> terlambat = const Value.absent(),
                Value<DateTime?> sinkronTerakhir = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KapalCompanion(
                idKapal: idKapal,
                namaKapal: namaKapal,
                nomorRegistrasi: nomorRegistrasi,
                pangkalan: pangkalan,
                catatan: catatan,
                namaPengelola: namaPengelola,
                namaNakhoda: namaNakhoda,
                statusPelayaran: statusPelayaran,
                terlambat: terlambat,
                sinkronTerakhir: sinkronTerakhir,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idKapal,
                required String namaKapal,
                Value<String?> nomorRegistrasi = const Value.absent(),
                required String pangkalan,
                Value<String?> catatan = const Value.absent(),
                required String namaPengelola,
                Value<String?> namaNakhoda = const Value.absent(),
                Value<String?> statusPelayaran = const Value.absent(),
                Value<bool> terlambat = const Value.absent(),
                Value<DateTime?> sinkronTerakhir = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KapalCompanion.insert(
                idKapal: idKapal,
                namaKapal: namaKapal,
                nomorRegistrasi: nomorRegistrasi,
                pangkalan: pangkalan,
                catatan: catatan,
                namaPengelola: namaPengelola,
                namaNakhoda: namaNakhoda,
                statusPelayaran: statusPelayaran,
                terlambat: terlambat,
                sinkronTerakhir: sinkronTerakhir,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KapalTable, DataKapal>(table),
                  BaseReferences<_$DatabaseLokal, $KapalTable, DataKapal>(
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

typedef $$KapalTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $KapalTable,
      DataKapal,
      $$KapalTableFilterComposer,
      $$KapalTableOrderingComposer,
      $$KapalTableAnnotationComposer,
      $$KapalTableCreateCompanionBuilder,
      $$KapalTableUpdateCompanionBuilder,
      (DataKapal, BaseReferences<_$DatabaseLokal, $KapalTable, DataKapal>),
      DataKapal,
      PrefetchHooks Function()
    >;
typedef $$PelayaranTableCreateCompanionBuilder = PelayaranCompanion Function({
  Value<String?> idPelayaran,
  required String idLokal,
  required String idKapal,
  Value<String?> kode,
  required String status,
  Value<bool> denganPengecualian,
  required String tglRencanaBerangkat,
  Value<DateTime?> waktuBerangkat,
  required DateTime estimasiPulang,
  Value<DateTime?> waktuPulangAktual,
  Value<String?> alasanBatal,
  Value<String?> catatan,
  Value<bool> terlambat,
  Value<int?> versi,
  Value<int> rowid,
});
typedef $$PelayaranTableUpdateCompanionBuilder = PelayaranCompanion Function({
  Value<String?> idPelayaran,
  Value<String> idLokal,
  Value<String> idKapal,
  Value<String?> kode,
  Value<String> status,
  Value<bool> denganPengecualian,
  Value<String> tglRencanaBerangkat,
  Value<DateTime?> waktuBerangkat,
  Value<DateTime> estimasiPulang,
  Value<DateTime?> waktuPulangAktual,
  Value<String?> alasanBatal,
  Value<String?> catatan,
  Value<bool> terlambat,
  Value<int?> versi,
  Value<int> rowid,
});

class $$PelayaranTableFilterComposer
    extends Composer<_$DatabaseLokal, $PelayaranTable> {
  $$PelayaranTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idPelayaran => $composableBuilder(
    column: $table.idPelayaran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idKapal => $composableBuilder(
    column: $table.idKapal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get denganPengecualian => $composableBuilder(
    column: $table.denganPengecualian,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tglRencanaBerangkat => $composableBuilder(
    column: $table.tglRencanaBerangkat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String>
  get waktuBerangkat => $composableBuilder(
    column: $table.waktuBerangkat,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String>
  get estimasiPulang => $composableBuilder(
    column: $table.estimasiPulang,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String>
  get waktuPulangAktual => $composableBuilder(
    column: $table.waktuPulangAktual,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get alasanBatal => $composableBuilder(
    column: $table.alasanBatal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get terlambat => $composableBuilder(
    column: $table.terlambat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versi => $composableBuilder(
    column: $table.versi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PelayaranTableOrderingComposer
    extends Composer<_$DatabaseLokal, $PelayaranTable> {
  $$PelayaranTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idPelayaran => $composableBuilder(
    column: $table.idPelayaran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idKapal => $composableBuilder(
    column: $table.idKapal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get denganPengecualian => $composableBuilder(
    column: $table.denganPengecualian,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tglRencanaBerangkat => $composableBuilder(
    column: $table.tglRencanaBerangkat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waktuBerangkat => $composableBuilder(
    column: $table.waktuBerangkat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estimasiPulang => $composableBuilder(
    column: $table.estimasiPulang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waktuPulangAktual => $composableBuilder(
    column: $table.waktuPulangAktual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alasanBatal => $composableBuilder(
    column: $table.alasanBatal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get terlambat => $composableBuilder(
    column: $table.terlambat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versi => $composableBuilder(
    column: $table.versi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PelayaranTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $PelayaranTable> {
  $$PelayaranTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idPelayaran => $composableBuilder(
    column: $table.idPelayaran,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get idKapal =>
      $composableBuilder(column: $table.idKapal, builder: (column) => column);

  GeneratedColumn<String> get kode =>
      $composableBuilder(column: $table.kode, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get denganPengecualian => $composableBuilder(
    column: $table.denganPengecualian,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tglRencanaBerangkat => $composableBuilder(
    column: $table.tglRencanaBerangkat,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get waktuBerangkat =>
      $composableBuilder(
        column: $table.waktuBerangkat,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, String> get estimasiPulang =>
      $composableBuilder(
        column: $table.estimasiPulang,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, String> get waktuPulangAktual =>
      $composableBuilder(
        column: $table.waktuPulangAktual,
        builder: (column) => column,
      );

  GeneratedColumn<String> get alasanBatal => $composableBuilder(
    column: $table.alasanBatal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumn<bool> get terlambat =>
      $composableBuilder(column: $table.terlambat, builder: (column) => column);

  GeneratedColumn<int> get versi =>
      $composableBuilder(column: $table.versi, builder: (column) => column);
}

class $$PelayaranTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $PelayaranTable,
          DataPelayaran,
          $$PelayaranTableFilterComposer,
          $$PelayaranTableOrderingComposer,
          $$PelayaranTableAnnotationComposer,
          $$PelayaranTableCreateCompanionBuilder,
          $$PelayaranTableUpdateCompanionBuilder,
          (
            DataPelayaran,
            BaseReferences<_$DatabaseLokal, $PelayaranTable, DataPelayaran>,
          ),
          DataPelayaran,
          PrefetchHooks Function()
        > {
  $$PelayaranTableTableManager(_$DatabaseLokal db, $PelayaranTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PelayaranTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PelayaranTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PelayaranTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> idPelayaran = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String> idKapal = const Value.absent(),
                Value<String?> kode = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<bool> denganPengecualian = const Value.absent(),
                Value<String> tglRencanaBerangkat = const Value.absent(),
                Value<DateTime?> waktuBerangkat = const Value.absent(),
                Value<DateTime> estimasiPulang = const Value.absent(),
                Value<DateTime?> waktuPulangAktual = const Value.absent(),
                Value<String?> alasanBatal = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
                Value<bool> terlambat = const Value.absent(),
                Value<int?> versi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PelayaranCompanion(
                idPelayaran: idPelayaran,
                idLokal: idLokal,
                idKapal: idKapal,
                kode: kode,
                status: status,
                denganPengecualian: denganPengecualian,
                tglRencanaBerangkat: tglRencanaBerangkat,
                waktuBerangkat: waktuBerangkat,
                estimasiPulang: estimasiPulang,
                waktuPulangAktual: waktuPulangAktual,
                alasanBatal: alasanBatal,
                catatan: catatan,
                terlambat: terlambat,
                versi: versi,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> idPelayaran = const Value.absent(),
                required String idLokal,
                required String idKapal,
                Value<String?> kode = const Value.absent(),
                required String status,
                Value<bool> denganPengecualian = const Value.absent(),
                required String tglRencanaBerangkat,
                Value<DateTime?> waktuBerangkat = const Value.absent(),
                required DateTime estimasiPulang,
                Value<DateTime?> waktuPulangAktual = const Value.absent(),
                Value<String?> alasanBatal = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
                Value<bool> terlambat = const Value.absent(),
                Value<int?> versi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PelayaranCompanion.insert(
                idPelayaran: idPelayaran,
                idLokal: idLokal,
                idKapal: idKapal,
                kode: kode,
                status: status,
                denganPengecualian: denganPengecualian,
                tglRencanaBerangkat: tglRencanaBerangkat,
                waktuBerangkat: waktuBerangkat,
                estimasiPulang: estimasiPulang,
                waktuPulangAktual: waktuPulangAktual,
                alasanBatal: alasanBatal,
                catatan: catatan,
                terlambat: terlambat,
                versi: versi,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PelayaranTable, DataPelayaran>(table),
                  BaseReferences<
                    _$DatabaseLokal,
                    $PelayaranTable,
                    DataPelayaran
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PelayaranTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $PelayaranTable,
      DataPelayaran,
      $$PelayaranTableFilterComposer,
      $$PelayaranTableOrderingComposer,
      $$PelayaranTableAnnotationComposer,
      $$PelayaranTableCreateCompanionBuilder,
      $$PelayaranTableUpdateCompanionBuilder,
      (
        DataPelayaran,
        BaseReferences<_$DatabaseLokal, $PelayaranTable, DataPelayaran>,
      ),
      DataPelayaran,
      PrefetchHooks Function()
    >;
typedef $$RiwayatTableCreateCompanionBuilder = RiwayatCompanion Function({
  Value<String?> idRiwayat,
  required String idLokal,
  required String idLokalPelayaran,
  required String jenis,
  Value<String?> nilaiLama,
  required String nilaiBaru,
  Value<String?> alasan,
  required DateTime waktuPerubahan,
  required String namaPelaku,
  required String peranPelaku,
  required String sumber,
  Value<int> rowid,
});
typedef $$RiwayatTableUpdateCompanionBuilder = RiwayatCompanion Function({
  Value<String?> idRiwayat,
  Value<String> idLokal,
  Value<String> idLokalPelayaran,
  Value<String> jenis,
  Value<String?> nilaiLama,
  Value<String> nilaiBaru,
  Value<String?> alasan,
  Value<DateTime> waktuPerubahan,
  Value<String> namaPelaku,
  Value<String> peranPelaku,
  Value<String> sumber,
  Value<int> rowid,
});

class $$RiwayatTableFilterComposer
    extends Composer<_$DatabaseLokal, $RiwayatTable> {
  $$RiwayatTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idRiwayat => $composableBuilder(
    column: $table.idRiwayat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nilaiLama => $composableBuilder(
    column: $table.nilaiLama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nilaiBaru => $composableBuilder(
    column: $table.nilaiBaru,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alasan => $composableBuilder(
    column: $table.alasan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String>
  get waktuPerubahan => $composableBuilder(
    column: $table.waktuPerubahan,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get namaPelaku => $composableBuilder(
    column: $table.namaPelaku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peranPelaku => $composableBuilder(
    column: $table.peranPelaku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sumber => $composableBuilder(
    column: $table.sumber,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RiwayatTableOrderingComposer
    extends Composer<_$DatabaseLokal, $RiwayatTable> {
  $$RiwayatTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idRiwayat => $composableBuilder(
    column: $table.idRiwayat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nilaiLama => $composableBuilder(
    column: $table.nilaiLama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nilaiBaru => $composableBuilder(
    column: $table.nilaiBaru,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alasan => $composableBuilder(
    column: $table.alasan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waktuPerubahan => $composableBuilder(
    column: $table.waktuPerubahan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaPelaku => $composableBuilder(
    column: $table.namaPelaku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peranPelaku => $composableBuilder(
    column: $table.peranPelaku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sumber => $composableBuilder(
    column: $table.sumber,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RiwayatTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $RiwayatTable> {
  $$RiwayatTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idRiwayat =>
      $composableBuilder(column: $table.idRiwayat, builder: (column) => column);

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jenis =>
      $composableBuilder(column: $table.jenis, builder: (column) => column);

  GeneratedColumn<String> get nilaiLama =>
      $composableBuilder(column: $table.nilaiLama, builder: (column) => column);

  GeneratedColumn<String> get nilaiBaru =>
      $composableBuilder(column: $table.nilaiBaru, builder: (column) => column);

  GeneratedColumn<String> get alasan =>
      $composableBuilder(column: $table.alasan, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get waktuPerubahan =>
      $composableBuilder(
        column: $table.waktuPerubahan,
        builder: (column) => column,
      );

  GeneratedColumn<String> get namaPelaku => $composableBuilder(
    column: $table.namaPelaku,
    builder: (column) => column,
  );

  GeneratedColumn<String> get peranPelaku => $composableBuilder(
    column: $table.peranPelaku,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sumber =>
      $composableBuilder(column: $table.sumber, builder: (column) => column);
}

class $$RiwayatTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $RiwayatTable,
          DataRiwayat,
          $$RiwayatTableFilterComposer,
          $$RiwayatTableOrderingComposer,
          $$RiwayatTableAnnotationComposer,
          $$RiwayatTableCreateCompanionBuilder,
          $$RiwayatTableUpdateCompanionBuilder,
          (
            DataRiwayat,
            BaseReferences<_$DatabaseLokal, $RiwayatTable, DataRiwayat>,
          ),
          DataRiwayat,
          PrefetchHooks Function()
        > {
  $$RiwayatTableTableManager(_$DatabaseLokal db, $RiwayatTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RiwayatTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RiwayatTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RiwayatTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> idRiwayat = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String> idLokalPelayaran = const Value.absent(),
                Value<String> jenis = const Value.absent(),
                Value<String?> nilaiLama = const Value.absent(),
                Value<String> nilaiBaru = const Value.absent(),
                Value<String?> alasan = const Value.absent(),
                Value<DateTime> waktuPerubahan = const Value.absent(),
                Value<String> namaPelaku = const Value.absent(),
                Value<String> peranPelaku = const Value.absent(),
                Value<String> sumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RiwayatCompanion(
                idRiwayat: idRiwayat,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                jenis: jenis,
                nilaiLama: nilaiLama,
                nilaiBaru: nilaiBaru,
                alasan: alasan,
                waktuPerubahan: waktuPerubahan,
                namaPelaku: namaPelaku,
                peranPelaku: peranPelaku,
                sumber: sumber,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> idRiwayat = const Value.absent(),
                required String idLokal,
                required String idLokalPelayaran,
                required String jenis,
                Value<String?> nilaiLama = const Value.absent(),
                required String nilaiBaru,
                Value<String?> alasan = const Value.absent(),
                required DateTime waktuPerubahan,
                required String namaPelaku,
                required String peranPelaku,
                required String sumber,
                Value<int> rowid = const Value.absent(),
              }) => RiwayatCompanion.insert(
                idRiwayat: idRiwayat,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                jenis: jenis,
                nilaiLama: nilaiLama,
                nilaiBaru: nilaiBaru,
                alasan: alasan,
                waktuPerubahan: waktuPerubahan,
                namaPelaku: namaPelaku,
                peranPelaku: peranPelaku,
                sumber: sumber,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RiwayatTable, DataRiwayat>(table),
                  BaseReferences<_$DatabaseLokal, $RiwayatTable, DataRiwayat>(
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

typedef $$RiwayatTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $RiwayatTable,
      DataRiwayat,
      $$RiwayatTableFilterComposer,
      $$RiwayatTableOrderingComposer,
      $$RiwayatTableAnnotationComposer,
      $$RiwayatTableCreateCompanionBuilder,
      $$RiwayatTableUpdateCompanionBuilder,
      (
        DataRiwayat,
        BaseReferences<_$DatabaseLokal, $RiwayatTable, DataRiwayat>,
      ),
      DataRiwayat,
      PrefetchHooks Function()
    >;

class $DatabaseLokalManager {
  final _$DatabaseLokal _db;
  $DatabaseLokalManager(this._db);
  $$AntreanSinkronTableTableManager get antreanSinkron =>
      $$AntreanSinkronTableTableManager(_db, _db.antreanSinkron);
  $$KapalTableTableManager get kapal =>
      $$KapalTableTableManager(_db, _db.kapal);
  $$PelayaranTableTableManager get pelayaran =>
      $$PelayaranTableTableManager(_db, _db.pelayaran);
  $$RiwayatTableTableManager get riwayat =>
      $$RiwayatTableTableManager(_db, _db.riwayat);
}
