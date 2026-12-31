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

class $PersinggahanTable extends Persinggahan
    with TableInfo<$PersinggahanTable, DataPersinggahan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersinggahanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idPersinggahanMeta = const VerificationMeta(
    'idPersinggahan',
  );
  @override
  late final GeneratedColumn<String> idPersinggahan = GeneratedColumn<String>(
    'id_persinggahan',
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
  static const VerificationMeta _lokasiMeta = const VerificationMeta('lokasi');
  @override
  late final GeneratedColumn<String> lokasi = GeneratedColumn<String>(
    'lokasi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tglTibaMeta = const VerificationMeta(
    'tglTiba',
  );
  @override
  late final GeneratedColumn<String> tglTiba = GeneratedColumn<String>(
    'tgl_tiba',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tglBerangkatMeta = const VerificationMeta(
    'tglBerangkat',
  );
  @override
  late final GeneratedColumn<String> tglBerangkat = GeneratedColumn<String>(
    'tgl_berangkat',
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dihapusPada =
      GeneratedColumn<String>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PersinggahanTable.$converterdihapusPadan);
  @override
  List<GeneratedColumn> get $columns => [
    idPersinggahan,
    idLokal,
    idLokalPelayaran,
    lokasi,
    tglTiba,
    tglBerangkat,
    catatan,
    dihapusPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'persinggahan';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataPersinggahan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_persinggahan')) {
      context.handle(
        _idPersinggahanMeta,
        idPersinggahan.isAcceptableOrUnknown(
          data['id_persinggahan']!,
          _idPersinggahanMeta,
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
    if (data.containsKey('lokasi')) {
      context.handle(
        _lokasiMeta,
        lokasi.isAcceptableOrUnknown(data['lokasi']!, _lokasiMeta),
      );
    } else if (isInserting) {
      context.missing(_lokasiMeta);
    }
    if (data.containsKey('tgl_tiba')) {
      context.handle(
        _tglTibaMeta,
        tglTiba.isAcceptableOrUnknown(data['tgl_tiba']!, _tglTibaMeta),
      );
    } else if (isInserting) {
      context.missing(_tglTibaMeta);
    }
    if (data.containsKey('tgl_berangkat')) {
      context.handle(
        _tglBerangkatMeta,
        tglBerangkat.isAcceptableOrUnknown(
          data['tgl_berangkat']!,
          _tglBerangkatMeta,
        ),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataPersinggahan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataPersinggahan(
      idPersinggahan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_persinggahan'],
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      idLokalPelayaran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_pelayaran'],
      )!,
      lokasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lokasi'],
      )!,
      tglTiba: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tgl_tiba'],
      )!,
      tglBerangkat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tgl_berangkat'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      dihapusPada: $PersinggahanTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
    );
  }

  @override
  $PersinggahanTable createAlias(String alias) {
    return $PersinggahanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdihapusPada =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
}

class DataPersinggahan extends DataClass
    implements Insertable<DataPersinggahan> {
  final String? idPersinggahan;
  final String idLokal;
  final String idLokalPelayaran;
  final String lokasi;
  final String tglTiba;
  final String? tglBerangkat;
  final String? catatan;
  final DateTime? dihapusPada;
  const DataPersinggahan({
    this.idPersinggahan,
    required this.idLokal,
    required this.idLokalPelayaran,
    required this.lokasi,
    required this.tglTiba,
    this.tglBerangkat,
    this.catatan,
    this.dihapusPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || idPersinggahan != null) {
      map['id_persinggahan'] = Variable<String>(idPersinggahan);
    }
    map['id_lokal'] = Variable<String>(idLokal);
    map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran);
    map['lokasi'] = Variable<String>(lokasi);
    map['tgl_tiba'] = Variable<String>(tglTiba);
    if (!nullToAbsent || tglBerangkat != null) {
      map['tgl_berangkat'] = Variable<String>(tglBerangkat);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<String>(
        $PersinggahanTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    return map;
  }

  PersinggahanCompanion toCompanion(bool nullToAbsent) {
    return PersinggahanCompanion(
      idPersinggahan: idPersinggahan == null && nullToAbsent
          ? const Value.absent()
          : Value(idPersinggahan),
      idLokal: Value(idLokal),
      idLokalPelayaran: Value(idLokalPelayaran),
      lokasi: Value(lokasi),
      tglTiba: Value(tglTiba),
      tglBerangkat: tglBerangkat == null && nullToAbsent
          ? const Value.absent()
          : Value(tglBerangkat),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
    );
  }

  factory DataPersinggahan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataPersinggahan(
      idPersinggahan: serializer.fromJson<String?>(json['idPersinggahan']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      idLokalPelayaran: serializer.fromJson<String>(json['idLokalPelayaran']),
      lokasi: serializer.fromJson<String>(json['lokasi']),
      tglTiba: serializer.fromJson<String>(json['tglTiba']),
      tglBerangkat: serializer.fromJson<String?>(json['tglBerangkat']),
      catatan: serializer.fromJson<String?>(json['catatan']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idPersinggahan': serializer.toJson<String?>(idPersinggahan),
      'idLokal': serializer.toJson<String>(idLokal),
      'idLokalPelayaran': serializer.toJson<String>(idLokalPelayaran),
      'lokasi': serializer.toJson<String>(lokasi),
      'tglTiba': serializer.toJson<String>(tglTiba),
      'tglBerangkat': serializer.toJson<String?>(tglBerangkat),
      'catatan': serializer.toJson<String?>(catatan),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
    };
  }

  DataPersinggahan copyWith({
    Value<String?> idPersinggahan = const Value.absent(),
    String? idLokal,
    String? idLokalPelayaran,
    String? lokasi,
    String? tglTiba,
    Value<String?> tglBerangkat = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
    Value<DateTime?> dihapusPada = const Value.absent(),
  }) => DataPersinggahan(
    idPersinggahan: idPersinggahan.present
        ? idPersinggahan.value
        : this.idPersinggahan,
    idLokal: idLokal ?? this.idLokal,
    idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
    lokasi: lokasi ?? this.lokasi,
    tglTiba: tglTiba ?? this.tglTiba,
    tglBerangkat: tglBerangkat.present ? tglBerangkat.value : this.tglBerangkat,
    catatan: catatan.present ? catatan.value : this.catatan,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
  );
  DataPersinggahan copyWithCompanion(PersinggahanCompanion data) {
    return DataPersinggahan(
      idPersinggahan: data.idPersinggahan.present
          ? data.idPersinggahan.value
          : this.idPersinggahan,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      idLokalPelayaran: data.idLokalPelayaran.present
          ? data.idLokalPelayaran.value
          : this.idLokalPelayaran,
      lokasi: data.lokasi.present ? data.lokasi.value : this.lokasi,
      tglTiba: data.tglTiba.present ? data.tglTiba.value : this.tglTiba,
      tglBerangkat: data.tglBerangkat.present
          ? data.tglBerangkat.value
          : this.tglBerangkat,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataPersinggahan(')
          ..write('idPersinggahan: $idPersinggahan, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('lokasi: $lokasi, ')
          ..write('tglTiba: $tglTiba, ')
          ..write('tglBerangkat: $tglBerangkat, ')
          ..write('catatan: $catatan, ')
          ..write('dihapusPada: $dihapusPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idPersinggahan,
    idLokal,
    idLokalPelayaran,
    lokasi,
    tglTiba,
    tglBerangkat,
    catatan,
    dihapusPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataPersinggahan &&
          other.idPersinggahan == this.idPersinggahan &&
          other.idLokal == this.idLokal &&
          other.idLokalPelayaran == this.idLokalPelayaran &&
          other.lokasi == this.lokasi &&
          other.tglTiba == this.tglTiba &&
          other.tglBerangkat == this.tglBerangkat &&
          other.catatan == this.catatan &&
          other.dihapusPada == this.dihapusPada);
}

class PersinggahanCompanion extends UpdateCompanion<DataPersinggahan> {
  final Value<String?> idPersinggahan;
  final Value<String> idLokal;
  final Value<String> idLokalPelayaran;
  final Value<String> lokasi;
  final Value<String> tglTiba;
  final Value<String?> tglBerangkat;
  final Value<String?> catatan;
  final Value<DateTime?> dihapusPada;
  final Value<int> rowid;
  const PersinggahanCompanion({
    this.idPersinggahan = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.idLokalPelayaran = const Value.absent(),
    this.lokasi = const Value.absent(),
    this.tglTiba = const Value.absent(),
    this.tglBerangkat = const Value.absent(),
    this.catatan = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersinggahanCompanion.insert({
    this.idPersinggahan = const Value.absent(),
    required String idLokal,
    required String idLokalPelayaran,
    required String lokasi,
    required String tglTiba,
    this.tglBerangkat = const Value.absent(),
    this.catatan = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       idLokalPelayaran = Value(idLokalPelayaran),
       lokasi = Value(lokasi),
       tglTiba = Value(tglTiba);
  static Insertable<DataPersinggahan> custom({
    Expression<String>? idPersinggahan,
    Expression<String>? idLokal,
    Expression<String>? idLokalPelayaran,
    Expression<String>? lokasi,
    Expression<String>? tglTiba,
    Expression<String>? tglBerangkat,
    Expression<String>? catatan,
    Expression<String>? dihapusPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idPersinggahan != null) 'id_persinggahan': idPersinggahan,
      if (idLokal != null) 'id_lokal': idLokal,
      if (idLokalPelayaran != null) 'id_lokal_pelayaran': idLokalPelayaran,
      if (lokasi != null) 'lokasi': lokasi,
      if (tglTiba != null) 'tgl_tiba': tglTiba,
      if (tglBerangkat != null) 'tgl_berangkat': tglBerangkat,
      if (catatan != null) 'catatan': catatan,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersinggahanCompanion copyWith({
    Value<String?>? idPersinggahan,
    Value<String>? idLokal,
    Value<String>? idLokalPelayaran,
    Value<String>? lokasi,
    Value<String>? tglTiba,
    Value<String?>? tglBerangkat,
    Value<String?>? catatan,
    Value<DateTime?>? dihapusPada,
    Value<int>? rowid,
  }) {
    return PersinggahanCompanion(
      idPersinggahan: idPersinggahan ?? this.idPersinggahan,
      idLokal: idLokal ?? this.idLokal,
      idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
      lokasi: lokasi ?? this.lokasi,
      tglTiba: tglTiba ?? this.tglTiba,
      tglBerangkat: tglBerangkat ?? this.tglBerangkat,
      catatan: catatan ?? this.catatan,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idPersinggahan.present) {
      map['id_persinggahan'] = Variable<String>(idPersinggahan.value);
    }
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (idLokalPelayaran.present) {
      map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran.value);
    }
    if (lokasi.present) {
      map['lokasi'] = Variable<String>(lokasi.value);
    }
    if (tglTiba.present) {
      map['tgl_tiba'] = Variable<String>(tglTiba.value);
    }
    if (tglBerangkat.present) {
      map['tgl_berangkat'] = Variable<String>(tglBerangkat.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<String>(
        $PersinggahanTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersinggahanCompanion(')
          ..write('idPersinggahan: $idPersinggahan, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('lokasi: $lokasi, ')
          ..write('tglTiba: $tglTiba, ')
          ..write('tglBerangkat: $tglBerangkat, ')
          ..write('catatan: $catatan, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JenisIkanTable extends JenisIkan
    with TableInfo<$JenisIkanTable, DataJenisIkan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JenisIkanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idJenisMeta = const VerificationMeta(
    'idJenis',
  );
  @override
  late final GeneratedColumn<String> idJenis = GeneratedColumn<String>(
    'id_jenis',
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
  static const VerificationMeta _namaIkanMeta = const VerificationMeta(
    'namaIkan',
  );
  @override
  late final GeneratedColumn<String> namaIkan = GeneratedColumn<String>(
    'nama_ikan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dihapusPada =
      GeneratedColumn<String>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($JenisIkanTable.$converterdihapusPadan);
  @override
  List<GeneratedColumn> get $columns => [
    idJenis,
    idLokal,
    namaIkan,
    keterangan,
    dihapusPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jenis_ikan';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataJenisIkan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_jenis')) {
      context.handle(
        _idJenisMeta,
        idJenis.isAcceptableOrUnknown(data['id_jenis']!, _idJenisMeta),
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
    if (data.containsKey('nama_ikan')) {
      context.handle(
        _namaIkanMeta,
        namaIkan.isAcceptableOrUnknown(data['nama_ikan']!, _namaIkanMeta),
      );
    } else if (isInserting) {
      context.missing(_namaIkanMeta);
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataJenisIkan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataJenisIkan(
      idJenis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_jenis'],
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      namaIkan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_ikan'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      ),
      dihapusPada: $JenisIkanTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
    );
  }

  @override
  $JenisIkanTable createAlias(String alias) {
    return $JenisIkanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdihapusPada =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
}

class DataJenisIkan extends DataClass implements Insertable<DataJenisIkan> {
  final String? idJenis;
  final String idLokal;
  final String namaIkan;
  final String? keterangan;
  final DateTime? dihapusPada;
  const DataJenisIkan({
    this.idJenis,
    required this.idLokal,
    required this.namaIkan,
    this.keterangan,
    this.dihapusPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || idJenis != null) {
      map['id_jenis'] = Variable<String>(idJenis);
    }
    map['id_lokal'] = Variable<String>(idLokal);
    map['nama_ikan'] = Variable<String>(namaIkan);
    if (!nullToAbsent || keterangan != null) {
      map['keterangan'] = Variable<String>(keterangan);
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<String>(
        $JenisIkanTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    return map;
  }

  JenisIkanCompanion toCompanion(bool nullToAbsent) {
    return JenisIkanCompanion(
      idJenis: idJenis == null && nullToAbsent
          ? const Value.absent()
          : Value(idJenis),
      idLokal: Value(idLokal),
      namaIkan: Value(namaIkan),
      keterangan: keterangan == null && nullToAbsent
          ? const Value.absent()
          : Value(keterangan),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
    );
  }

  factory DataJenisIkan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataJenisIkan(
      idJenis: serializer.fromJson<String?>(json['idJenis']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      namaIkan: serializer.fromJson<String>(json['namaIkan']),
      keterangan: serializer.fromJson<String?>(json['keterangan']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idJenis': serializer.toJson<String?>(idJenis),
      'idLokal': serializer.toJson<String>(idLokal),
      'namaIkan': serializer.toJson<String>(namaIkan),
      'keterangan': serializer.toJson<String?>(keterangan),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
    };
  }

  DataJenisIkan copyWith({
    Value<String?> idJenis = const Value.absent(),
    String? idLokal,
    String? namaIkan,
    Value<String?> keterangan = const Value.absent(),
    Value<DateTime?> dihapusPada = const Value.absent(),
  }) => DataJenisIkan(
    idJenis: idJenis.present ? idJenis.value : this.idJenis,
    idLokal: idLokal ?? this.idLokal,
    namaIkan: namaIkan ?? this.namaIkan,
    keterangan: keterangan.present ? keterangan.value : this.keterangan,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
  );
  DataJenisIkan copyWithCompanion(JenisIkanCompanion data) {
    return DataJenisIkan(
      idJenis: data.idJenis.present ? data.idJenis.value : this.idJenis,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      namaIkan: data.namaIkan.present ? data.namaIkan.value : this.namaIkan,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataJenisIkan(')
          ..write('idJenis: $idJenis, ')
          ..write('idLokal: $idLokal, ')
          ..write('namaIkan: $namaIkan, ')
          ..write('keterangan: $keterangan, ')
          ..write('dihapusPada: $dihapusPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(idJenis, idLokal, namaIkan, keterangan, dihapusPada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataJenisIkan &&
          other.idJenis == this.idJenis &&
          other.idLokal == this.idLokal &&
          other.namaIkan == this.namaIkan &&
          other.keterangan == this.keterangan &&
          other.dihapusPada == this.dihapusPada);
}

class JenisIkanCompanion extends UpdateCompanion<DataJenisIkan> {
  final Value<String?> idJenis;
  final Value<String> idLokal;
  final Value<String> namaIkan;
  final Value<String?> keterangan;
  final Value<DateTime?> dihapusPada;
  final Value<int> rowid;
  const JenisIkanCompanion({
    this.idJenis = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.namaIkan = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JenisIkanCompanion.insert({
    this.idJenis = const Value.absent(),
    required String idLokal,
    required String namaIkan,
    this.keterangan = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       namaIkan = Value(namaIkan);
  static Insertable<DataJenisIkan> custom({
    Expression<String>? idJenis,
    Expression<String>? idLokal,
    Expression<String>? namaIkan,
    Expression<String>? keterangan,
    Expression<String>? dihapusPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idJenis != null) 'id_jenis': idJenis,
      if (idLokal != null) 'id_lokal': idLokal,
      if (namaIkan != null) 'nama_ikan': namaIkan,
      if (keterangan != null) 'keterangan': keterangan,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JenisIkanCompanion copyWith({
    Value<String?>? idJenis,
    Value<String>? idLokal,
    Value<String>? namaIkan,
    Value<String?>? keterangan,
    Value<DateTime?>? dihapusPada,
    Value<int>? rowid,
  }) {
    return JenisIkanCompanion(
      idJenis: idJenis ?? this.idJenis,
      idLokal: idLokal ?? this.idLokal,
      namaIkan: namaIkan ?? this.namaIkan,
      keterangan: keterangan ?? this.keterangan,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idJenis.present) {
      map['id_jenis'] = Variable<String>(idJenis.value);
    }
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (namaIkan.present) {
      map['nama_ikan'] = Variable<String>(namaIkan.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<String>(
        $JenisIkanTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JenisIkanCompanion(')
          ..write('idJenis: $idJenis, ')
          ..write('idLokal: $idLokal, ')
          ..write('namaIkan: $namaIkan, ')
          ..write('keterangan: $keterangan, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TangkapanTable extends Tangkapan
    with TableInfo<$TangkapanTable, DataTangkapan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TangkapanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idTangkapanMeta = const VerificationMeta(
    'idTangkapan',
  );
  @override
  late final GeneratedColumn<String> idTangkapan = GeneratedColumn<String>(
    'id_tangkapan',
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
  static const VerificationMeta _idLokalJenisMeta = const VerificationMeta(
    'idLokalJenis',
  );
  @override
  late final GeneratedColumn<String> idLokalJenis = GeneratedColumn<String>(
    'id_lokal_jenis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lokasiPerairanMeta = const VerificationMeta(
    'lokasiPerairan',
  );
  @override
  late final GeneratedColumn<String> lokasiPerairan = GeneratedColumn<String>(
    'lokasi_perairan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _beratX100Meta = const VerificationMeta(
    'beratX100',
  );
  @override
  late final GeneratedColumn<int> beratX100 = GeneratedColumn<int>(
    'berat_x100',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaIkanMeta = const VerificationMeta(
    'namaIkan',
  );
  @override
  late final GeneratedColumn<String> namaIkan = GeneratedColumn<String>(
    'nama_ikan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dihapusPada =
      GeneratedColumn<String>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TangkapanTable.$converterdihapusPadan);
  @override
  List<GeneratedColumn> get $columns => [
    idTangkapan,
    idLokal,
    idLokalPelayaran,
    idLokalJenis,
    tanggal,
    lokasiPerairan,
    beratX100,
    namaIkan,
    dihapusPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tangkapan';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataTangkapan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_tangkapan')) {
      context.handle(
        _idTangkapanMeta,
        idTangkapan.isAcceptableOrUnknown(
          data['id_tangkapan']!,
          _idTangkapanMeta,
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
    if (data.containsKey('id_lokal_jenis')) {
      context.handle(
        _idLokalJenisMeta,
        idLokalJenis.isAcceptableOrUnknown(
          data['id_lokal_jenis']!,
          _idLokalJenisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idLokalJenisMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('lokasi_perairan')) {
      context.handle(
        _lokasiPerairanMeta,
        lokasiPerairan.isAcceptableOrUnknown(
          data['lokasi_perairan']!,
          _lokasiPerairanMeta,
        ),
      );
    }
    if (data.containsKey('berat_x100')) {
      context.handle(
        _beratX100Meta,
        beratX100.isAcceptableOrUnknown(data['berat_x100']!, _beratX100Meta),
      );
    } else if (isInserting) {
      context.missing(_beratX100Meta);
    }
    if (data.containsKey('nama_ikan')) {
      context.handle(
        _namaIkanMeta,
        namaIkan.isAcceptableOrUnknown(data['nama_ikan']!, _namaIkanMeta),
      );
    } else if (isInserting) {
      context.missing(_namaIkanMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataTangkapan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataTangkapan(
      idTangkapan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_tangkapan'],
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      idLokalPelayaran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_pelayaran'],
      )!,
      idLokalJenis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_jenis'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal'],
      )!,
      lokasiPerairan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lokasi_perairan'],
      ),
      beratX100: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}berat_x100'],
      )!,
      namaIkan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_ikan'],
      )!,
      dihapusPada: $TangkapanTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
    );
  }

  @override
  $TangkapanTable createAlias(String alias) {
    return $TangkapanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdihapusPada =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
}

class DataTangkapan extends DataClass implements Insertable<DataTangkapan> {
  final String? idTangkapan;
  final String idLokal;
  final String idLokalPelayaran;
  final String idLokalJenis;
  final String tanggal;
  final String? lokasiPerairan;
  final int beratX100;
  final String namaIkan;
  final DateTime? dihapusPada;
  const DataTangkapan({
    this.idTangkapan,
    required this.idLokal,
    required this.idLokalPelayaran,
    required this.idLokalJenis,
    required this.tanggal,
    this.lokasiPerairan,
    required this.beratX100,
    required this.namaIkan,
    this.dihapusPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || idTangkapan != null) {
      map['id_tangkapan'] = Variable<String>(idTangkapan);
    }
    map['id_lokal'] = Variable<String>(idLokal);
    map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran);
    map['id_lokal_jenis'] = Variable<String>(idLokalJenis);
    map['tanggal'] = Variable<String>(tanggal);
    if (!nullToAbsent || lokasiPerairan != null) {
      map['lokasi_perairan'] = Variable<String>(lokasiPerairan);
    }
    map['berat_x100'] = Variable<int>(beratX100);
    map['nama_ikan'] = Variable<String>(namaIkan);
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<String>(
        $TangkapanTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    return map;
  }

  TangkapanCompanion toCompanion(bool nullToAbsent) {
    return TangkapanCompanion(
      idTangkapan: idTangkapan == null && nullToAbsent
          ? const Value.absent()
          : Value(idTangkapan),
      idLokal: Value(idLokal),
      idLokalPelayaran: Value(idLokalPelayaran),
      idLokalJenis: Value(idLokalJenis),
      tanggal: Value(tanggal),
      lokasiPerairan: lokasiPerairan == null && nullToAbsent
          ? const Value.absent()
          : Value(lokasiPerairan),
      beratX100: Value(beratX100),
      namaIkan: Value(namaIkan),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
    );
  }

  factory DataTangkapan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataTangkapan(
      idTangkapan: serializer.fromJson<String?>(json['idTangkapan']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      idLokalPelayaran: serializer.fromJson<String>(json['idLokalPelayaran']),
      idLokalJenis: serializer.fromJson<String>(json['idLokalJenis']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      lokasiPerairan: serializer.fromJson<String?>(json['lokasiPerairan']),
      beratX100: serializer.fromJson<int>(json['beratX100']),
      namaIkan: serializer.fromJson<String>(json['namaIkan']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idTangkapan': serializer.toJson<String?>(idTangkapan),
      'idLokal': serializer.toJson<String>(idLokal),
      'idLokalPelayaran': serializer.toJson<String>(idLokalPelayaran),
      'idLokalJenis': serializer.toJson<String>(idLokalJenis),
      'tanggal': serializer.toJson<String>(tanggal),
      'lokasiPerairan': serializer.toJson<String?>(lokasiPerairan),
      'beratX100': serializer.toJson<int>(beratX100),
      'namaIkan': serializer.toJson<String>(namaIkan),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
    };
  }

  DataTangkapan copyWith({
    Value<String?> idTangkapan = const Value.absent(),
    String? idLokal,
    String? idLokalPelayaran,
    String? idLokalJenis,
    String? tanggal,
    Value<String?> lokasiPerairan = const Value.absent(),
    int? beratX100,
    String? namaIkan,
    Value<DateTime?> dihapusPada = const Value.absent(),
  }) => DataTangkapan(
    idTangkapan: idTangkapan.present ? idTangkapan.value : this.idTangkapan,
    idLokal: idLokal ?? this.idLokal,
    idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
    idLokalJenis: idLokalJenis ?? this.idLokalJenis,
    tanggal: tanggal ?? this.tanggal,
    lokasiPerairan: lokasiPerairan.present
        ? lokasiPerairan.value
        : this.lokasiPerairan,
    beratX100: beratX100 ?? this.beratX100,
    namaIkan: namaIkan ?? this.namaIkan,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
  );
  DataTangkapan copyWithCompanion(TangkapanCompanion data) {
    return DataTangkapan(
      idTangkapan: data.idTangkapan.present
          ? data.idTangkapan.value
          : this.idTangkapan,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      idLokalPelayaran: data.idLokalPelayaran.present
          ? data.idLokalPelayaran.value
          : this.idLokalPelayaran,
      idLokalJenis: data.idLokalJenis.present
          ? data.idLokalJenis.value
          : this.idLokalJenis,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      lokasiPerairan: data.lokasiPerairan.present
          ? data.lokasiPerairan.value
          : this.lokasiPerairan,
      beratX100: data.beratX100.present ? data.beratX100.value : this.beratX100,
      namaIkan: data.namaIkan.present ? data.namaIkan.value : this.namaIkan,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataTangkapan(')
          ..write('idTangkapan: $idTangkapan, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('idLokalJenis: $idLokalJenis, ')
          ..write('tanggal: $tanggal, ')
          ..write('lokasiPerairan: $lokasiPerairan, ')
          ..write('beratX100: $beratX100, ')
          ..write('namaIkan: $namaIkan, ')
          ..write('dihapusPada: $dihapusPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idTangkapan,
    idLokal,
    idLokalPelayaran,
    idLokalJenis,
    tanggal,
    lokasiPerairan,
    beratX100,
    namaIkan,
    dihapusPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataTangkapan &&
          other.idTangkapan == this.idTangkapan &&
          other.idLokal == this.idLokal &&
          other.idLokalPelayaran == this.idLokalPelayaran &&
          other.idLokalJenis == this.idLokalJenis &&
          other.tanggal == this.tanggal &&
          other.lokasiPerairan == this.lokasiPerairan &&
          other.beratX100 == this.beratX100 &&
          other.namaIkan == this.namaIkan &&
          other.dihapusPada == this.dihapusPada);
}

class TangkapanCompanion extends UpdateCompanion<DataTangkapan> {
  final Value<String?> idTangkapan;
  final Value<String> idLokal;
  final Value<String> idLokalPelayaran;
  final Value<String> idLokalJenis;
  final Value<String> tanggal;
  final Value<String?> lokasiPerairan;
  final Value<int> beratX100;
  final Value<String> namaIkan;
  final Value<DateTime?> dihapusPada;
  final Value<int> rowid;
  const TangkapanCompanion({
    this.idTangkapan = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.idLokalPelayaran = const Value.absent(),
    this.idLokalJenis = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.lokasiPerairan = const Value.absent(),
    this.beratX100 = const Value.absent(),
    this.namaIkan = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TangkapanCompanion.insert({
    this.idTangkapan = const Value.absent(),
    required String idLokal,
    required String idLokalPelayaran,
    required String idLokalJenis,
    required String tanggal,
    this.lokasiPerairan = const Value.absent(),
    required int beratX100,
    required String namaIkan,
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       idLokalPelayaran = Value(idLokalPelayaran),
       idLokalJenis = Value(idLokalJenis),
       tanggal = Value(tanggal),
       beratX100 = Value(beratX100),
       namaIkan = Value(namaIkan);
  static Insertable<DataTangkapan> custom({
    Expression<String>? idTangkapan,
    Expression<String>? idLokal,
    Expression<String>? idLokalPelayaran,
    Expression<String>? idLokalJenis,
    Expression<String>? tanggal,
    Expression<String>? lokasiPerairan,
    Expression<int>? beratX100,
    Expression<String>? namaIkan,
    Expression<String>? dihapusPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idTangkapan != null) 'id_tangkapan': idTangkapan,
      if (idLokal != null) 'id_lokal': idLokal,
      if (idLokalPelayaran != null) 'id_lokal_pelayaran': idLokalPelayaran,
      if (idLokalJenis != null) 'id_lokal_jenis': idLokalJenis,
      if (tanggal != null) 'tanggal': tanggal,
      if (lokasiPerairan != null) 'lokasi_perairan': lokasiPerairan,
      if (beratX100 != null) 'berat_x100': beratX100,
      if (namaIkan != null) 'nama_ikan': namaIkan,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TangkapanCompanion copyWith({
    Value<String?>? idTangkapan,
    Value<String>? idLokal,
    Value<String>? idLokalPelayaran,
    Value<String>? idLokalJenis,
    Value<String>? tanggal,
    Value<String?>? lokasiPerairan,
    Value<int>? beratX100,
    Value<String>? namaIkan,
    Value<DateTime?>? dihapusPada,
    Value<int>? rowid,
  }) {
    return TangkapanCompanion(
      idTangkapan: idTangkapan ?? this.idTangkapan,
      idLokal: idLokal ?? this.idLokal,
      idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
      idLokalJenis: idLokalJenis ?? this.idLokalJenis,
      tanggal: tanggal ?? this.tanggal,
      lokasiPerairan: lokasiPerairan ?? this.lokasiPerairan,
      beratX100: beratX100 ?? this.beratX100,
      namaIkan: namaIkan ?? this.namaIkan,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idTangkapan.present) {
      map['id_tangkapan'] = Variable<String>(idTangkapan.value);
    }
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (idLokalPelayaran.present) {
      map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran.value);
    }
    if (idLokalJenis.present) {
      map['id_lokal_jenis'] = Variable<String>(idLokalJenis.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<String>(tanggal.value);
    }
    if (lokasiPerairan.present) {
      map['lokasi_perairan'] = Variable<String>(lokasiPerairan.value);
    }
    if (beratX100.present) {
      map['berat_x100'] = Variable<int>(beratX100.value);
    }
    if (namaIkan.present) {
      map['nama_ikan'] = Variable<String>(namaIkan.value);
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<String>(
        $TangkapanTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TangkapanCompanion(')
          ..write('idTangkapan: $idTangkapan, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('idLokalJenis: $idLokalJenis, ')
          ..write('tanggal: $tanggal, ')
          ..write('lokasiPerairan: $lokasiPerairan, ')
          ..write('beratX100: $beratX100, ')
          ..write('namaIkan: $namaIkan, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PenjualanTable extends Penjualan
    with TableInfo<$PenjualanTable, DataPenjualan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PenjualanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idPenjualanMeta = const VerificationMeta(
    'idPenjualan',
  );
  @override
  late final GeneratedColumn<String> idPenjualan = GeneratedColumn<String>(
    'id_penjualan',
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
  static const VerificationMeta _idLokalJenisMeta = const VerificationMeta(
    'idLokalJenis',
  );
  @override
  late final GeneratedColumn<String> idLokalJenis = GeneratedColumn<String>(
    'id_lokal_jenis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idLokalPersinggahanMeta =
      const VerificationMeta('idLokalPersinggahan');
  @override
  late final GeneratedColumn<String> idLokalPersinggahan =
      GeneratedColumn<String>(
        'id_lokal_persinggahan',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lokasiMeta = const VerificationMeta('lokasi');
  @override
  late final GeneratedColumn<String> lokasi = GeneratedColumn<String>(
    'lokasi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahX100Meta = const VerificationMeta(
    'jumlahX100',
  );
  @override
  late final GeneratedColumn<int> jumlahX100 = GeneratedColumn<int>(
    'jumlah_x100',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaPerKgMeta = const VerificationMeta(
    'hargaPerKg',
  );
  @override
  late final GeneratedColumn<int> hargaPerKg = GeneratedColumn<int>(
    'harga_per_kg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pembeliMeta = const VerificationMeta(
    'pembeli',
  );
  @override
  late final GeneratedColumn<String> pembeli = GeneratedColumn<String>(
    'pembeli',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaIkanMeta = const VerificationMeta(
    'namaIkan',
  );
  @override
  late final GeneratedColumn<String> namaIkan = GeneratedColumn<String>(
    'nama_ikan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalHargaMeta = const VerificationMeta(
    'totalHarga',
  );
  @override
  late final GeneratedColumn<int> totalHarga = GeneratedColumn<int>(
    'total_harga',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dihapusPada =
      GeneratedColumn<String>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PenjualanTable.$converterdihapusPadan);
  @override
  List<GeneratedColumn> get $columns => [
    idPenjualan,
    idLokal,
    idLokalPelayaran,
    idLokalJenis,
    idLokalPersinggahan,
    tanggal,
    lokasi,
    jumlahX100,
    hargaPerKg,
    pembeli,
    namaIkan,
    totalHarga,
    dihapusPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'penjualan';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataPenjualan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_penjualan')) {
      context.handle(
        _idPenjualanMeta,
        idPenjualan.isAcceptableOrUnknown(
          data['id_penjualan']!,
          _idPenjualanMeta,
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
    if (data.containsKey('id_lokal_jenis')) {
      context.handle(
        _idLokalJenisMeta,
        idLokalJenis.isAcceptableOrUnknown(
          data['id_lokal_jenis']!,
          _idLokalJenisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idLokalJenisMeta);
    }
    if (data.containsKey('id_lokal_persinggahan')) {
      context.handle(
        _idLokalPersinggahanMeta,
        idLokalPersinggahan.isAcceptableOrUnknown(
          data['id_lokal_persinggahan']!,
          _idLokalPersinggahanMeta,
        ),
      );
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('lokasi')) {
      context.handle(
        _lokasiMeta,
        lokasi.isAcceptableOrUnknown(data['lokasi']!, _lokasiMeta),
      );
    } else if (isInserting) {
      context.missing(_lokasiMeta);
    }
    if (data.containsKey('jumlah_x100')) {
      context.handle(
        _jumlahX100Meta,
        jumlahX100.isAcceptableOrUnknown(data['jumlah_x100']!, _jumlahX100Meta),
      );
    } else if (isInserting) {
      context.missing(_jumlahX100Meta);
    }
    if (data.containsKey('harga_per_kg')) {
      context.handle(
        _hargaPerKgMeta,
        hargaPerKg.isAcceptableOrUnknown(
          data['harga_per_kg']!,
          _hargaPerKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hargaPerKgMeta);
    }
    if (data.containsKey('pembeli')) {
      context.handle(
        _pembeliMeta,
        pembeli.isAcceptableOrUnknown(data['pembeli']!, _pembeliMeta),
      );
    }
    if (data.containsKey('nama_ikan')) {
      context.handle(
        _namaIkanMeta,
        namaIkan.isAcceptableOrUnknown(data['nama_ikan']!, _namaIkanMeta),
      );
    } else if (isInserting) {
      context.missing(_namaIkanMeta);
    }
    if (data.containsKey('total_harga')) {
      context.handle(
        _totalHargaMeta,
        totalHarga.isAcceptableOrUnknown(data['total_harga']!, _totalHargaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataPenjualan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataPenjualan(
      idPenjualan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_penjualan'],
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      idLokalPelayaran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_pelayaran'],
      )!,
      idLokalJenis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_jenis'],
      )!,
      idLokalPersinggahan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_persinggahan'],
      ),
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal'],
      )!,
      lokasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lokasi'],
      )!,
      jumlahX100: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah_x100'],
      )!,
      hargaPerKg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_per_kg'],
      )!,
      pembeli: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pembeli'],
      ),
      namaIkan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_ikan'],
      )!,
      totalHarga: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_harga'],
      ),
      dihapusPada: $PenjualanTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
    );
  }

  @override
  $PenjualanTable createAlias(String alias) {
    return $PenjualanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdihapusPada =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
}

class DataPenjualan extends DataClass implements Insertable<DataPenjualan> {
  final String? idPenjualan;
  final String idLokal;
  final String idLokalPelayaran;
  final String idLokalJenis;
  final String? idLokalPersinggahan;
  final String tanggal;
  final String lokasi;
  final int jumlahX100;
  final int hargaPerKg;
  final String? pembeli;
  final String namaIkan;
  final int? totalHarga;
  final DateTime? dihapusPada;
  const DataPenjualan({
    this.idPenjualan,
    required this.idLokal,
    required this.idLokalPelayaran,
    required this.idLokalJenis,
    this.idLokalPersinggahan,
    required this.tanggal,
    required this.lokasi,
    required this.jumlahX100,
    required this.hargaPerKg,
    this.pembeli,
    required this.namaIkan,
    this.totalHarga,
    this.dihapusPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || idPenjualan != null) {
      map['id_penjualan'] = Variable<String>(idPenjualan);
    }
    map['id_lokal'] = Variable<String>(idLokal);
    map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran);
    map['id_lokal_jenis'] = Variable<String>(idLokalJenis);
    if (!nullToAbsent || idLokalPersinggahan != null) {
      map['id_lokal_persinggahan'] = Variable<String>(idLokalPersinggahan);
    }
    map['tanggal'] = Variable<String>(tanggal);
    map['lokasi'] = Variable<String>(lokasi);
    map['jumlah_x100'] = Variable<int>(jumlahX100);
    map['harga_per_kg'] = Variable<int>(hargaPerKg);
    if (!nullToAbsent || pembeli != null) {
      map['pembeli'] = Variable<String>(pembeli);
    }
    map['nama_ikan'] = Variable<String>(namaIkan);
    if (!nullToAbsent || totalHarga != null) {
      map['total_harga'] = Variable<int>(totalHarga);
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<String>(
        $PenjualanTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    return map;
  }

  PenjualanCompanion toCompanion(bool nullToAbsent) {
    return PenjualanCompanion(
      idPenjualan: idPenjualan == null && nullToAbsent
          ? const Value.absent()
          : Value(idPenjualan),
      idLokal: Value(idLokal),
      idLokalPelayaran: Value(idLokalPelayaran),
      idLokalJenis: Value(idLokalJenis),
      idLokalPersinggahan: idLokalPersinggahan == null && nullToAbsent
          ? const Value.absent()
          : Value(idLokalPersinggahan),
      tanggal: Value(tanggal),
      lokasi: Value(lokasi),
      jumlahX100: Value(jumlahX100),
      hargaPerKg: Value(hargaPerKg),
      pembeli: pembeli == null && nullToAbsent
          ? const Value.absent()
          : Value(pembeli),
      namaIkan: Value(namaIkan),
      totalHarga: totalHarga == null && nullToAbsent
          ? const Value.absent()
          : Value(totalHarga),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
    );
  }

  factory DataPenjualan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataPenjualan(
      idPenjualan: serializer.fromJson<String?>(json['idPenjualan']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      idLokalPelayaran: serializer.fromJson<String>(json['idLokalPelayaran']),
      idLokalJenis: serializer.fromJson<String>(json['idLokalJenis']),
      idLokalPersinggahan: serializer.fromJson<String?>(
        json['idLokalPersinggahan'],
      ),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      lokasi: serializer.fromJson<String>(json['lokasi']),
      jumlahX100: serializer.fromJson<int>(json['jumlahX100']),
      hargaPerKg: serializer.fromJson<int>(json['hargaPerKg']),
      pembeli: serializer.fromJson<String?>(json['pembeli']),
      namaIkan: serializer.fromJson<String>(json['namaIkan']),
      totalHarga: serializer.fromJson<int?>(json['totalHarga']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idPenjualan': serializer.toJson<String?>(idPenjualan),
      'idLokal': serializer.toJson<String>(idLokal),
      'idLokalPelayaran': serializer.toJson<String>(idLokalPelayaran),
      'idLokalJenis': serializer.toJson<String>(idLokalJenis),
      'idLokalPersinggahan': serializer.toJson<String?>(idLokalPersinggahan),
      'tanggal': serializer.toJson<String>(tanggal),
      'lokasi': serializer.toJson<String>(lokasi),
      'jumlahX100': serializer.toJson<int>(jumlahX100),
      'hargaPerKg': serializer.toJson<int>(hargaPerKg),
      'pembeli': serializer.toJson<String?>(pembeli),
      'namaIkan': serializer.toJson<String>(namaIkan),
      'totalHarga': serializer.toJson<int?>(totalHarga),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
    };
  }

  DataPenjualan copyWith({
    Value<String?> idPenjualan = const Value.absent(),
    String? idLokal,
    String? idLokalPelayaran,
    String? idLokalJenis,
    Value<String?> idLokalPersinggahan = const Value.absent(),
    String? tanggal,
    String? lokasi,
    int? jumlahX100,
    int? hargaPerKg,
    Value<String?> pembeli = const Value.absent(),
    String? namaIkan,
    Value<int?> totalHarga = const Value.absent(),
    Value<DateTime?> dihapusPada = const Value.absent(),
  }) => DataPenjualan(
    idPenjualan: idPenjualan.present ? idPenjualan.value : this.idPenjualan,
    idLokal: idLokal ?? this.idLokal,
    idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
    idLokalJenis: idLokalJenis ?? this.idLokalJenis,
    idLokalPersinggahan: idLokalPersinggahan.present
        ? idLokalPersinggahan.value
        : this.idLokalPersinggahan,
    tanggal: tanggal ?? this.tanggal,
    lokasi: lokasi ?? this.lokasi,
    jumlahX100: jumlahX100 ?? this.jumlahX100,
    hargaPerKg: hargaPerKg ?? this.hargaPerKg,
    pembeli: pembeli.present ? pembeli.value : this.pembeli,
    namaIkan: namaIkan ?? this.namaIkan,
    totalHarga: totalHarga.present ? totalHarga.value : this.totalHarga,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
  );
  DataPenjualan copyWithCompanion(PenjualanCompanion data) {
    return DataPenjualan(
      idPenjualan: data.idPenjualan.present
          ? data.idPenjualan.value
          : this.idPenjualan,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      idLokalPelayaran: data.idLokalPelayaran.present
          ? data.idLokalPelayaran.value
          : this.idLokalPelayaran,
      idLokalJenis: data.idLokalJenis.present
          ? data.idLokalJenis.value
          : this.idLokalJenis,
      idLokalPersinggahan: data.idLokalPersinggahan.present
          ? data.idLokalPersinggahan.value
          : this.idLokalPersinggahan,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      lokasi: data.lokasi.present ? data.lokasi.value : this.lokasi,
      jumlahX100: data.jumlahX100.present
          ? data.jumlahX100.value
          : this.jumlahX100,
      hargaPerKg: data.hargaPerKg.present
          ? data.hargaPerKg.value
          : this.hargaPerKg,
      pembeli: data.pembeli.present ? data.pembeli.value : this.pembeli,
      namaIkan: data.namaIkan.present ? data.namaIkan.value : this.namaIkan,
      totalHarga: data.totalHarga.present
          ? data.totalHarga.value
          : this.totalHarga,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataPenjualan(')
          ..write('idPenjualan: $idPenjualan, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('idLokalJenis: $idLokalJenis, ')
          ..write('idLokalPersinggahan: $idLokalPersinggahan, ')
          ..write('tanggal: $tanggal, ')
          ..write('lokasi: $lokasi, ')
          ..write('jumlahX100: $jumlahX100, ')
          ..write('hargaPerKg: $hargaPerKg, ')
          ..write('pembeli: $pembeli, ')
          ..write('namaIkan: $namaIkan, ')
          ..write('totalHarga: $totalHarga, ')
          ..write('dihapusPada: $dihapusPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idPenjualan,
    idLokal,
    idLokalPelayaran,
    idLokalJenis,
    idLokalPersinggahan,
    tanggal,
    lokasi,
    jumlahX100,
    hargaPerKg,
    pembeli,
    namaIkan,
    totalHarga,
    dihapusPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataPenjualan &&
          other.idPenjualan == this.idPenjualan &&
          other.idLokal == this.idLokal &&
          other.idLokalPelayaran == this.idLokalPelayaran &&
          other.idLokalJenis == this.idLokalJenis &&
          other.idLokalPersinggahan == this.idLokalPersinggahan &&
          other.tanggal == this.tanggal &&
          other.lokasi == this.lokasi &&
          other.jumlahX100 == this.jumlahX100 &&
          other.hargaPerKg == this.hargaPerKg &&
          other.pembeli == this.pembeli &&
          other.namaIkan == this.namaIkan &&
          other.totalHarga == this.totalHarga &&
          other.dihapusPada == this.dihapusPada);
}

class PenjualanCompanion extends UpdateCompanion<DataPenjualan> {
  final Value<String?> idPenjualan;
  final Value<String> idLokal;
  final Value<String> idLokalPelayaran;
  final Value<String> idLokalJenis;
  final Value<String?> idLokalPersinggahan;
  final Value<String> tanggal;
  final Value<String> lokasi;
  final Value<int> jumlahX100;
  final Value<int> hargaPerKg;
  final Value<String?> pembeli;
  final Value<String> namaIkan;
  final Value<int?> totalHarga;
  final Value<DateTime?> dihapusPada;
  final Value<int> rowid;
  const PenjualanCompanion({
    this.idPenjualan = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.idLokalPelayaran = const Value.absent(),
    this.idLokalJenis = const Value.absent(),
    this.idLokalPersinggahan = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.lokasi = const Value.absent(),
    this.jumlahX100 = const Value.absent(),
    this.hargaPerKg = const Value.absent(),
    this.pembeli = const Value.absent(),
    this.namaIkan = const Value.absent(),
    this.totalHarga = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PenjualanCompanion.insert({
    this.idPenjualan = const Value.absent(),
    required String idLokal,
    required String idLokalPelayaran,
    required String idLokalJenis,
    this.idLokalPersinggahan = const Value.absent(),
    required String tanggal,
    required String lokasi,
    required int jumlahX100,
    required int hargaPerKg,
    this.pembeli = const Value.absent(),
    required String namaIkan,
    this.totalHarga = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       idLokalPelayaran = Value(idLokalPelayaran),
       idLokalJenis = Value(idLokalJenis),
       tanggal = Value(tanggal),
       lokasi = Value(lokasi),
       jumlahX100 = Value(jumlahX100),
       hargaPerKg = Value(hargaPerKg),
       namaIkan = Value(namaIkan);
  static Insertable<DataPenjualan> custom({
    Expression<String>? idPenjualan,
    Expression<String>? idLokal,
    Expression<String>? idLokalPelayaran,
    Expression<String>? idLokalJenis,
    Expression<String>? idLokalPersinggahan,
    Expression<String>? tanggal,
    Expression<String>? lokasi,
    Expression<int>? jumlahX100,
    Expression<int>? hargaPerKg,
    Expression<String>? pembeli,
    Expression<String>? namaIkan,
    Expression<int>? totalHarga,
    Expression<String>? dihapusPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idPenjualan != null) 'id_penjualan': idPenjualan,
      if (idLokal != null) 'id_lokal': idLokal,
      if (idLokalPelayaran != null) 'id_lokal_pelayaran': idLokalPelayaran,
      if (idLokalJenis != null) 'id_lokal_jenis': idLokalJenis,
      if (idLokalPersinggahan != null)
        'id_lokal_persinggahan': idLokalPersinggahan,
      if (tanggal != null) 'tanggal': tanggal,
      if (lokasi != null) 'lokasi': lokasi,
      if (jumlahX100 != null) 'jumlah_x100': jumlahX100,
      if (hargaPerKg != null) 'harga_per_kg': hargaPerKg,
      if (pembeli != null) 'pembeli': pembeli,
      if (namaIkan != null) 'nama_ikan': namaIkan,
      if (totalHarga != null) 'total_harga': totalHarga,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PenjualanCompanion copyWith({
    Value<String?>? idPenjualan,
    Value<String>? idLokal,
    Value<String>? idLokalPelayaran,
    Value<String>? idLokalJenis,
    Value<String?>? idLokalPersinggahan,
    Value<String>? tanggal,
    Value<String>? lokasi,
    Value<int>? jumlahX100,
    Value<int>? hargaPerKg,
    Value<String?>? pembeli,
    Value<String>? namaIkan,
    Value<int?>? totalHarga,
    Value<DateTime?>? dihapusPada,
    Value<int>? rowid,
  }) {
    return PenjualanCompanion(
      idPenjualan: idPenjualan ?? this.idPenjualan,
      idLokal: idLokal ?? this.idLokal,
      idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
      idLokalJenis: idLokalJenis ?? this.idLokalJenis,
      idLokalPersinggahan: idLokalPersinggahan ?? this.idLokalPersinggahan,
      tanggal: tanggal ?? this.tanggal,
      lokasi: lokasi ?? this.lokasi,
      jumlahX100: jumlahX100 ?? this.jumlahX100,
      hargaPerKg: hargaPerKg ?? this.hargaPerKg,
      pembeli: pembeli ?? this.pembeli,
      namaIkan: namaIkan ?? this.namaIkan,
      totalHarga: totalHarga ?? this.totalHarga,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idPenjualan.present) {
      map['id_penjualan'] = Variable<String>(idPenjualan.value);
    }
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (idLokalPelayaran.present) {
      map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran.value);
    }
    if (idLokalJenis.present) {
      map['id_lokal_jenis'] = Variable<String>(idLokalJenis.value);
    }
    if (idLokalPersinggahan.present) {
      map['id_lokal_persinggahan'] = Variable<String>(
        idLokalPersinggahan.value,
      );
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<String>(tanggal.value);
    }
    if (lokasi.present) {
      map['lokasi'] = Variable<String>(lokasi.value);
    }
    if (jumlahX100.present) {
      map['jumlah_x100'] = Variable<int>(jumlahX100.value);
    }
    if (hargaPerKg.present) {
      map['harga_per_kg'] = Variable<int>(hargaPerKg.value);
    }
    if (pembeli.present) {
      map['pembeli'] = Variable<String>(pembeli.value);
    }
    if (namaIkan.present) {
      map['nama_ikan'] = Variable<String>(namaIkan.value);
    }
    if (totalHarga.present) {
      map['total_harga'] = Variable<int>(totalHarga.value);
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<String>(
        $PenjualanTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PenjualanCompanion(')
          ..write('idPenjualan: $idPenjualan, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('idLokalJenis: $idLokalJenis, ')
          ..write('idLokalPersinggahan: $idLokalPersinggahan, ')
          ..write('tanggal: $tanggal, ')
          ..write('lokasi: $lokasi, ')
          ..write('jumlahX100: $jumlahX100, ')
          ..write('hargaPerKg: $hargaPerKg, ')
          ..write('pembeli: $pembeli, ')
          ..write('namaIkan: $namaIkan, ')
          ..write('totalHarga: $totalHarga, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PerbekalanTable extends Perbekalan
    with TableInfo<$PerbekalanTable, DataPerbekalan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerbekalanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idPerbekalanMeta = const VerificationMeta(
    'idPerbekalan',
  );
  @override
  late final GeneratedColumn<String> idPerbekalan = GeneratedColumn<String>(
    'id_perbekalan',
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
  static const VerificationMeta _namaItemMeta = const VerificationMeta(
    'namaItem',
  );
  @override
  late final GeneratedColumn<String> namaItem = GeneratedColumn<String>(
    'nama_item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategoriMeta = const VerificationMeta(
    'kategori',
  );
  @override
  late final GeneratedColumn<String> kategori = GeneratedColumn<String>(
    'kategori',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _satuanMeta = const VerificationMeta('satuan');
  @override
  late final GeneratedColumn<String> satuan = GeneratedColumn<String>(
    'satuan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stokMinimumX100Meta = const VerificationMeta(
    'stokMinimumX100',
  );
  @override
  late final GeneratedColumn<int> stokMinimumX100 = GeneratedColumn<int>(
    'stok_minimum_x100',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stokX100Meta = const VerificationMeta(
    'stokX100',
  );
  @override
  late final GeneratedColumn<int> stokX100 = GeneratedColumn<int>(
    'stok_x100',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catatanPenyesuaianMeta =
      const VerificationMeta('catatanPenyesuaian');
  @override
  late final GeneratedColumn<String> catatanPenyesuaian =
      GeneratedColumn<String>(
        'catatan_penyesuaian',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _diubahOlehMeta = const VerificationMeta(
    'diubahOleh',
  );
  @override
  late final GeneratedColumn<String> diubahOleh = GeneratedColumn<String>(
    'diubah_oleh',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> diubahPada =
      GeneratedColumn<String>(
        'diubah_pada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PerbekalanTable.$converterdiubahPadan);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dihapusPada =
      GeneratedColumn<String>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PerbekalanTable.$converterdihapusPadan);
  @override
  List<GeneratedColumn> get $columns => [
    idPerbekalan,
    idLokal,
    namaItem,
    kategori,
    satuan,
    stokMinimumX100,
    stokX100,
    catatanPenyesuaian,
    diubahOleh,
    diubahPada,
    dihapusPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perbekalan';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataPerbekalan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_perbekalan')) {
      context.handle(
        _idPerbekalanMeta,
        idPerbekalan.isAcceptableOrUnknown(
          data['id_perbekalan']!,
          _idPerbekalanMeta,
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
    if (data.containsKey('nama_item')) {
      context.handle(
        _namaItemMeta,
        namaItem.isAcceptableOrUnknown(data['nama_item']!, _namaItemMeta),
      );
    } else if (isInserting) {
      context.missing(_namaItemMeta);
    }
    if (data.containsKey('kategori')) {
      context.handle(
        _kategoriMeta,
        kategori.isAcceptableOrUnknown(data['kategori']!, _kategoriMeta),
      );
    } else if (isInserting) {
      context.missing(_kategoriMeta);
    }
    if (data.containsKey('satuan')) {
      context.handle(
        _satuanMeta,
        satuan.isAcceptableOrUnknown(data['satuan']!, _satuanMeta),
      );
    } else if (isInserting) {
      context.missing(_satuanMeta);
    }
    if (data.containsKey('stok_minimum_x100')) {
      context.handle(
        _stokMinimumX100Meta,
        stokMinimumX100.isAcceptableOrUnknown(
          data['stok_minimum_x100']!,
          _stokMinimumX100Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stokMinimumX100Meta);
    }
    if (data.containsKey('stok_x100')) {
      context.handle(
        _stokX100Meta,
        stokX100.isAcceptableOrUnknown(data['stok_x100']!, _stokX100Meta),
      );
    } else if (isInserting) {
      context.missing(_stokX100Meta);
    }
    if (data.containsKey('catatan_penyesuaian')) {
      context.handle(
        _catatanPenyesuaianMeta,
        catatanPenyesuaian.isAcceptableOrUnknown(
          data['catatan_penyesuaian']!,
          _catatanPenyesuaianMeta,
        ),
      );
    }
    if (data.containsKey('diubah_oleh')) {
      context.handle(
        _diubahOlehMeta,
        diubahOleh.isAcceptableOrUnknown(data['diubah_oleh']!, _diubahOlehMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataPerbekalan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataPerbekalan(
      idPerbekalan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_perbekalan'],
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      namaItem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_item'],
      )!,
      kategori: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori'],
      )!,
      satuan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}satuan'],
      )!,
      stokMinimumX100: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stok_minimum_x100'],
      )!,
      stokX100: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stok_x100'],
      )!,
      catatanPenyesuaian: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan_penyesuaian'],
      ),
      diubahOleh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diubah_oleh'],
      ),
      diubahPada: $PerbekalanTable.$converterdiubahPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}diubah_pada'],
        ),
      ),
      dihapusPada: $PerbekalanTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
    );
  }

  @override
  $PerbekalanTable createAlias(String alias) {
    return $PerbekalanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdiubahPada =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterdiubahPadan =
      NullAwareTypeConverter.wrap($converterdiubahPada);
  static TypeConverter<DateTime, String> $converterdihapusPada =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
}

class DataPerbekalan extends DataClass implements Insertable<DataPerbekalan> {
  final String? idPerbekalan;
  final String idLokal;
  final String namaItem;
  final String kategori;
  final String satuan;
  final int stokMinimumX100;
  final int stokX100;
  final String? catatanPenyesuaian;
  final String? diubahOleh;
  final DateTime? diubahPada;
  final DateTime? dihapusPada;
  const DataPerbekalan({
    this.idPerbekalan,
    required this.idLokal,
    required this.namaItem,
    required this.kategori,
    required this.satuan,
    required this.stokMinimumX100,
    required this.stokX100,
    this.catatanPenyesuaian,
    this.diubahOleh,
    this.diubahPada,
    this.dihapusPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || idPerbekalan != null) {
      map['id_perbekalan'] = Variable<String>(idPerbekalan);
    }
    map['id_lokal'] = Variable<String>(idLokal);
    map['nama_item'] = Variable<String>(namaItem);
    map['kategori'] = Variable<String>(kategori);
    map['satuan'] = Variable<String>(satuan);
    map['stok_minimum_x100'] = Variable<int>(stokMinimumX100);
    map['stok_x100'] = Variable<int>(stokX100);
    if (!nullToAbsent || catatanPenyesuaian != null) {
      map['catatan_penyesuaian'] = Variable<String>(catatanPenyesuaian);
    }
    if (!nullToAbsent || diubahOleh != null) {
      map['diubah_oleh'] = Variable<String>(diubahOleh);
    }
    if (!nullToAbsent || diubahPada != null) {
      map['diubah_pada'] = Variable<String>(
        $PerbekalanTable.$converterdiubahPadan.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<String>(
        $PerbekalanTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    return map;
  }

  PerbekalanCompanion toCompanion(bool nullToAbsent) {
    return PerbekalanCompanion(
      idPerbekalan: idPerbekalan == null && nullToAbsent
          ? const Value.absent()
          : Value(idPerbekalan),
      idLokal: Value(idLokal),
      namaItem: Value(namaItem),
      kategori: Value(kategori),
      satuan: Value(satuan),
      stokMinimumX100: Value(stokMinimumX100),
      stokX100: Value(stokX100),
      catatanPenyesuaian: catatanPenyesuaian == null && nullToAbsent
          ? const Value.absent()
          : Value(catatanPenyesuaian),
      diubahOleh: diubahOleh == null && nullToAbsent
          ? const Value.absent()
          : Value(diubahOleh),
      diubahPada: diubahPada == null && nullToAbsent
          ? const Value.absent()
          : Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
    );
  }

  factory DataPerbekalan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataPerbekalan(
      idPerbekalan: serializer.fromJson<String?>(json['idPerbekalan']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      namaItem: serializer.fromJson<String>(json['namaItem']),
      kategori: serializer.fromJson<String>(json['kategori']),
      satuan: serializer.fromJson<String>(json['satuan']),
      stokMinimumX100: serializer.fromJson<int>(json['stokMinimumX100']),
      stokX100: serializer.fromJson<int>(json['stokX100']),
      catatanPenyesuaian: serializer.fromJson<String?>(
        json['catatanPenyesuaian'],
      ),
      diubahOleh: serializer.fromJson<String?>(json['diubahOleh']),
      diubahPada: serializer.fromJson<DateTime?>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idPerbekalan': serializer.toJson<String?>(idPerbekalan),
      'idLokal': serializer.toJson<String>(idLokal),
      'namaItem': serializer.toJson<String>(namaItem),
      'kategori': serializer.toJson<String>(kategori),
      'satuan': serializer.toJson<String>(satuan),
      'stokMinimumX100': serializer.toJson<int>(stokMinimumX100),
      'stokX100': serializer.toJson<int>(stokX100),
      'catatanPenyesuaian': serializer.toJson<String?>(catatanPenyesuaian),
      'diubahOleh': serializer.toJson<String?>(diubahOleh),
      'diubahPada': serializer.toJson<DateTime?>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
    };
  }

  DataPerbekalan copyWith({
    Value<String?> idPerbekalan = const Value.absent(),
    String? idLokal,
    String? namaItem,
    String? kategori,
    String? satuan,
    int? stokMinimumX100,
    int? stokX100,
    Value<String?> catatanPenyesuaian = const Value.absent(),
    Value<String?> diubahOleh = const Value.absent(),
    Value<DateTime?> diubahPada = const Value.absent(),
    Value<DateTime?> dihapusPada = const Value.absent(),
  }) => DataPerbekalan(
    idPerbekalan: idPerbekalan.present ? idPerbekalan.value : this.idPerbekalan,
    idLokal: idLokal ?? this.idLokal,
    namaItem: namaItem ?? this.namaItem,
    kategori: kategori ?? this.kategori,
    satuan: satuan ?? this.satuan,
    stokMinimumX100: stokMinimumX100 ?? this.stokMinimumX100,
    stokX100: stokX100 ?? this.stokX100,
    catatanPenyesuaian: catatanPenyesuaian.present
        ? catatanPenyesuaian.value
        : this.catatanPenyesuaian,
    diubahOleh: diubahOleh.present ? diubahOleh.value : this.diubahOleh,
    diubahPada: diubahPada.present ? diubahPada.value : this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
  );
  DataPerbekalan copyWithCompanion(PerbekalanCompanion data) {
    return DataPerbekalan(
      idPerbekalan: data.idPerbekalan.present
          ? data.idPerbekalan.value
          : this.idPerbekalan,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      namaItem: data.namaItem.present ? data.namaItem.value : this.namaItem,
      kategori: data.kategori.present ? data.kategori.value : this.kategori,
      satuan: data.satuan.present ? data.satuan.value : this.satuan,
      stokMinimumX100: data.stokMinimumX100.present
          ? data.stokMinimumX100.value
          : this.stokMinimumX100,
      stokX100: data.stokX100.present ? data.stokX100.value : this.stokX100,
      catatanPenyesuaian: data.catatanPenyesuaian.present
          ? data.catatanPenyesuaian.value
          : this.catatanPenyesuaian,
      diubahOleh: data.diubahOleh.present
          ? data.diubahOleh.value
          : this.diubahOleh,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataPerbekalan(')
          ..write('idPerbekalan: $idPerbekalan, ')
          ..write('idLokal: $idLokal, ')
          ..write('namaItem: $namaItem, ')
          ..write('kategori: $kategori, ')
          ..write('satuan: $satuan, ')
          ..write('stokMinimumX100: $stokMinimumX100, ')
          ..write('stokX100: $stokX100, ')
          ..write('catatanPenyesuaian: $catatanPenyesuaian, ')
          ..write('diubahOleh: $diubahOleh, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idPerbekalan,
    idLokal,
    namaItem,
    kategori,
    satuan,
    stokMinimumX100,
    stokX100,
    catatanPenyesuaian,
    diubahOleh,
    diubahPada,
    dihapusPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataPerbekalan &&
          other.idPerbekalan == this.idPerbekalan &&
          other.idLokal == this.idLokal &&
          other.namaItem == this.namaItem &&
          other.kategori == this.kategori &&
          other.satuan == this.satuan &&
          other.stokMinimumX100 == this.stokMinimumX100 &&
          other.stokX100 == this.stokX100 &&
          other.catatanPenyesuaian == this.catatanPenyesuaian &&
          other.diubahOleh == this.diubahOleh &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada);
}

class PerbekalanCompanion extends UpdateCompanion<DataPerbekalan> {
  final Value<String?> idPerbekalan;
  final Value<String> idLokal;
  final Value<String> namaItem;
  final Value<String> kategori;
  final Value<String> satuan;
  final Value<int> stokMinimumX100;
  final Value<int> stokX100;
  final Value<String?> catatanPenyesuaian;
  final Value<String?> diubahOleh;
  final Value<DateTime?> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<int> rowid;
  const PerbekalanCompanion({
    this.idPerbekalan = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.namaItem = const Value.absent(),
    this.kategori = const Value.absent(),
    this.satuan = const Value.absent(),
    this.stokMinimumX100 = const Value.absent(),
    this.stokX100 = const Value.absent(),
    this.catatanPenyesuaian = const Value.absent(),
    this.diubahOleh = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PerbekalanCompanion.insert({
    this.idPerbekalan = const Value.absent(),
    required String idLokal,
    required String namaItem,
    required String kategori,
    required String satuan,
    required int stokMinimumX100,
    required int stokX100,
    this.catatanPenyesuaian = const Value.absent(),
    this.diubahOleh = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       namaItem = Value(namaItem),
       kategori = Value(kategori),
       satuan = Value(satuan),
       stokMinimumX100 = Value(stokMinimumX100),
       stokX100 = Value(stokX100);
  static Insertable<DataPerbekalan> custom({
    Expression<String>? idPerbekalan,
    Expression<String>? idLokal,
    Expression<String>? namaItem,
    Expression<String>? kategori,
    Expression<String>? satuan,
    Expression<int>? stokMinimumX100,
    Expression<int>? stokX100,
    Expression<String>? catatanPenyesuaian,
    Expression<String>? diubahOleh,
    Expression<String>? diubahPada,
    Expression<String>? dihapusPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idPerbekalan != null) 'id_perbekalan': idPerbekalan,
      if (idLokal != null) 'id_lokal': idLokal,
      if (namaItem != null) 'nama_item': namaItem,
      if (kategori != null) 'kategori': kategori,
      if (satuan != null) 'satuan': satuan,
      if (stokMinimumX100 != null) 'stok_minimum_x100': stokMinimumX100,
      if (stokX100 != null) 'stok_x100': stokX100,
      if (catatanPenyesuaian != null) 'catatan_penyesuaian': catatanPenyesuaian,
      if (diubahOleh != null) 'diubah_oleh': diubahOleh,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PerbekalanCompanion copyWith({
    Value<String?>? idPerbekalan,
    Value<String>? idLokal,
    Value<String>? namaItem,
    Value<String>? kategori,
    Value<String>? satuan,
    Value<int>? stokMinimumX100,
    Value<int>? stokX100,
    Value<String?>? catatanPenyesuaian,
    Value<String?>? diubahOleh,
    Value<DateTime?>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<int>? rowid,
  }) {
    return PerbekalanCompanion(
      idPerbekalan: idPerbekalan ?? this.idPerbekalan,
      idLokal: idLokal ?? this.idLokal,
      namaItem: namaItem ?? this.namaItem,
      kategori: kategori ?? this.kategori,
      satuan: satuan ?? this.satuan,
      stokMinimumX100: stokMinimumX100 ?? this.stokMinimumX100,
      stokX100: stokX100 ?? this.stokX100,
      catatanPenyesuaian: catatanPenyesuaian ?? this.catatanPenyesuaian,
      diubahOleh: diubahOleh ?? this.diubahOleh,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idPerbekalan.present) {
      map['id_perbekalan'] = Variable<String>(idPerbekalan.value);
    }
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (namaItem.present) {
      map['nama_item'] = Variable<String>(namaItem.value);
    }
    if (kategori.present) {
      map['kategori'] = Variable<String>(kategori.value);
    }
    if (satuan.present) {
      map['satuan'] = Variable<String>(satuan.value);
    }
    if (stokMinimumX100.present) {
      map['stok_minimum_x100'] = Variable<int>(stokMinimumX100.value);
    }
    if (stokX100.present) {
      map['stok_x100'] = Variable<int>(stokX100.value);
    }
    if (catatanPenyesuaian.present) {
      map['catatan_penyesuaian'] = Variable<String>(catatanPenyesuaian.value);
    }
    if (diubahOleh.present) {
      map['diubah_oleh'] = Variable<String>(diubahOleh.value);
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<String>(
        $PerbekalanTable.$converterdiubahPadan.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<String>(
        $PerbekalanTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerbekalanCompanion(')
          ..write('idPerbekalan: $idPerbekalan, ')
          ..write('idLokal: $idLokal, ')
          ..write('namaItem: $namaItem, ')
          ..write('kategori: $kategori, ')
          ..write('satuan: $satuan, ')
          ..write('stokMinimumX100: $stokMinimumX100, ')
          ..write('stokX100: $stokX100, ')
          ..write('catatanPenyesuaian: $catatanPenyesuaian, ')
          ..write('diubahOleh: $diubahOleh, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BiayaTable extends Biaya with TableInfo<$BiayaTable, DataBiaya> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BiayaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idBiayaMeta = const VerificationMeta(
    'idBiaya',
  );
  @override
  late final GeneratedColumn<String> idBiaya = GeneratedColumn<String>(
    'id_biaya',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kategoriMeta = const VerificationMeta(
    'kategori',
  );
  @override
  late final GeneratedColumn<String> kategori = GeneratedColumn<String>(
    'kategori',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idLokalPerbekalanMeta = const VerificationMeta(
    'idLokalPerbekalan',
  );
  @override
  late final GeneratedColumn<String> idLokalPerbekalan =
      GeneratedColumn<String>(
        'id_lokal_perbekalan',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _kuantitasX100Meta = const VerificationMeta(
    'kuantitasX100',
  );
  @override
  late final GeneratedColumn<int> kuantitasX100 = GeneratedColumn<int>(
    'kuantitas_x100',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hargaSatuanMeta = const VerificationMeta(
    'hargaSatuan',
  );
  @override
  late final GeneratedColumn<int> hargaSatuan = GeneratedColumn<int>(
    'harga_satuan',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pemasokMeta = const VerificationMeta(
    'pemasok',
  );
  @override
  late final GeneratedColumn<String> pemasok = GeneratedColumn<String>(
    'pemasok',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dihapusPada =
      GeneratedColumn<String>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($BiayaTable.$converterdihapusPadan);
  @override
  List<GeneratedColumn> get $columns => [
    idBiaya,
    idLokal,
    idLokalPelayaran,
    kategori,
    tanggal,
    jumlah,
    keterangan,
    idLokalPerbekalan,
    kuantitasX100,
    hargaSatuan,
    pemasok,
    dihapusPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'biaya';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataBiaya> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_biaya')) {
      context.handle(
        _idBiayaMeta,
        idBiaya.isAcceptableOrUnknown(data['id_biaya']!, _idBiayaMeta),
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
    }
    if (data.containsKey('kategori')) {
      context.handle(
        _kategoriMeta,
        kategori.isAcceptableOrUnknown(data['kategori']!, _kategoriMeta),
      );
    } else if (isInserting) {
      context.missing(_kategoriMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    if (data.containsKey('id_lokal_perbekalan')) {
      context.handle(
        _idLokalPerbekalanMeta,
        idLokalPerbekalan.isAcceptableOrUnknown(
          data['id_lokal_perbekalan']!,
          _idLokalPerbekalanMeta,
        ),
      );
    }
    if (data.containsKey('kuantitas_x100')) {
      context.handle(
        _kuantitasX100Meta,
        kuantitasX100.isAcceptableOrUnknown(
          data['kuantitas_x100']!,
          _kuantitasX100Meta,
        ),
      );
    }
    if (data.containsKey('harga_satuan')) {
      context.handle(
        _hargaSatuanMeta,
        hargaSatuan.isAcceptableOrUnknown(
          data['harga_satuan']!,
          _hargaSatuanMeta,
        ),
      );
    }
    if (data.containsKey('pemasok')) {
      context.handle(
        _pemasokMeta,
        pemasok.isAcceptableOrUnknown(data['pemasok']!, _pemasokMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataBiaya map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataBiaya(
      idBiaya: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_biaya'],
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      idLokalPelayaran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_pelayaran'],
      ),
      kategori: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      ),
      idLokalPerbekalan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_perbekalan'],
      ),
      kuantitasX100: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kuantitas_x100'],
      ),
      hargaSatuan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_satuan'],
      ),
      pemasok: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pemasok'],
      ),
      dihapusPada: $BiayaTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
    );
  }

  @override
  $BiayaTable createAlias(String alias) {
    return $BiayaTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdihapusPada =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
}

class DataBiaya extends DataClass implements Insertable<DataBiaya> {
  final String? idBiaya;
  final String idLokal;
  final String? idLokalPelayaran;
  final String kategori;
  final String tanggal;
  final int jumlah;
  final String? keterangan;
  final String? idLokalPerbekalan;
  final int? kuantitasX100;
  final int? hargaSatuan;
  final String? pemasok;
  final DateTime? dihapusPada;
  const DataBiaya({
    this.idBiaya,
    required this.idLokal,
    this.idLokalPelayaran,
    required this.kategori,
    required this.tanggal,
    required this.jumlah,
    this.keterangan,
    this.idLokalPerbekalan,
    this.kuantitasX100,
    this.hargaSatuan,
    this.pemasok,
    this.dihapusPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || idBiaya != null) {
      map['id_biaya'] = Variable<String>(idBiaya);
    }
    map['id_lokal'] = Variable<String>(idLokal);
    if (!nullToAbsent || idLokalPelayaran != null) {
      map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran);
    }
    map['kategori'] = Variable<String>(kategori);
    map['tanggal'] = Variable<String>(tanggal);
    map['jumlah'] = Variable<int>(jumlah);
    if (!nullToAbsent || keterangan != null) {
      map['keterangan'] = Variable<String>(keterangan);
    }
    if (!nullToAbsent || idLokalPerbekalan != null) {
      map['id_lokal_perbekalan'] = Variable<String>(idLokalPerbekalan);
    }
    if (!nullToAbsent || kuantitasX100 != null) {
      map['kuantitas_x100'] = Variable<int>(kuantitasX100);
    }
    if (!nullToAbsent || hargaSatuan != null) {
      map['harga_satuan'] = Variable<int>(hargaSatuan);
    }
    if (!nullToAbsent || pemasok != null) {
      map['pemasok'] = Variable<String>(pemasok);
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<String>(
        $BiayaTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    return map;
  }

  BiayaCompanion toCompanion(bool nullToAbsent) {
    return BiayaCompanion(
      idBiaya: idBiaya == null && nullToAbsent
          ? const Value.absent()
          : Value(idBiaya),
      idLokal: Value(idLokal),
      idLokalPelayaran: idLokalPelayaran == null && nullToAbsent
          ? const Value.absent()
          : Value(idLokalPelayaran),
      kategori: Value(kategori),
      tanggal: Value(tanggal),
      jumlah: Value(jumlah),
      keterangan: keterangan == null && nullToAbsent
          ? const Value.absent()
          : Value(keterangan),
      idLokalPerbekalan: idLokalPerbekalan == null && nullToAbsent
          ? const Value.absent()
          : Value(idLokalPerbekalan),
      kuantitasX100: kuantitasX100 == null && nullToAbsent
          ? const Value.absent()
          : Value(kuantitasX100),
      hargaSatuan: hargaSatuan == null && nullToAbsent
          ? const Value.absent()
          : Value(hargaSatuan),
      pemasok: pemasok == null && nullToAbsent
          ? const Value.absent()
          : Value(pemasok),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
    );
  }

  factory DataBiaya.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataBiaya(
      idBiaya: serializer.fromJson<String?>(json['idBiaya']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      idLokalPelayaran: serializer.fromJson<String?>(json['idLokalPelayaran']),
      kategori: serializer.fromJson<String>(json['kategori']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      keterangan: serializer.fromJson<String?>(json['keterangan']),
      idLokalPerbekalan: serializer.fromJson<String?>(
        json['idLokalPerbekalan'],
      ),
      kuantitasX100: serializer.fromJson<int?>(json['kuantitasX100']),
      hargaSatuan: serializer.fromJson<int?>(json['hargaSatuan']),
      pemasok: serializer.fromJson<String?>(json['pemasok']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idBiaya': serializer.toJson<String?>(idBiaya),
      'idLokal': serializer.toJson<String>(idLokal),
      'idLokalPelayaran': serializer.toJson<String?>(idLokalPelayaran),
      'kategori': serializer.toJson<String>(kategori),
      'tanggal': serializer.toJson<String>(tanggal),
      'jumlah': serializer.toJson<int>(jumlah),
      'keterangan': serializer.toJson<String?>(keterangan),
      'idLokalPerbekalan': serializer.toJson<String?>(idLokalPerbekalan),
      'kuantitasX100': serializer.toJson<int?>(kuantitasX100),
      'hargaSatuan': serializer.toJson<int?>(hargaSatuan),
      'pemasok': serializer.toJson<String?>(pemasok),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
    };
  }

  DataBiaya copyWith({
    Value<String?> idBiaya = const Value.absent(),
    String? idLokal,
    Value<String?> idLokalPelayaran = const Value.absent(),
    String? kategori,
    String? tanggal,
    int? jumlah,
    Value<String?> keterangan = const Value.absent(),
    Value<String?> idLokalPerbekalan = const Value.absent(),
    Value<int?> kuantitasX100 = const Value.absent(),
    Value<int?> hargaSatuan = const Value.absent(),
    Value<String?> pemasok = const Value.absent(),
    Value<DateTime?> dihapusPada = const Value.absent(),
  }) => DataBiaya(
    idBiaya: idBiaya.present ? idBiaya.value : this.idBiaya,
    idLokal: idLokal ?? this.idLokal,
    idLokalPelayaran: idLokalPelayaran.present
        ? idLokalPelayaran.value
        : this.idLokalPelayaran,
    kategori: kategori ?? this.kategori,
    tanggal: tanggal ?? this.tanggal,
    jumlah: jumlah ?? this.jumlah,
    keterangan: keterangan.present ? keterangan.value : this.keterangan,
    idLokalPerbekalan: idLokalPerbekalan.present
        ? idLokalPerbekalan.value
        : this.idLokalPerbekalan,
    kuantitasX100: kuantitasX100.present
        ? kuantitasX100.value
        : this.kuantitasX100,
    hargaSatuan: hargaSatuan.present ? hargaSatuan.value : this.hargaSatuan,
    pemasok: pemasok.present ? pemasok.value : this.pemasok,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
  );
  DataBiaya copyWithCompanion(BiayaCompanion data) {
    return DataBiaya(
      idBiaya: data.idBiaya.present ? data.idBiaya.value : this.idBiaya,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      idLokalPelayaran: data.idLokalPelayaran.present
          ? data.idLokalPelayaran.value
          : this.idLokalPelayaran,
      kategori: data.kategori.present ? data.kategori.value : this.kategori,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      idLokalPerbekalan: data.idLokalPerbekalan.present
          ? data.idLokalPerbekalan.value
          : this.idLokalPerbekalan,
      kuantitasX100: data.kuantitasX100.present
          ? data.kuantitasX100.value
          : this.kuantitasX100,
      hargaSatuan: data.hargaSatuan.present
          ? data.hargaSatuan.value
          : this.hargaSatuan,
      pemasok: data.pemasok.present ? data.pemasok.value : this.pemasok,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataBiaya(')
          ..write('idBiaya: $idBiaya, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('kategori: $kategori, ')
          ..write('tanggal: $tanggal, ')
          ..write('jumlah: $jumlah, ')
          ..write('keterangan: $keterangan, ')
          ..write('idLokalPerbekalan: $idLokalPerbekalan, ')
          ..write('kuantitasX100: $kuantitasX100, ')
          ..write('hargaSatuan: $hargaSatuan, ')
          ..write('pemasok: $pemasok, ')
          ..write('dihapusPada: $dihapusPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idBiaya,
    idLokal,
    idLokalPelayaran,
    kategori,
    tanggal,
    jumlah,
    keterangan,
    idLokalPerbekalan,
    kuantitasX100,
    hargaSatuan,
    pemasok,
    dihapusPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataBiaya &&
          other.idBiaya == this.idBiaya &&
          other.idLokal == this.idLokal &&
          other.idLokalPelayaran == this.idLokalPelayaran &&
          other.kategori == this.kategori &&
          other.tanggal == this.tanggal &&
          other.jumlah == this.jumlah &&
          other.keterangan == this.keterangan &&
          other.idLokalPerbekalan == this.idLokalPerbekalan &&
          other.kuantitasX100 == this.kuantitasX100 &&
          other.hargaSatuan == this.hargaSatuan &&
          other.pemasok == this.pemasok &&
          other.dihapusPada == this.dihapusPada);
}

class BiayaCompanion extends UpdateCompanion<DataBiaya> {
  final Value<String?> idBiaya;
  final Value<String> idLokal;
  final Value<String?> idLokalPelayaran;
  final Value<String> kategori;
  final Value<String> tanggal;
  final Value<int> jumlah;
  final Value<String?> keterangan;
  final Value<String?> idLokalPerbekalan;
  final Value<int?> kuantitasX100;
  final Value<int?> hargaSatuan;
  final Value<String?> pemasok;
  final Value<DateTime?> dihapusPada;
  final Value<int> rowid;
  const BiayaCompanion({
    this.idBiaya = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.idLokalPelayaran = const Value.absent(),
    this.kategori = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.idLokalPerbekalan = const Value.absent(),
    this.kuantitasX100 = const Value.absent(),
    this.hargaSatuan = const Value.absent(),
    this.pemasok = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BiayaCompanion.insert({
    this.idBiaya = const Value.absent(),
    required String idLokal,
    this.idLokalPelayaran = const Value.absent(),
    required String kategori,
    required String tanggal,
    required int jumlah,
    this.keterangan = const Value.absent(),
    this.idLokalPerbekalan = const Value.absent(),
    this.kuantitasX100 = const Value.absent(),
    this.hargaSatuan = const Value.absent(),
    this.pemasok = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       kategori = Value(kategori),
       tanggal = Value(tanggal),
       jumlah = Value(jumlah);
  static Insertable<DataBiaya> custom({
    Expression<String>? idBiaya,
    Expression<String>? idLokal,
    Expression<String>? idLokalPelayaran,
    Expression<String>? kategori,
    Expression<String>? tanggal,
    Expression<int>? jumlah,
    Expression<String>? keterangan,
    Expression<String>? idLokalPerbekalan,
    Expression<int>? kuantitasX100,
    Expression<int>? hargaSatuan,
    Expression<String>? pemasok,
    Expression<String>? dihapusPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idBiaya != null) 'id_biaya': idBiaya,
      if (idLokal != null) 'id_lokal': idLokal,
      if (idLokalPelayaran != null) 'id_lokal_pelayaran': idLokalPelayaran,
      if (kategori != null) 'kategori': kategori,
      if (tanggal != null) 'tanggal': tanggal,
      if (jumlah != null) 'jumlah': jumlah,
      if (keterangan != null) 'keterangan': keterangan,
      if (idLokalPerbekalan != null) 'id_lokal_perbekalan': idLokalPerbekalan,
      if (kuantitasX100 != null) 'kuantitas_x100': kuantitasX100,
      if (hargaSatuan != null) 'harga_satuan': hargaSatuan,
      if (pemasok != null) 'pemasok': pemasok,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BiayaCompanion copyWith({
    Value<String?>? idBiaya,
    Value<String>? idLokal,
    Value<String?>? idLokalPelayaran,
    Value<String>? kategori,
    Value<String>? tanggal,
    Value<int>? jumlah,
    Value<String?>? keterangan,
    Value<String?>? idLokalPerbekalan,
    Value<int?>? kuantitasX100,
    Value<int?>? hargaSatuan,
    Value<String?>? pemasok,
    Value<DateTime?>? dihapusPada,
    Value<int>? rowid,
  }) {
    return BiayaCompanion(
      idBiaya: idBiaya ?? this.idBiaya,
      idLokal: idLokal ?? this.idLokal,
      idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
      kategori: kategori ?? this.kategori,
      tanggal: tanggal ?? this.tanggal,
      jumlah: jumlah ?? this.jumlah,
      keterangan: keterangan ?? this.keterangan,
      idLokalPerbekalan: idLokalPerbekalan ?? this.idLokalPerbekalan,
      kuantitasX100: kuantitasX100 ?? this.kuantitasX100,
      hargaSatuan: hargaSatuan ?? this.hargaSatuan,
      pemasok: pemasok ?? this.pemasok,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idBiaya.present) {
      map['id_biaya'] = Variable<String>(idBiaya.value);
    }
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (idLokalPelayaran.present) {
      map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran.value);
    }
    if (kategori.present) {
      map['kategori'] = Variable<String>(kategori.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<String>(tanggal.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (idLokalPerbekalan.present) {
      map['id_lokal_perbekalan'] = Variable<String>(idLokalPerbekalan.value);
    }
    if (kuantitasX100.present) {
      map['kuantitas_x100'] = Variable<int>(kuantitasX100.value);
    }
    if (hargaSatuan.present) {
      map['harga_satuan'] = Variable<int>(hargaSatuan.value);
    }
    if (pemasok.present) {
      map['pemasok'] = Variable<String>(pemasok.value);
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<String>(
        $BiayaTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BiayaCompanion(')
          ..write('idBiaya: $idBiaya, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('kategori: $kategori, ')
          ..write('tanggal: $tanggal, ')
          ..write('jumlah: $jumlah, ')
          ..write('keterangan: $keterangan, ')
          ..write('idLokalPerbekalan: $idLokalPerbekalan, ')
          ..write('kuantitasX100: $kuantitasX100, ')
          ..write('hargaSatuan: $hargaSatuan, ')
          ..write('pemasok: $pemasok, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PerawatanTable extends Perawatan
    with TableInfo<$PerawatanTable, DataPerawatan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerawatanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idPerawatanMeta = const VerificationMeta(
    'idPerawatan',
  );
  @override
  late final GeneratedColumn<String> idPerawatan = GeneratedColumn<String>(
    'id_perawatan',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deskripsiMeta = const VerificationMeta(
    'deskripsi',
  );
  @override
  late final GeneratedColumn<String> deskripsi = GeneratedColumn<String>(
    'deskripsi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _biayaMeta = const VerificationMeta('biaya');
  @override
  late final GeneratedColumn<int> biaya = GeneratedColumn<int>(
    'biaya',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _jadwalBerikutnyaMeta = const VerificationMeta(
    'jadwalBerikutnya',
  );
  @override
  late final GeneratedColumn<String> jadwalBerikutnya = GeneratedColumn<String>(
    'jadwal_berikutnya',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dihapusPada =
      GeneratedColumn<String>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PerawatanTable.$converterdihapusPadan);
  @override
  List<GeneratedColumn> get $columns => [
    idPerawatan,
    idLokal,
    idLokalPelayaran,
    jenis,
    tanggal,
    deskripsi,
    biaya,
    status,
    jadwalBerikutnya,
    dihapusPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perawatan';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataPerawatan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_perawatan')) {
      context.handle(
        _idPerawatanMeta,
        idPerawatan.isAcceptableOrUnknown(
          data['id_perawatan']!,
          _idPerawatanMeta,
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
    if (data.containsKey('id_lokal_pelayaran')) {
      context.handle(
        _idLokalPelayaranMeta,
        idLokalPelayaran.isAcceptableOrUnknown(
          data['id_lokal_pelayaran']!,
          _idLokalPelayaranMeta,
        ),
      );
    }
    if (data.containsKey('jenis')) {
      context.handle(
        _jenisMeta,
        jenis.isAcceptableOrUnknown(data['jenis']!, _jenisMeta),
      );
    } else if (isInserting) {
      context.missing(_jenisMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('deskripsi')) {
      context.handle(
        _deskripsiMeta,
        deskripsi.isAcceptableOrUnknown(data['deskripsi']!, _deskripsiMeta),
      );
    } else if (isInserting) {
      context.missing(_deskripsiMeta);
    }
    if (data.containsKey('biaya')) {
      context.handle(
        _biayaMeta,
        biaya.isAcceptableOrUnknown(data['biaya']!, _biayaMeta),
      );
    } else if (isInserting) {
      context.missing(_biayaMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('jadwal_berikutnya')) {
      context.handle(
        _jadwalBerikutnyaMeta,
        jadwalBerikutnya.isAcceptableOrUnknown(
          data['jadwal_berikutnya']!,
          _jadwalBerikutnyaMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataPerawatan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataPerawatan(
      idPerawatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_perawatan'],
      ),
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      idLokalPelayaran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_pelayaran'],
      ),
      jenis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal'],
      )!,
      deskripsi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deskripsi'],
      )!,
      biaya: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}biaya'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      jadwalBerikutnya: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jadwal_berikutnya'],
      ),
      dihapusPada: $PerawatanTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
    );
  }

  @override
  $PerawatanTable createAlias(String alias) {
    return $PerawatanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdihapusPada =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
}

class DataPerawatan extends DataClass implements Insertable<DataPerawatan> {
  final String? idPerawatan;
  final String idLokal;
  final String? idLokalPelayaran;
  final String jenis;
  final String tanggal;
  final String deskripsi;
  final int biaya;
  final String status;
  final String? jadwalBerikutnya;
  final DateTime? dihapusPada;
  const DataPerawatan({
    this.idPerawatan,
    required this.idLokal,
    this.idLokalPelayaran,
    required this.jenis,
    required this.tanggal,
    required this.deskripsi,
    required this.biaya,
    required this.status,
    this.jadwalBerikutnya,
    this.dihapusPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || idPerawatan != null) {
      map['id_perawatan'] = Variable<String>(idPerawatan);
    }
    map['id_lokal'] = Variable<String>(idLokal);
    if (!nullToAbsent || idLokalPelayaran != null) {
      map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran);
    }
    map['jenis'] = Variable<String>(jenis);
    map['tanggal'] = Variable<String>(tanggal);
    map['deskripsi'] = Variable<String>(deskripsi);
    map['biaya'] = Variable<int>(biaya);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || jadwalBerikutnya != null) {
      map['jadwal_berikutnya'] = Variable<String>(jadwalBerikutnya);
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<String>(
        $PerawatanTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    return map;
  }

  PerawatanCompanion toCompanion(bool nullToAbsent) {
    return PerawatanCompanion(
      idPerawatan: idPerawatan == null && nullToAbsent
          ? const Value.absent()
          : Value(idPerawatan),
      idLokal: Value(idLokal),
      idLokalPelayaran: idLokalPelayaran == null && nullToAbsent
          ? const Value.absent()
          : Value(idLokalPelayaran),
      jenis: Value(jenis),
      tanggal: Value(tanggal),
      deskripsi: Value(deskripsi),
      biaya: Value(biaya),
      status: Value(status),
      jadwalBerikutnya: jadwalBerikutnya == null && nullToAbsent
          ? const Value.absent()
          : Value(jadwalBerikutnya),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
    );
  }

  factory DataPerawatan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataPerawatan(
      idPerawatan: serializer.fromJson<String?>(json['idPerawatan']),
      idLokal: serializer.fromJson<String>(json['idLokal']),
      idLokalPelayaran: serializer.fromJson<String?>(json['idLokalPelayaran']),
      jenis: serializer.fromJson<String>(json['jenis']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
      deskripsi: serializer.fromJson<String>(json['deskripsi']),
      biaya: serializer.fromJson<int>(json['biaya']),
      status: serializer.fromJson<String>(json['status']),
      jadwalBerikutnya: serializer.fromJson<String?>(json['jadwalBerikutnya']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idPerawatan': serializer.toJson<String?>(idPerawatan),
      'idLokal': serializer.toJson<String>(idLokal),
      'idLokalPelayaran': serializer.toJson<String?>(idLokalPelayaran),
      'jenis': serializer.toJson<String>(jenis),
      'tanggal': serializer.toJson<String>(tanggal),
      'deskripsi': serializer.toJson<String>(deskripsi),
      'biaya': serializer.toJson<int>(biaya),
      'status': serializer.toJson<String>(status),
      'jadwalBerikutnya': serializer.toJson<String?>(jadwalBerikutnya),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
    };
  }

  DataPerawatan copyWith({
    Value<String?> idPerawatan = const Value.absent(),
    String? idLokal,
    Value<String?> idLokalPelayaran = const Value.absent(),
    String? jenis,
    String? tanggal,
    String? deskripsi,
    int? biaya,
    String? status,
    Value<String?> jadwalBerikutnya = const Value.absent(),
    Value<DateTime?> dihapusPada = const Value.absent(),
  }) => DataPerawatan(
    idPerawatan: idPerawatan.present ? idPerawatan.value : this.idPerawatan,
    idLokal: idLokal ?? this.idLokal,
    idLokalPelayaran: idLokalPelayaran.present
        ? idLokalPelayaran.value
        : this.idLokalPelayaran,
    jenis: jenis ?? this.jenis,
    tanggal: tanggal ?? this.tanggal,
    deskripsi: deskripsi ?? this.deskripsi,
    biaya: biaya ?? this.biaya,
    status: status ?? this.status,
    jadwalBerikutnya: jadwalBerikutnya.present
        ? jadwalBerikutnya.value
        : this.jadwalBerikutnya,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
  );
  DataPerawatan copyWithCompanion(PerawatanCompanion data) {
    return DataPerawatan(
      idPerawatan: data.idPerawatan.present
          ? data.idPerawatan.value
          : this.idPerawatan,
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      idLokalPelayaran: data.idLokalPelayaran.present
          ? data.idLokalPelayaran.value
          : this.idLokalPelayaran,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      deskripsi: data.deskripsi.present ? data.deskripsi.value : this.deskripsi,
      biaya: data.biaya.present ? data.biaya.value : this.biaya,
      status: data.status.present ? data.status.value : this.status,
      jadwalBerikutnya: data.jadwalBerikutnya.present
          ? data.jadwalBerikutnya.value
          : this.jadwalBerikutnya,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataPerawatan(')
          ..write('idPerawatan: $idPerawatan, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('jenis: $jenis, ')
          ..write('tanggal: $tanggal, ')
          ..write('deskripsi: $deskripsi, ')
          ..write('biaya: $biaya, ')
          ..write('status: $status, ')
          ..write('jadwalBerikutnya: $jadwalBerikutnya, ')
          ..write('dihapusPada: $dihapusPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idPerawatan,
    idLokal,
    idLokalPelayaran,
    jenis,
    tanggal,
    deskripsi,
    biaya,
    status,
    jadwalBerikutnya,
    dihapusPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataPerawatan &&
          other.idPerawatan == this.idPerawatan &&
          other.idLokal == this.idLokal &&
          other.idLokalPelayaran == this.idLokalPelayaran &&
          other.jenis == this.jenis &&
          other.tanggal == this.tanggal &&
          other.deskripsi == this.deskripsi &&
          other.biaya == this.biaya &&
          other.status == this.status &&
          other.jadwalBerikutnya == this.jadwalBerikutnya &&
          other.dihapusPada == this.dihapusPada);
}

class PerawatanCompanion extends UpdateCompanion<DataPerawatan> {
  final Value<String?> idPerawatan;
  final Value<String> idLokal;
  final Value<String?> idLokalPelayaran;
  final Value<String> jenis;
  final Value<String> tanggal;
  final Value<String> deskripsi;
  final Value<int> biaya;
  final Value<String> status;
  final Value<String?> jadwalBerikutnya;
  final Value<DateTime?> dihapusPada;
  final Value<int> rowid;
  const PerawatanCompanion({
    this.idPerawatan = const Value.absent(),
    this.idLokal = const Value.absent(),
    this.idLokalPelayaran = const Value.absent(),
    this.jenis = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.deskripsi = const Value.absent(),
    this.biaya = const Value.absent(),
    this.status = const Value.absent(),
    this.jadwalBerikutnya = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PerawatanCompanion.insert({
    this.idPerawatan = const Value.absent(),
    required String idLokal,
    this.idLokalPelayaran = const Value.absent(),
    required String jenis,
    required String tanggal,
    required String deskripsi,
    required int biaya,
    required String status,
    this.jadwalBerikutnya = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       jenis = Value(jenis),
       tanggal = Value(tanggal),
       deskripsi = Value(deskripsi),
       biaya = Value(biaya),
       status = Value(status);
  static Insertable<DataPerawatan> custom({
    Expression<String>? idPerawatan,
    Expression<String>? idLokal,
    Expression<String>? idLokalPelayaran,
    Expression<String>? jenis,
    Expression<String>? tanggal,
    Expression<String>? deskripsi,
    Expression<int>? biaya,
    Expression<String>? status,
    Expression<String>? jadwalBerikutnya,
    Expression<String>? dihapusPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idPerawatan != null) 'id_perawatan': idPerawatan,
      if (idLokal != null) 'id_lokal': idLokal,
      if (idLokalPelayaran != null) 'id_lokal_pelayaran': idLokalPelayaran,
      if (jenis != null) 'jenis': jenis,
      if (tanggal != null) 'tanggal': tanggal,
      if (deskripsi != null) 'deskripsi': deskripsi,
      if (biaya != null) 'biaya': biaya,
      if (status != null) 'status': status,
      if (jadwalBerikutnya != null) 'jadwal_berikutnya': jadwalBerikutnya,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PerawatanCompanion copyWith({
    Value<String?>? idPerawatan,
    Value<String>? idLokal,
    Value<String?>? idLokalPelayaran,
    Value<String>? jenis,
    Value<String>? tanggal,
    Value<String>? deskripsi,
    Value<int>? biaya,
    Value<String>? status,
    Value<String?>? jadwalBerikutnya,
    Value<DateTime?>? dihapusPada,
    Value<int>? rowid,
  }) {
    return PerawatanCompanion(
      idPerawatan: idPerawatan ?? this.idPerawatan,
      idLokal: idLokal ?? this.idLokal,
      idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
      jenis: jenis ?? this.jenis,
      tanggal: tanggal ?? this.tanggal,
      deskripsi: deskripsi ?? this.deskripsi,
      biaya: biaya ?? this.biaya,
      status: status ?? this.status,
      jadwalBerikutnya: jadwalBerikutnya ?? this.jadwalBerikutnya,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idPerawatan.present) {
      map['id_perawatan'] = Variable<String>(idPerawatan.value);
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
    if (tanggal.present) {
      map['tanggal'] = Variable<String>(tanggal.value);
    }
    if (deskripsi.present) {
      map['deskripsi'] = Variable<String>(deskripsi.value);
    }
    if (biaya.present) {
      map['biaya'] = Variable<int>(biaya.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (jadwalBerikutnya.present) {
      map['jadwal_berikutnya'] = Variable<String>(jadwalBerikutnya.value);
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<String>(
        $PerawatanTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerawatanCompanion(')
          ..write('idPerawatan: $idPerawatan, ')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('jenis: $jenis, ')
          ..write('tanggal: $tanggal, ')
          ..write('deskripsi: $deskripsi, ')
          ..write('biaya: $biaya, ')
          ..write('status: $status, ')
          ..write('jadwalBerikutnya: $jadwalBerikutnya, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChecklistTable extends Checklist
    with TableInfo<$ChecklistTable, DataChecklist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChecklistTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _namaItemMeta = const VerificationMeta(
    'namaItem',
  );
  @override
  late final GeneratedColumn<String> namaItem = GeneratedColumn<String>(
    'nama_item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategoriMeta = const VerificationMeta(
    'kategori',
  );
  @override
  late final GeneratedColumn<String> kategori = GeneratedColumn<String>(
    'kategori',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _alasanPengecualianMeta =
      const VerificationMeta('alasanPengecualian');
  @override
  late final GeneratedColumn<String> alasanPengecualian =
      GeneratedColumn<String>(
        'alasan_pengecualian',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dihapusPada =
      GeneratedColumn<String>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ChecklistTable.$converterdihapusPadan);
  @override
  List<GeneratedColumn> get $columns => [
    idLokal,
    idLokalPelayaran,
    namaItem,
    kategori,
    status,
    alasanPengecualian,
    dihapusPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checklist';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataChecklist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('nama_item')) {
      context.handle(
        _namaItemMeta,
        namaItem.isAcceptableOrUnknown(data['nama_item']!, _namaItemMeta),
      );
    } else if (isInserting) {
      context.missing(_namaItemMeta);
    }
    if (data.containsKey('kategori')) {
      context.handle(
        _kategoriMeta,
        kategori.isAcceptableOrUnknown(data['kategori']!, _kategoriMeta),
      );
    } else if (isInserting) {
      context.missing(_kategoriMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('alasan_pengecualian')) {
      context.handle(
        _alasanPengecualianMeta,
        alasanPengecualian.isAcceptableOrUnknown(
          data['alasan_pengecualian']!,
          _alasanPengecualianMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idLokal};
  @override
  DataChecklist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataChecklist(
      idLokal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal'],
      )!,
      idLokalPelayaran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_lokal_pelayaran'],
      )!,
      namaItem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_item'],
      )!,
      kategori: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      alasanPengecualian: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alasan_pengecualian'],
      ),
      dihapusPada: $ChecklistTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
    );
  }

  @override
  $ChecklistTable createAlias(String alias) {
    return $ChecklistTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdihapusPada =
      const KonverterWaktuUtc();
  static TypeConverter<DateTime?, String?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
}

class DataChecklist extends DataClass implements Insertable<DataChecklist> {
  final String idLokal;
  final String idLokalPelayaran;
  final String namaItem;
  final String kategori;
  final String status;
  final String? alasanPengecualian;
  final DateTime? dihapusPada;
  const DataChecklist({
    required this.idLokal,
    required this.idLokalPelayaran,
    required this.namaItem,
    required this.kategori,
    required this.status,
    this.alasanPengecualian,
    this.dihapusPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id_lokal'] = Variable<String>(idLokal);
    map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran);
    map['nama_item'] = Variable<String>(namaItem);
    map['kategori'] = Variable<String>(kategori);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || alasanPengecualian != null) {
      map['alasan_pengecualian'] = Variable<String>(alasanPengecualian);
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<String>(
        $ChecklistTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    return map;
  }

  ChecklistCompanion toCompanion(bool nullToAbsent) {
    return ChecklistCompanion(
      idLokal: Value(idLokal),
      idLokalPelayaran: Value(idLokalPelayaran),
      namaItem: Value(namaItem),
      kategori: Value(kategori),
      status: Value(status),
      alasanPengecualian: alasanPengecualian == null && nullToAbsent
          ? const Value.absent()
          : Value(alasanPengecualian),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
    );
  }

  factory DataChecklist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataChecklist(
      idLokal: serializer.fromJson<String>(json['idLokal']),
      idLokalPelayaran: serializer.fromJson<String>(json['idLokalPelayaran']),
      namaItem: serializer.fromJson<String>(json['namaItem']),
      kategori: serializer.fromJson<String>(json['kategori']),
      status: serializer.fromJson<String>(json['status']),
      alasanPengecualian: serializer.fromJson<String?>(
        json['alasanPengecualian'],
      ),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idLokal': serializer.toJson<String>(idLokal),
      'idLokalPelayaran': serializer.toJson<String>(idLokalPelayaran),
      'namaItem': serializer.toJson<String>(namaItem),
      'kategori': serializer.toJson<String>(kategori),
      'status': serializer.toJson<String>(status),
      'alasanPengecualian': serializer.toJson<String?>(alasanPengecualian),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
    };
  }

  DataChecklist copyWith({
    String? idLokal,
    String? idLokalPelayaran,
    String? namaItem,
    String? kategori,
    String? status,
    Value<String?> alasanPengecualian = const Value.absent(),
    Value<DateTime?> dihapusPada = const Value.absent(),
  }) => DataChecklist(
    idLokal: idLokal ?? this.idLokal,
    idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
    namaItem: namaItem ?? this.namaItem,
    kategori: kategori ?? this.kategori,
    status: status ?? this.status,
    alasanPengecualian: alasanPengecualian.present
        ? alasanPengecualian.value
        : this.alasanPengecualian,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
  );
  DataChecklist copyWithCompanion(ChecklistCompanion data) {
    return DataChecklist(
      idLokal: data.idLokal.present ? data.idLokal.value : this.idLokal,
      idLokalPelayaran: data.idLokalPelayaran.present
          ? data.idLokalPelayaran.value
          : this.idLokalPelayaran,
      namaItem: data.namaItem.present ? data.namaItem.value : this.namaItem,
      kategori: data.kategori.present ? data.kategori.value : this.kategori,
      status: data.status.present ? data.status.value : this.status,
      alasanPengecualian: data.alasanPengecualian.present
          ? data.alasanPengecualian.value
          : this.alasanPengecualian,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataChecklist(')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('namaItem: $namaItem, ')
          ..write('kategori: $kategori, ')
          ..write('status: $status, ')
          ..write('alasanPengecualian: $alasanPengecualian, ')
          ..write('dihapusPada: $dihapusPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idLokal,
    idLokalPelayaran,
    namaItem,
    kategori,
    status,
    alasanPengecualian,
    dihapusPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataChecklist &&
          other.idLokal == this.idLokal &&
          other.idLokalPelayaran == this.idLokalPelayaran &&
          other.namaItem == this.namaItem &&
          other.kategori == this.kategori &&
          other.status == this.status &&
          other.alasanPengecualian == this.alasanPengecualian &&
          other.dihapusPada == this.dihapusPada);
}

class ChecklistCompanion extends UpdateCompanion<DataChecklist> {
  final Value<String> idLokal;
  final Value<String> idLokalPelayaran;
  final Value<String> namaItem;
  final Value<String> kategori;
  final Value<String> status;
  final Value<String?> alasanPengecualian;
  final Value<DateTime?> dihapusPada;
  final Value<int> rowid;
  const ChecklistCompanion({
    this.idLokal = const Value.absent(),
    this.idLokalPelayaran = const Value.absent(),
    this.namaItem = const Value.absent(),
    this.kategori = const Value.absent(),
    this.status = const Value.absent(),
    this.alasanPengecualian = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChecklistCompanion.insert({
    required String idLokal,
    required String idLokalPelayaran,
    required String namaItem,
    required String kategori,
    required String status,
    this.alasanPengecualian = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idLokal = Value(idLokal),
       idLokalPelayaran = Value(idLokalPelayaran),
       namaItem = Value(namaItem),
       kategori = Value(kategori),
       status = Value(status);
  static Insertable<DataChecklist> custom({
    Expression<String>? idLokal,
    Expression<String>? idLokalPelayaran,
    Expression<String>? namaItem,
    Expression<String>? kategori,
    Expression<String>? status,
    Expression<String>? alasanPengecualian,
    Expression<String>? dihapusPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idLokal != null) 'id_lokal': idLokal,
      if (idLokalPelayaran != null) 'id_lokal_pelayaran': idLokalPelayaran,
      if (namaItem != null) 'nama_item': namaItem,
      if (kategori != null) 'kategori': kategori,
      if (status != null) 'status': status,
      if (alasanPengecualian != null) 'alasan_pengecualian': alasanPengecualian,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChecklistCompanion copyWith({
    Value<String>? idLokal,
    Value<String>? idLokalPelayaran,
    Value<String>? namaItem,
    Value<String>? kategori,
    Value<String>? status,
    Value<String?>? alasanPengecualian,
    Value<DateTime?>? dihapusPada,
    Value<int>? rowid,
  }) {
    return ChecklistCompanion(
      idLokal: idLokal ?? this.idLokal,
      idLokalPelayaran: idLokalPelayaran ?? this.idLokalPelayaran,
      namaItem: namaItem ?? this.namaItem,
      kategori: kategori ?? this.kategori,
      status: status ?? this.status,
      alasanPengecualian: alasanPengecualian ?? this.alasanPengecualian,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idLokal.present) {
      map['id_lokal'] = Variable<String>(idLokal.value);
    }
    if (idLokalPelayaran.present) {
      map['id_lokal_pelayaran'] = Variable<String>(idLokalPelayaran.value);
    }
    if (namaItem.present) {
      map['nama_item'] = Variable<String>(namaItem.value);
    }
    if (kategori.present) {
      map['kategori'] = Variable<String>(kategori.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (alasanPengecualian.present) {
      map['alasan_pengecualian'] = Variable<String>(alasanPengecualian.value);
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<String>(
        $ChecklistTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistCompanion(')
          ..write('idLokal: $idLokal, ')
          ..write('idLokalPelayaran: $idLokalPelayaran, ')
          ..write('namaItem: $namaItem, ')
          ..write('kategori: $kategori, ')
          ..write('status: $status, ')
          ..write('alasanPengecualian: $alasanPengecualian, ')
          ..write('dihapusPada: $dihapusPada, ')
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
  late final $PersinggahanTable persinggahan = $PersinggahanTable(this);
  late final $JenisIkanTable jenisIkan = $JenisIkanTable(this);
  late final $TangkapanTable tangkapan = $TangkapanTable(this);
  late final $PenjualanTable penjualan = $PenjualanTable(this);
  late final $PerbekalanTable perbekalan = $PerbekalanTable(this);
  late final $BiayaTable biaya = $BiayaTable(this);
  late final $PerawatanTable perawatan = $PerawatanTable(this);
  late final $ChecklistTable checklist = $ChecklistTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    antreanSinkron,
    kapal,
    pelayaran,
    riwayat,
    persinggahan,
    jenisIkan,
    tangkapan,
    penjualan,
    perbekalan,
    biaya,
    perawatan,
    checklist,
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
typedef $$PersinggahanTableCreateCompanionBuilder =
    PersinggahanCompanion Function({
      Value<String?> idPersinggahan,
      required String idLokal,
      required String idLokalPelayaran,
      required String lokasi,
      required String tglTiba,
      Value<String?> tglBerangkat,
      Value<String?> catatan,
      Value<DateTime?> dihapusPada,
      Value<int> rowid,
    });
typedef $$PersinggahanTableUpdateCompanionBuilder =
    PersinggahanCompanion Function({
      Value<String?> idPersinggahan,
      Value<String> idLokal,
      Value<String> idLokalPelayaran,
      Value<String> lokasi,
      Value<String> tglTiba,
      Value<String?> tglBerangkat,
      Value<String?> catatan,
      Value<DateTime?> dihapusPada,
      Value<int> rowid,
    });

class $$PersinggahanTableFilterComposer
    extends Composer<_$DatabaseLokal, $PersinggahanTable> {
  $$PersinggahanTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idPersinggahan => $composableBuilder(
    column: $table.idPersinggahan,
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

  ColumnFilters<String> get lokasi => $composableBuilder(
    column: $table.lokasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tglTiba => $composableBuilder(
    column: $table.tglTiba,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tglBerangkat => $composableBuilder(
    column: $table.tglBerangkat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$PersinggahanTableOrderingComposer
    extends Composer<_$DatabaseLokal, $PersinggahanTable> {
  $$PersinggahanTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idPersinggahan => $composableBuilder(
    column: $table.idPersinggahan,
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

  ColumnOrderings<String> get lokasi => $composableBuilder(
    column: $table.lokasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tglTiba => $composableBuilder(
    column: $table.tglTiba,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tglBerangkat => $composableBuilder(
    column: $table.tglBerangkat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dihapusPada => $composableBuilder(
    column: $table.dihapusPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersinggahanTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $PersinggahanTable> {
  $$PersinggahanTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idPersinggahan => $composableBuilder(
    column: $table.idPersinggahan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lokasi =>
      $composableBuilder(column: $table.lokasi, builder: (column) => column);

  GeneratedColumn<String> get tglTiba =>
      $composableBuilder(column: $table.tglTiba, builder: (column) => column);

  GeneratedColumn<String> get tglBerangkat => $composableBuilder(
    column: $table.tglBerangkat,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => column,
      );
}

class $$PersinggahanTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $PersinggahanTable,
          DataPersinggahan,
          $$PersinggahanTableFilterComposer,
          $$PersinggahanTableOrderingComposer,
          $$PersinggahanTableAnnotationComposer,
          $$PersinggahanTableCreateCompanionBuilder,
          $$PersinggahanTableUpdateCompanionBuilder,
          (
            DataPersinggahan,
            BaseReferences<
              _$DatabaseLokal,
              $PersinggahanTable,
              DataPersinggahan
            >,
          ),
          DataPersinggahan,
          PrefetchHooks Function()
        > {
  $$PersinggahanTableTableManager(_$DatabaseLokal db, $PersinggahanTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersinggahanTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersinggahanTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersinggahanTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> idPersinggahan = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String> idLokalPelayaran = const Value.absent(),
                Value<String> lokasi = const Value.absent(),
                Value<String> tglTiba = const Value.absent(),
                Value<String?> tglBerangkat = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersinggahanCompanion(
                idPersinggahan: idPersinggahan,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                lokasi: lokasi,
                tglTiba: tglTiba,
                tglBerangkat: tglBerangkat,
                catatan: catatan,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> idPersinggahan = const Value.absent(),
                required String idLokal,
                required String idLokalPelayaran,
                required String lokasi,
                required String tglTiba,
                Value<String?> tglBerangkat = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersinggahanCompanion.insert(
                idPersinggahan: idPersinggahan,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                lokasi: lokasi,
                tglTiba: tglTiba,
                tglBerangkat: tglBerangkat,
                catatan: catatan,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersinggahanTable, DataPersinggahan>(table),
                  BaseReferences<
                    _$DatabaseLokal,
                    $PersinggahanTable,
                    DataPersinggahan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersinggahanTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $PersinggahanTable,
      DataPersinggahan,
      $$PersinggahanTableFilterComposer,
      $$PersinggahanTableOrderingComposer,
      $$PersinggahanTableAnnotationComposer,
      $$PersinggahanTableCreateCompanionBuilder,
      $$PersinggahanTableUpdateCompanionBuilder,
      (
        DataPersinggahan,
        BaseReferences<_$DatabaseLokal, $PersinggahanTable, DataPersinggahan>,
      ),
      DataPersinggahan,
      PrefetchHooks Function()
    >;
typedef $$JenisIkanTableCreateCompanionBuilder = JenisIkanCompanion Function({
  Value<String?> idJenis,
  required String idLokal,
  required String namaIkan,
  Value<String?> keterangan,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});
typedef $$JenisIkanTableUpdateCompanionBuilder = JenisIkanCompanion Function({
  Value<String?> idJenis,
  Value<String> idLokal,
  Value<String> namaIkan,
  Value<String?> keterangan,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});

class $$JenisIkanTableFilterComposer
    extends Composer<_$DatabaseLokal, $JenisIkanTable> {
  $$JenisIkanTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idJenis => $composableBuilder(
    column: $table.idJenis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaIkan => $composableBuilder(
    column: $table.namaIkan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$JenisIkanTableOrderingComposer
    extends Composer<_$DatabaseLokal, $JenisIkanTable> {
  $$JenisIkanTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idJenis => $composableBuilder(
    column: $table.idJenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaIkan => $composableBuilder(
    column: $table.namaIkan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dihapusPada => $composableBuilder(
    column: $table.dihapusPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JenisIkanTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $JenisIkanTable> {
  $$JenisIkanTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idJenis =>
      $composableBuilder(column: $table.idJenis, builder: (column) => column);

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get namaIkan =>
      $composableBuilder(column: $table.namaIkan, builder: (column) => column);

  GeneratedColumn<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => column,
      );
}

class $$JenisIkanTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $JenisIkanTable,
          DataJenisIkan,
          $$JenisIkanTableFilterComposer,
          $$JenisIkanTableOrderingComposer,
          $$JenisIkanTableAnnotationComposer,
          $$JenisIkanTableCreateCompanionBuilder,
          $$JenisIkanTableUpdateCompanionBuilder,
          (
            DataJenisIkan,
            BaseReferences<_$DatabaseLokal, $JenisIkanTable, DataJenisIkan>,
          ),
          DataJenisIkan,
          PrefetchHooks Function()
        > {
  $$JenisIkanTableTableManager(_$DatabaseLokal db, $JenisIkanTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JenisIkanTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JenisIkanTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JenisIkanTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> idJenis = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String> namaIkan = const Value.absent(),
                Value<String?> keterangan = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JenisIkanCompanion(
                idJenis: idJenis,
                idLokal: idLokal,
                namaIkan: namaIkan,
                keterangan: keterangan,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> idJenis = const Value.absent(),
                required String idLokal,
                required String namaIkan,
                Value<String?> keterangan = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JenisIkanCompanion.insert(
                idJenis: idJenis,
                idLokal: idLokal,
                namaIkan: namaIkan,
                keterangan: keterangan,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JenisIkanTable, DataJenisIkan>(table),
                  BaseReferences<
                    _$DatabaseLokal,
                    $JenisIkanTable,
                    DataJenisIkan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JenisIkanTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $JenisIkanTable,
      DataJenisIkan,
      $$JenisIkanTableFilterComposer,
      $$JenisIkanTableOrderingComposer,
      $$JenisIkanTableAnnotationComposer,
      $$JenisIkanTableCreateCompanionBuilder,
      $$JenisIkanTableUpdateCompanionBuilder,
      (
        DataJenisIkan,
        BaseReferences<_$DatabaseLokal, $JenisIkanTable, DataJenisIkan>,
      ),
      DataJenisIkan,
      PrefetchHooks Function()
    >;
typedef $$TangkapanTableCreateCompanionBuilder = TangkapanCompanion Function({
  Value<String?> idTangkapan,
  required String idLokal,
  required String idLokalPelayaran,
  required String idLokalJenis,
  required String tanggal,
  Value<String?> lokasiPerairan,
  required int beratX100,
  required String namaIkan,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});
typedef $$TangkapanTableUpdateCompanionBuilder = TangkapanCompanion Function({
  Value<String?> idTangkapan,
  Value<String> idLokal,
  Value<String> idLokalPelayaran,
  Value<String> idLokalJenis,
  Value<String> tanggal,
  Value<String?> lokasiPerairan,
  Value<int> beratX100,
  Value<String> namaIkan,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});

class $$TangkapanTableFilterComposer
    extends Composer<_$DatabaseLokal, $TangkapanTable> {
  $$TangkapanTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idTangkapan => $composableBuilder(
    column: $table.idTangkapan,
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

  ColumnFilters<String> get idLokalJenis => $composableBuilder(
    column: $table.idLokalJenis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lokasiPerairan => $composableBuilder(
    column: $table.lokasiPerairan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get beratX100 => $composableBuilder(
    column: $table.beratX100,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaIkan => $composableBuilder(
    column: $table.namaIkan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$TangkapanTableOrderingComposer
    extends Composer<_$DatabaseLokal, $TangkapanTable> {
  $$TangkapanTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idTangkapan => $composableBuilder(
    column: $table.idTangkapan,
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

  ColumnOrderings<String> get idLokalJenis => $composableBuilder(
    column: $table.idLokalJenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lokasiPerairan => $composableBuilder(
    column: $table.lokasiPerairan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get beratX100 => $composableBuilder(
    column: $table.beratX100,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaIkan => $composableBuilder(
    column: $table.namaIkan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dihapusPada => $composableBuilder(
    column: $table.dihapusPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TangkapanTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $TangkapanTable> {
  $$TangkapanTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idTangkapan => $composableBuilder(
    column: $table.idTangkapan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokalJenis => $composableBuilder(
    column: $table.idLokalJenis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get lokasiPerairan => $composableBuilder(
    column: $table.lokasiPerairan,
    builder: (column) => column,
  );

  GeneratedColumn<int> get beratX100 =>
      $composableBuilder(column: $table.beratX100, builder: (column) => column);

  GeneratedColumn<String> get namaIkan =>
      $composableBuilder(column: $table.namaIkan, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => column,
      );
}

class $$TangkapanTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $TangkapanTable,
          DataTangkapan,
          $$TangkapanTableFilterComposer,
          $$TangkapanTableOrderingComposer,
          $$TangkapanTableAnnotationComposer,
          $$TangkapanTableCreateCompanionBuilder,
          $$TangkapanTableUpdateCompanionBuilder,
          (
            DataTangkapan,
            BaseReferences<_$DatabaseLokal, $TangkapanTable, DataTangkapan>,
          ),
          DataTangkapan,
          PrefetchHooks Function()
        > {
  $$TangkapanTableTableManager(_$DatabaseLokal db, $TangkapanTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TangkapanTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TangkapanTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TangkapanTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> idTangkapan = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String> idLokalPelayaran = const Value.absent(),
                Value<String> idLokalJenis = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<String?> lokasiPerairan = const Value.absent(),
                Value<int> beratX100 = const Value.absent(),
                Value<String> namaIkan = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TangkapanCompanion(
                idTangkapan: idTangkapan,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                idLokalJenis: idLokalJenis,
                tanggal: tanggal,
                lokasiPerairan: lokasiPerairan,
                beratX100: beratX100,
                namaIkan: namaIkan,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> idTangkapan = const Value.absent(),
                required String idLokal,
                required String idLokalPelayaran,
                required String idLokalJenis,
                required String tanggal,
                Value<String?> lokasiPerairan = const Value.absent(),
                required int beratX100,
                required String namaIkan,
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TangkapanCompanion.insert(
                idTangkapan: idTangkapan,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                idLokalJenis: idLokalJenis,
                tanggal: tanggal,
                lokasiPerairan: lokasiPerairan,
                beratX100: beratX100,
                namaIkan: namaIkan,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TangkapanTable, DataTangkapan>(table),
                  BaseReferences<
                    _$DatabaseLokal,
                    $TangkapanTable,
                    DataTangkapan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TangkapanTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $TangkapanTable,
      DataTangkapan,
      $$TangkapanTableFilterComposer,
      $$TangkapanTableOrderingComposer,
      $$TangkapanTableAnnotationComposer,
      $$TangkapanTableCreateCompanionBuilder,
      $$TangkapanTableUpdateCompanionBuilder,
      (
        DataTangkapan,
        BaseReferences<_$DatabaseLokal, $TangkapanTable, DataTangkapan>,
      ),
      DataTangkapan,
      PrefetchHooks Function()
    >;
typedef $$PenjualanTableCreateCompanionBuilder = PenjualanCompanion Function({
  Value<String?> idPenjualan,
  required String idLokal,
  required String idLokalPelayaran,
  required String idLokalJenis,
  Value<String?> idLokalPersinggahan,
  required String tanggal,
  required String lokasi,
  required int jumlahX100,
  required int hargaPerKg,
  Value<String?> pembeli,
  required String namaIkan,
  Value<int?> totalHarga,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});
typedef $$PenjualanTableUpdateCompanionBuilder = PenjualanCompanion Function({
  Value<String?> idPenjualan,
  Value<String> idLokal,
  Value<String> idLokalPelayaran,
  Value<String> idLokalJenis,
  Value<String?> idLokalPersinggahan,
  Value<String> tanggal,
  Value<String> lokasi,
  Value<int> jumlahX100,
  Value<int> hargaPerKg,
  Value<String?> pembeli,
  Value<String> namaIkan,
  Value<int?> totalHarga,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});

class $$PenjualanTableFilterComposer
    extends Composer<_$DatabaseLokal, $PenjualanTable> {
  $$PenjualanTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idPenjualan => $composableBuilder(
    column: $table.idPenjualan,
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

  ColumnFilters<String> get idLokalJenis => $composableBuilder(
    column: $table.idLokalJenis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idLokalPersinggahan => $composableBuilder(
    column: $table.idLokalPersinggahan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lokasi => $composableBuilder(
    column: $table.lokasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlahX100 => $composableBuilder(
    column: $table.jumlahX100,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hargaPerKg => $composableBuilder(
    column: $table.hargaPerKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pembeli => $composableBuilder(
    column: $table.pembeli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaIkan => $composableBuilder(
    column: $table.namaIkan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalHarga => $composableBuilder(
    column: $table.totalHarga,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$PenjualanTableOrderingComposer
    extends Composer<_$DatabaseLokal, $PenjualanTable> {
  $$PenjualanTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idPenjualan => $composableBuilder(
    column: $table.idPenjualan,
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

  ColumnOrderings<String> get idLokalJenis => $composableBuilder(
    column: $table.idLokalJenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idLokalPersinggahan => $composableBuilder(
    column: $table.idLokalPersinggahan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lokasi => $composableBuilder(
    column: $table.lokasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlahX100 => $composableBuilder(
    column: $table.jumlahX100,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hargaPerKg => $composableBuilder(
    column: $table.hargaPerKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pembeli => $composableBuilder(
    column: $table.pembeli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaIkan => $composableBuilder(
    column: $table.namaIkan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalHarga => $composableBuilder(
    column: $table.totalHarga,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dihapusPada => $composableBuilder(
    column: $table.dihapusPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PenjualanTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $PenjualanTable> {
  $$PenjualanTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idPenjualan => $composableBuilder(
    column: $table.idPenjualan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokalJenis => $composableBuilder(
    column: $table.idLokalJenis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokalPersinggahan => $composableBuilder(
    column: $table.idLokalPersinggahan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get lokasi =>
      $composableBuilder(column: $table.lokasi, builder: (column) => column);

  GeneratedColumn<int> get jumlahX100 => $composableBuilder(
    column: $table.jumlahX100,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hargaPerKg => $composableBuilder(
    column: $table.hargaPerKg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pembeli =>
      $composableBuilder(column: $table.pembeli, builder: (column) => column);

  GeneratedColumn<String> get namaIkan =>
      $composableBuilder(column: $table.namaIkan, builder: (column) => column);

  GeneratedColumn<int> get totalHarga => $composableBuilder(
    column: $table.totalHarga,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => column,
      );
}

class $$PenjualanTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $PenjualanTable,
          DataPenjualan,
          $$PenjualanTableFilterComposer,
          $$PenjualanTableOrderingComposer,
          $$PenjualanTableAnnotationComposer,
          $$PenjualanTableCreateCompanionBuilder,
          $$PenjualanTableUpdateCompanionBuilder,
          (
            DataPenjualan,
            BaseReferences<_$DatabaseLokal, $PenjualanTable, DataPenjualan>,
          ),
          DataPenjualan,
          PrefetchHooks Function()
        > {
  $$PenjualanTableTableManager(_$DatabaseLokal db, $PenjualanTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PenjualanTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PenjualanTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PenjualanTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> idPenjualan = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String> idLokalPelayaran = const Value.absent(),
                Value<String> idLokalJenis = const Value.absent(),
                Value<String?> idLokalPersinggahan = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<String> lokasi = const Value.absent(),
                Value<int> jumlahX100 = const Value.absent(),
                Value<int> hargaPerKg = const Value.absent(),
                Value<String?> pembeli = const Value.absent(),
                Value<String> namaIkan = const Value.absent(),
                Value<int?> totalHarga = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PenjualanCompanion(
                idPenjualan: idPenjualan,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                idLokalJenis: idLokalJenis,
                idLokalPersinggahan: idLokalPersinggahan,
                tanggal: tanggal,
                lokasi: lokasi,
                jumlahX100: jumlahX100,
                hargaPerKg: hargaPerKg,
                pembeli: pembeli,
                namaIkan: namaIkan,
                totalHarga: totalHarga,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> idPenjualan = const Value.absent(),
                required String idLokal,
                required String idLokalPelayaran,
                required String idLokalJenis,
                Value<String?> idLokalPersinggahan = const Value.absent(),
                required String tanggal,
                required String lokasi,
                required int jumlahX100,
                required int hargaPerKg,
                Value<String?> pembeli = const Value.absent(),
                required String namaIkan,
                Value<int?> totalHarga = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PenjualanCompanion.insert(
                idPenjualan: idPenjualan,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                idLokalJenis: idLokalJenis,
                idLokalPersinggahan: idLokalPersinggahan,
                tanggal: tanggal,
                lokasi: lokasi,
                jumlahX100: jumlahX100,
                hargaPerKg: hargaPerKg,
                pembeli: pembeli,
                namaIkan: namaIkan,
                totalHarga: totalHarga,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PenjualanTable, DataPenjualan>(table),
                  BaseReferences<
                    _$DatabaseLokal,
                    $PenjualanTable,
                    DataPenjualan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PenjualanTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $PenjualanTable,
      DataPenjualan,
      $$PenjualanTableFilterComposer,
      $$PenjualanTableOrderingComposer,
      $$PenjualanTableAnnotationComposer,
      $$PenjualanTableCreateCompanionBuilder,
      $$PenjualanTableUpdateCompanionBuilder,
      (
        DataPenjualan,
        BaseReferences<_$DatabaseLokal, $PenjualanTable, DataPenjualan>,
      ),
      DataPenjualan,
      PrefetchHooks Function()
    >;
typedef $$PerbekalanTableCreateCompanionBuilder = PerbekalanCompanion Function({
  Value<String?> idPerbekalan,
  required String idLokal,
  required String namaItem,
  required String kategori,
  required String satuan,
  required int stokMinimumX100,
  required int stokX100,
  Value<String?> catatanPenyesuaian,
  Value<String?> diubahOleh,
  Value<DateTime?> diubahPada,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});
typedef $$PerbekalanTableUpdateCompanionBuilder = PerbekalanCompanion Function({
  Value<String?> idPerbekalan,
  Value<String> idLokal,
  Value<String> namaItem,
  Value<String> kategori,
  Value<String> satuan,
  Value<int> stokMinimumX100,
  Value<int> stokX100,
  Value<String?> catatanPenyesuaian,
  Value<String?> diubahOleh,
  Value<DateTime?> diubahPada,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});

class $$PerbekalanTableFilterComposer
    extends Composer<_$DatabaseLokal, $PerbekalanTable> {
  $$PerbekalanTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idPerbekalan => $composableBuilder(
    column: $table.idPerbekalan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaItem => $composableBuilder(
    column: $table.namaItem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get satuan => $composableBuilder(
    column: $table.satuan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stokMinimumX100 => $composableBuilder(
    column: $table.stokMinimumX100,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stokX100 => $composableBuilder(
    column: $table.stokX100,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatanPenyesuaian => $composableBuilder(
    column: $table.catatanPenyesuaian,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diubahOleh => $composableBuilder(
    column: $table.diubahOleh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get diubahPada =>
      $composableBuilder(
        column: $table.diubahPada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$PerbekalanTableOrderingComposer
    extends Composer<_$DatabaseLokal, $PerbekalanTable> {
  $$PerbekalanTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idPerbekalan => $composableBuilder(
    column: $table.idPerbekalan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaItem => $composableBuilder(
    column: $table.namaItem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get satuan => $composableBuilder(
    column: $table.satuan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stokMinimumX100 => $composableBuilder(
    column: $table.stokMinimumX100,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stokX100 => $composableBuilder(
    column: $table.stokX100,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatanPenyesuaian => $composableBuilder(
    column: $table.catatanPenyesuaian,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diubahOleh => $composableBuilder(
    column: $table.diubahOleh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diubahPada => $composableBuilder(
    column: $table.diubahPada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dihapusPada => $composableBuilder(
    column: $table.dihapusPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PerbekalanTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $PerbekalanTable> {
  $$PerbekalanTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idPerbekalan => $composableBuilder(
    column: $table.idPerbekalan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get namaItem =>
      $composableBuilder(column: $table.namaItem, builder: (column) => column);

  GeneratedColumn<String> get kategori =>
      $composableBuilder(column: $table.kategori, builder: (column) => column);

  GeneratedColumn<String> get satuan =>
      $composableBuilder(column: $table.satuan, builder: (column) => column);

  GeneratedColumn<int> get stokMinimumX100 => $composableBuilder(
    column: $table.stokMinimumX100,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stokX100 =>
      $composableBuilder(column: $table.stokX100, builder: (column) => column);

  GeneratedColumn<String> get catatanPenyesuaian => $composableBuilder(
    column: $table.catatanPenyesuaian,
    builder: (column) => column,
  );

  GeneratedColumn<String> get diubahOleh => $composableBuilder(
    column: $table.diubahOleh,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get diubahPada =>
      $composableBuilder(
        column: $table.diubahPada,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => column,
      );
}

class $$PerbekalanTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $PerbekalanTable,
          DataPerbekalan,
          $$PerbekalanTableFilterComposer,
          $$PerbekalanTableOrderingComposer,
          $$PerbekalanTableAnnotationComposer,
          $$PerbekalanTableCreateCompanionBuilder,
          $$PerbekalanTableUpdateCompanionBuilder,
          (
            DataPerbekalan,
            BaseReferences<_$DatabaseLokal, $PerbekalanTable, DataPerbekalan>,
          ),
          DataPerbekalan,
          PrefetchHooks Function()
        > {
  $$PerbekalanTableTableManager(_$DatabaseLokal db, $PerbekalanTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerbekalanTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerbekalanTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerbekalanTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> idPerbekalan = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String> namaItem = const Value.absent(),
                Value<String> kategori = const Value.absent(),
                Value<String> satuan = const Value.absent(),
                Value<int> stokMinimumX100 = const Value.absent(),
                Value<int> stokX100 = const Value.absent(),
                Value<String?> catatanPenyesuaian = const Value.absent(),
                Value<String?> diubahOleh = const Value.absent(),
                Value<DateTime?> diubahPada = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerbekalanCompanion(
                idPerbekalan: idPerbekalan,
                idLokal: idLokal,
                namaItem: namaItem,
                kategori: kategori,
                satuan: satuan,
                stokMinimumX100: stokMinimumX100,
                stokX100: stokX100,
                catatanPenyesuaian: catatanPenyesuaian,
                diubahOleh: diubahOleh,
                diubahPada: diubahPada,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> idPerbekalan = const Value.absent(),
                required String idLokal,
                required String namaItem,
                required String kategori,
                required String satuan,
                required int stokMinimumX100,
                required int stokX100,
                Value<String?> catatanPenyesuaian = const Value.absent(),
                Value<String?> diubahOleh = const Value.absent(),
                Value<DateTime?> diubahPada = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerbekalanCompanion.insert(
                idPerbekalan: idPerbekalan,
                idLokal: idLokal,
                namaItem: namaItem,
                kategori: kategori,
                satuan: satuan,
                stokMinimumX100: stokMinimumX100,
                stokX100: stokX100,
                catatanPenyesuaian: catatanPenyesuaian,
                diubahOleh: diubahOleh,
                diubahPada: diubahPada,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PerbekalanTable, DataPerbekalan>(table),
                  BaseReferences<
                    _$DatabaseLokal,
                    $PerbekalanTable,
                    DataPerbekalan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PerbekalanTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $PerbekalanTable,
      DataPerbekalan,
      $$PerbekalanTableFilterComposer,
      $$PerbekalanTableOrderingComposer,
      $$PerbekalanTableAnnotationComposer,
      $$PerbekalanTableCreateCompanionBuilder,
      $$PerbekalanTableUpdateCompanionBuilder,
      (
        DataPerbekalan,
        BaseReferences<_$DatabaseLokal, $PerbekalanTable, DataPerbekalan>,
      ),
      DataPerbekalan,
      PrefetchHooks Function()
    >;
typedef $$BiayaTableCreateCompanionBuilder = BiayaCompanion Function({
  Value<String?> idBiaya,
  required String idLokal,
  Value<String?> idLokalPelayaran,
  required String kategori,
  required String tanggal,
  required int jumlah,
  Value<String?> keterangan,
  Value<String?> idLokalPerbekalan,
  Value<int?> kuantitasX100,
  Value<int?> hargaSatuan,
  Value<String?> pemasok,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});
typedef $$BiayaTableUpdateCompanionBuilder = BiayaCompanion Function({
  Value<String?> idBiaya,
  Value<String> idLokal,
  Value<String?> idLokalPelayaran,
  Value<String> kategori,
  Value<String> tanggal,
  Value<int> jumlah,
  Value<String?> keterangan,
  Value<String?> idLokalPerbekalan,
  Value<int?> kuantitasX100,
  Value<int?> hargaSatuan,
  Value<String?> pemasok,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});

class $$BiayaTableFilterComposer
    extends Composer<_$DatabaseLokal, $BiayaTable> {
  $$BiayaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idBiaya => $composableBuilder(
    column: $table.idBiaya,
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

  ColumnFilters<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idLokalPerbekalan => $composableBuilder(
    column: $table.idLokalPerbekalan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kuantitasX100 => $composableBuilder(
    column: $table.kuantitasX100,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hargaSatuan => $composableBuilder(
    column: $table.hargaSatuan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pemasok => $composableBuilder(
    column: $table.pemasok,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$BiayaTableOrderingComposer
    extends Composer<_$DatabaseLokal, $BiayaTable> {
  $$BiayaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idBiaya => $composableBuilder(
    column: $table.idBiaya,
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

  ColumnOrderings<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idLokalPerbekalan => $composableBuilder(
    column: $table.idLokalPerbekalan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kuantitasX100 => $composableBuilder(
    column: $table.kuantitasX100,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hargaSatuan => $composableBuilder(
    column: $table.hargaSatuan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pemasok => $composableBuilder(
    column: $table.pemasok,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dihapusPada => $composableBuilder(
    column: $table.dihapusPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BiayaTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $BiayaTable> {
  $$BiayaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idBiaya =>
      $composableBuilder(column: $table.idBiaya, builder: (column) => column);

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kategori =>
      $composableBuilder(column: $table.kategori, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<int> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokalPerbekalan => $composableBuilder(
    column: $table.idLokalPerbekalan,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kuantitasX100 => $composableBuilder(
    column: $table.kuantitasX100,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hargaSatuan => $composableBuilder(
    column: $table.hargaSatuan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pemasok =>
      $composableBuilder(column: $table.pemasok, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => column,
      );
}

class $$BiayaTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $BiayaTable,
          DataBiaya,
          $$BiayaTableFilterComposer,
          $$BiayaTableOrderingComposer,
          $$BiayaTableAnnotationComposer,
          $$BiayaTableCreateCompanionBuilder,
          $$BiayaTableUpdateCompanionBuilder,
          (DataBiaya, BaseReferences<_$DatabaseLokal, $BiayaTable, DataBiaya>),
          DataBiaya,
          PrefetchHooks Function()
        > {
  $$BiayaTableTableManager(_$DatabaseLokal db, $BiayaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BiayaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BiayaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BiayaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> idBiaya = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String?> idLokalPelayaran = const Value.absent(),
                Value<String> kategori = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<int> jumlah = const Value.absent(),
                Value<String?> keterangan = const Value.absent(),
                Value<String?> idLokalPerbekalan = const Value.absent(),
                Value<int?> kuantitasX100 = const Value.absent(),
                Value<int?> hargaSatuan = const Value.absent(),
                Value<String?> pemasok = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BiayaCompanion(
                idBiaya: idBiaya,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                kategori: kategori,
                tanggal: tanggal,
                jumlah: jumlah,
                keterangan: keterangan,
                idLokalPerbekalan: idLokalPerbekalan,
                kuantitasX100: kuantitasX100,
                hargaSatuan: hargaSatuan,
                pemasok: pemasok,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> idBiaya = const Value.absent(),
                required String idLokal,
                Value<String?> idLokalPelayaran = const Value.absent(),
                required String kategori,
                required String tanggal,
                required int jumlah,
                Value<String?> keterangan = const Value.absent(),
                Value<String?> idLokalPerbekalan = const Value.absent(),
                Value<int?> kuantitasX100 = const Value.absent(),
                Value<int?> hargaSatuan = const Value.absent(),
                Value<String?> pemasok = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BiayaCompanion.insert(
                idBiaya: idBiaya,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                kategori: kategori,
                tanggal: tanggal,
                jumlah: jumlah,
                keterangan: keterangan,
                idLokalPerbekalan: idLokalPerbekalan,
                kuantitasX100: kuantitasX100,
                hargaSatuan: hargaSatuan,
                pemasok: pemasok,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BiayaTable, DataBiaya>(table),
                  BaseReferences<_$DatabaseLokal, $BiayaTable, DataBiaya>(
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

typedef $$BiayaTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $BiayaTable,
      DataBiaya,
      $$BiayaTableFilterComposer,
      $$BiayaTableOrderingComposer,
      $$BiayaTableAnnotationComposer,
      $$BiayaTableCreateCompanionBuilder,
      $$BiayaTableUpdateCompanionBuilder,
      (DataBiaya, BaseReferences<_$DatabaseLokal, $BiayaTable, DataBiaya>),
      DataBiaya,
      PrefetchHooks Function()
    >;
typedef $$PerawatanTableCreateCompanionBuilder = PerawatanCompanion Function({
  Value<String?> idPerawatan,
  required String idLokal,
  Value<String?> idLokalPelayaran,
  required String jenis,
  required String tanggal,
  required String deskripsi,
  required int biaya,
  required String status,
  Value<String?> jadwalBerikutnya,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});
typedef $$PerawatanTableUpdateCompanionBuilder = PerawatanCompanion Function({
  Value<String?> idPerawatan,
  Value<String> idLokal,
  Value<String?> idLokalPelayaran,
  Value<String> jenis,
  Value<String> tanggal,
  Value<String> deskripsi,
  Value<int> biaya,
  Value<String> status,
  Value<String?> jadwalBerikutnya,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});

class $$PerawatanTableFilterComposer
    extends Composer<_$DatabaseLokal, $PerawatanTable> {
  $$PerawatanTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idPerawatan => $composableBuilder(
    column: $table.idPerawatan,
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

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deskripsi => $composableBuilder(
    column: $table.deskripsi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get biaya => $composableBuilder(
    column: $table.biaya,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jadwalBerikutnya => $composableBuilder(
    column: $table.jadwalBerikutnya,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$PerawatanTableOrderingComposer
    extends Composer<_$DatabaseLokal, $PerawatanTable> {
  $$PerawatanTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idPerawatan => $composableBuilder(
    column: $table.idPerawatan,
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

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deskripsi => $composableBuilder(
    column: $table.deskripsi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get biaya => $composableBuilder(
    column: $table.biaya,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jadwalBerikutnya => $composableBuilder(
    column: $table.jadwalBerikutnya,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dihapusPada => $composableBuilder(
    column: $table.dihapusPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PerawatanTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $PerawatanTable> {
  $$PerawatanTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idPerawatan => $composableBuilder(
    column: $table.idPerawatan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jenis =>
      $composableBuilder(column: $table.jenis, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get deskripsi =>
      $composableBuilder(column: $table.deskripsi, builder: (column) => column);

  GeneratedColumn<int> get biaya =>
      $composableBuilder(column: $table.biaya, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get jadwalBerikutnya => $composableBuilder(
    column: $table.jadwalBerikutnya,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => column,
      );
}

class $$PerawatanTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $PerawatanTable,
          DataPerawatan,
          $$PerawatanTableFilterComposer,
          $$PerawatanTableOrderingComposer,
          $$PerawatanTableAnnotationComposer,
          $$PerawatanTableCreateCompanionBuilder,
          $$PerawatanTableUpdateCompanionBuilder,
          (
            DataPerawatan,
            BaseReferences<_$DatabaseLokal, $PerawatanTable, DataPerawatan>,
          ),
          DataPerawatan,
          PrefetchHooks Function()
        > {
  $$PerawatanTableTableManager(_$DatabaseLokal db, $PerawatanTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerawatanTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerawatanTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerawatanTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> idPerawatan = const Value.absent(),
                Value<String> idLokal = const Value.absent(),
                Value<String?> idLokalPelayaran = const Value.absent(),
                Value<String> jenis = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<String> deskripsi = const Value.absent(),
                Value<int> biaya = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> jadwalBerikutnya = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerawatanCompanion(
                idPerawatan: idPerawatan,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                jenis: jenis,
                tanggal: tanggal,
                deskripsi: deskripsi,
                biaya: biaya,
                status: status,
                jadwalBerikutnya: jadwalBerikutnya,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> idPerawatan = const Value.absent(),
                required String idLokal,
                Value<String?> idLokalPelayaran = const Value.absent(),
                required String jenis,
                required String tanggal,
                required String deskripsi,
                required int biaya,
                required String status,
                Value<String?> jadwalBerikutnya = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerawatanCompanion.insert(
                idPerawatan: idPerawatan,
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                jenis: jenis,
                tanggal: tanggal,
                deskripsi: deskripsi,
                biaya: biaya,
                status: status,
                jadwalBerikutnya: jadwalBerikutnya,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PerawatanTable, DataPerawatan>(table),
                  BaseReferences<
                    _$DatabaseLokal,
                    $PerawatanTable,
                    DataPerawatan
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PerawatanTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $PerawatanTable,
      DataPerawatan,
      $$PerawatanTableFilterComposer,
      $$PerawatanTableOrderingComposer,
      $$PerawatanTableAnnotationComposer,
      $$PerawatanTableCreateCompanionBuilder,
      $$PerawatanTableUpdateCompanionBuilder,
      (
        DataPerawatan,
        BaseReferences<_$DatabaseLokal, $PerawatanTable, DataPerawatan>,
      ),
      DataPerawatan,
      PrefetchHooks Function()
    >;
typedef $$ChecklistTableCreateCompanionBuilder = ChecklistCompanion Function({
  required String idLokal,
  required String idLokalPelayaran,
  required String namaItem,
  required String kategori,
  required String status,
  Value<String?> alasanPengecualian,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});
typedef $$ChecklistTableUpdateCompanionBuilder = ChecklistCompanion Function({
  Value<String> idLokal,
  Value<String> idLokalPelayaran,
  Value<String> namaItem,
  Value<String> kategori,
  Value<String> status,
  Value<String?> alasanPengecualian,
  Value<DateTime?> dihapusPada,
  Value<int> rowid,
});

class $$ChecklistTableFilterComposer
    extends Composer<_$DatabaseLokal, $ChecklistTable> {
  $$ChecklistTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaItem => $composableBuilder(
    column: $table.namaItem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alasanPengecualian => $composableBuilder(
    column: $table.alasanPengecualian,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ChecklistTableOrderingComposer
    extends Composer<_$DatabaseLokal, $ChecklistTable> {
  $$ChecklistTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idLokal => $composableBuilder(
    column: $table.idLokal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaItem => $composableBuilder(
    column: $table.namaItem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alasanPengecualian => $composableBuilder(
    column: $table.alasanPengecualian,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dihapusPada => $composableBuilder(
    column: $table.dihapusPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChecklistTableAnnotationComposer
    extends Composer<_$DatabaseLokal, $ChecklistTable> {
  $$ChecklistTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idLokal =>
      $composableBuilder(column: $table.idLokal, builder: (column) => column);

  GeneratedColumn<String> get idLokalPelayaran => $composableBuilder(
    column: $table.idLokalPelayaran,
    builder: (column) => column,
  );

  GeneratedColumn<String> get namaItem =>
      $composableBuilder(column: $table.namaItem, builder: (column) => column);

  GeneratedColumn<String> get kategori =>
      $composableBuilder(column: $table.kategori, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get alasanPengecualian => $composableBuilder(
    column: $table.alasanPengecualian,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, String> get dihapusPada =>
      $composableBuilder(
        column: $table.dihapusPada,
        builder: (column) => column,
      );
}

class $$ChecklistTableTableManager
    extends
        RootTableManager<
          _$DatabaseLokal,
          $ChecklistTable,
          DataChecklist,
          $$ChecklistTableFilterComposer,
          $$ChecklistTableOrderingComposer,
          $$ChecklistTableAnnotationComposer,
          $$ChecklistTableCreateCompanionBuilder,
          $$ChecklistTableUpdateCompanionBuilder,
          (
            DataChecklist,
            BaseReferences<_$DatabaseLokal, $ChecklistTable, DataChecklist>,
          ),
          DataChecklist,
          PrefetchHooks Function()
        > {
  $$ChecklistTableTableManager(_$DatabaseLokal db, $ChecklistTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChecklistTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChecklistTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChecklistTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> idLokal = const Value.absent(),
                Value<String> idLokalPelayaran = const Value.absent(),
                Value<String> namaItem = const Value.absent(),
                Value<String> kategori = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> alasanPengecualian = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistCompanion(
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                namaItem: namaItem,
                kategori: kategori,
                status: status,
                alasanPengecualian: alasanPengecualian,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idLokal,
                required String idLokalPelayaran,
                required String namaItem,
                required String kategori,
                required String status,
                Value<String?> alasanPengecualian = const Value.absent(),
                Value<DateTime?> dihapusPada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistCompanion.insert(
                idLokal: idLokal,
                idLokalPelayaran: idLokalPelayaran,
                namaItem: namaItem,
                kategori: kategori,
                status: status,
                alasanPengecualian: alasanPengecualian,
                dihapusPada: dihapusPada,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChecklistTable, DataChecklist>(table),
                  BaseReferences<
                    _$DatabaseLokal,
                    $ChecklistTable,
                    DataChecklist
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChecklistTableProcessedTableManager =
    ProcessedTableManager<
      _$DatabaseLokal,
      $ChecklistTable,
      DataChecklist,
      $$ChecklistTableFilterComposer,
      $$ChecklistTableOrderingComposer,
      $$ChecklistTableAnnotationComposer,
      $$ChecklistTableCreateCompanionBuilder,
      $$ChecklistTableUpdateCompanionBuilder,
      (
        DataChecklist,
        BaseReferences<_$DatabaseLokal, $ChecklistTable, DataChecklist>,
      ),
      DataChecklist,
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
  $$PersinggahanTableTableManager get persinggahan =>
      $$PersinggahanTableTableManager(_db, _db.persinggahan);
  $$JenisIkanTableTableManager get jenisIkan =>
      $$JenisIkanTableTableManager(_db, _db.jenisIkan);
  $$TangkapanTableTableManager get tangkapan =>
      $$TangkapanTableTableManager(_db, _db.tangkapan);
  $$PenjualanTableTableManager get penjualan =>
      $$PenjualanTableTableManager(_db, _db.penjualan);
  $$PerbekalanTableTableManager get perbekalan =>
      $$PerbekalanTableTableManager(_db, _db.perbekalan);
  $$BiayaTableTableManager get biaya =>
      $$BiayaTableTableManager(_db, _db.biaya);
  $$PerawatanTableTableManager get perawatan =>
      $$PerawatanTableTableManager(_db, _db.perawatan);
  $$ChecklistTableTableManager get checklist =>
      $$ChecklistTableTableManager(_db, _db.checklist);
}
