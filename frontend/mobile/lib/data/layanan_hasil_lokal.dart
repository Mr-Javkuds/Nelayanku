import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../app/peran.dart';
import '../fitur/hasil/hasil.dart';
import 'database_lokal.dart';
import 'sesi.dart';
import 'stok_ikan_lokal.dart';
import 'tabel_antrean_sinkron.dart';

/// Tangkapan dan penjualan di database lokal (SRS-F08, SRS-F09, SRS-F16).
///
/// Tiap perubahan memeriksa aturan, menulis data, dan mengantre sinkron dalam
/// satu transaksi, sehingga yang ditolak tidak mengubah apa pun.
class LayananHasilLokal implements LayananHasil {
  LayananHasilLokal(this._db, this._sesi);

  final DatabaseLokal _db;

  /// Menentukan kapal dan peran (SYS-AUTH-3).
  final Sesi _sesi;

  @override
  Future<IsiHasil> muat() async {
    _pastikanNelayan();
    final pelayaran = await _cariBerlayar();
    final jenis = await _muatJenis();
    final tangkapan = pelayaran == null
        ? <DataTangkapan>[]
        : await (_db.select(_db.tangkapan)..where(
                (t) =>
                    t.idLokalPelayaran.equals(pelayaran.idLokal) &
                    t.dihapusPada.isNull(),
              ))
              .get();
    final penjualan = pelayaran == null
        ? <DataPenjualan>[]
        : await _muatPenjualan(pelayaran.idLokal);
    final singgah = pelayaran == null
        ? <DataPersinggahan>[]
        : await (_db.select(_db.persinggahan)
                ..where(
                  (t) =>
                      t.idLokalPelayaran.equals(pelayaran.idLokal) &
                      t.dihapusPada.isNull(),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.tglTiba)]))
              .get();

    return (
      waktuBerangkat: pelayaran?.waktuBerangkat,
      jenis: [
        for (final satu in jenis)
          (
            idLokal: satu.idLokal,
            namaIkan: satu.namaIkan,
            keterangan: satu.keterangan,
          ),
      ],
      tangkapan: [
        for (final satu in tangkapan)
          (
            idLokal: satu.idLokal,
            namaIkan: satu.namaIkan,
            isian: (
              idJenis: satu.idLokalJenis,
              tanggal: DateTime.parse(satu.tanggal),
              lokasiPerairan: satu.lokasiPerairan,
              beratX100: satu.beratX100,
            ),
          ),
      ],
      penjualan: [
        for (final satu in penjualan)
          (
            idLokal: satu.idLokal,
            namaIkan: satu.namaIkan,
            isian: (
              idJenis: satu.idLokalJenis,
              idPersinggahan: satu.idLokalPersinggahan,
              tanggal: DateTime.parse(satu.tanggal),
              lokasi: satu.lokasi,
              jumlahX100: satu.jumlahX100,
              hargaPerKg: satu.hargaPerKg,
              pembeli: satu.pembeli,
            ),
          ),
      ],
      persinggahan: [
        for (final satu in singgah)
          (idLokal: satu.idLokal, lokasi: satu.lokasi),
      ],
    );
  }

  /// Jenis ikan boleh dikelola kapan saja, tidak harus saat Berlayar.
  @override
  Future<String> tambahJenis({required String nama, String? keterangan}) =>
      _simpanJenis(null, nama: nama, keterangan: keterangan);

  @override
  Future<void> ubahJenis(
    String idLokal, {
    required String nama,
    String? keterangan,
  }) => _simpanJenis(idLokal, nama: nama, keterangan: keterangan);

  @override
  Future<void> hapusJenis(String idLokal) => _db.transaction(() async {
    _pastikanNelayan();
    final lama = await _cariJenis(idLokal);
    final terhapus = await _db.hapusJenisIkan(
      idLokal: idLokal,
      dihapusPada: DateTime.now(),
    );
    if (!terhapus) {
      throw GalatCatatan(
        '${lama.namaIkan} sudah dipakai dan tidak bisa dihapus.',
      );
    }
    await _antreHapus(EntitasSinkron.jenisIkan, idLokal);
  });

  /// [idLama] kosong berarti menambah jenis ikan baru.
  Future<String> _simpanJenis(
    String? idLama, {
    required String nama,
    String? keterangan,
  }) => _db.transaction(() async {
    _pastikanNelayan();
    final jenis = await _muatJenis();
    final lama = idLama == null
        ? null
        : jenis.firstWhere(
            (satu) => satu.idLokal == idLama,
            orElse: () => throw const GalatCatatan('Data tidak ditemukan.'),
          );
    _tolakBila(
      periksaNamaJenisIkan(
        nama,
        jenis.where((j) => j.idLokal != idLama).map((j) => j.namaIkan),
      ),
    );

    final idLokal = idLama ?? const Uuid().v4();
    final bersih = nama.trim();
    final catatan = _kosongkan(keterangan);
    final baris = JenisIkanCompanion.insert(
      idLokal: idLokal,
      namaIkan: bersih,
      keterangan: Value(catatan),
    );
    if (lama == null) {
      await _db.into(_db.jenisIkan).insert(baris);
    } else {
      await (_db.update(
        _db.jenisIkan,
      )..where((t) => t.idLokal.equals(idLokal))).write(baris);
      if (lama.namaIkan != bersih) {
        await (_db.update(_db.tangkapan)
              ..where((t) => t.idLokalJenis.equals(idLokal)))
            .write(TangkapanCompanion(namaIkan: Value(bersih)));
        await (_db.update(_db.penjualan)
              ..where((t) => t.idLokalJenis.equals(idLokal)))
            .write(PenjualanCompanion(namaIkan: Value(bersih)));
      }
    }
    await _antre(
      EntitasSinkron.jenisIkan,
      lama == null ? OperasiSinkron.buat : OperasiSinkron.ubah,
      idLokal,
      {'nama_ikan': bersih, 'keterangan': catatan},
    );
    return idLokal;
  });

  @override
  Future<void> catatTangkapan(IsianTangkapan isian) =>
      _simpanTangkapan(null, isian);

  @override
  Future<void> ubahTangkapan(String idLokal, IsianTangkapan isian) =>
      _simpanTangkapan(idLokal, isian);

  @override
  Future<void> hapusTangkapan(String idLokal) => _db.transaction(() async {
    final pelayaran = await _pastikanBerlayar('Tangkapan');
    final lama = await _cariTangkapan(pelayaran.idLokal, idLokal);
    await _periksaSisaTangkapan(lama, beratBaruX100: 0);
    await (_db.update(_db.tangkapan)..where((t) => t.idLokal.equals(idLokal)))
        .write(TangkapanCompanion(dihapusPada: Value(DateTime.now().toUtc())));
    await _antreHapus(EntitasSinkron.tangkapan, idLokal);
  });

  @override
  Future<void> catatPenjualan(
    IsianPenjualan isian, {
    required bool tanggalDikonfirmasi,
  }) => _simpanPenjualan(null, isian, tanggalDikonfirmasi);

  @override
  Future<void> ubahPenjualan(
    String idLokal,
    IsianPenjualan isian, {
    required bool tanggalDikonfirmasi,
  }) => _simpanPenjualan(idLokal, isian, tanggalDikonfirmasi);

  @override
  Future<void> hapusPenjualan(String idLokal) => _db.transaction(() async {
    final pelayaran = await _pastikanBerlayar('Penjualan');
    await _cariPenjualan(pelayaran.idLokal, idLokal);
    await (_db.update(_db.penjualan)..where((t) => t.idLokal.equals(idLokal)))
        .write(PenjualanCompanion(dihapusPada: Value(DateTime.now().toUtc())));
    await _antreHapus(EntitasSinkron.penjualan, idLokal);
  });

  /// [idLama] kosong berarti mencatat tangkapan baru.
  Future<void> _simpanTangkapan(String? idLama, IsianTangkapan isian) =>
      _db.transaction(() async {
        final pelayaran = await _pastikanBerlayar('Tangkapan');
        final lama = idLama == null
            ? null
            : await _cariTangkapan(pelayaran.idLokal, idLama);
        final jenis = await _cariJenis(isian.idJenis);
        _tolakBila(periksaBerat(isian.beratX100));
        if (lama != null) {
          // Bila jenisnya diganti, seluruh berat jenis lama ikut hilang.
          final jenisSama = lama.idLokalJenis == jenis.idLokal;
          await _periksaSisaTangkapan(
            lama,
            beratBaruX100: jenisSama ? isian.beratX100 : 0,
          );
        }

        final idLokal = idLama ?? const Uuid().v4();
        final baris = TangkapanCompanion.insert(
          idLokal: idLokal,
          idLokalPelayaran: pelayaran.idLokal,
          idLokalJenis: jenis.idLokal,
          tanggal: _tulisTanggal(isian.tanggal),
          lokasiPerairan: Value(_kosongkan(isian.lokasiPerairan)),
          beratX100: isian.beratX100,
          namaIkan: jenis.namaIkan,
        );
        if (lama == null) {
          await _db.into(_db.tangkapan).insert(baris);
        } else {
          await (_db.update(
            _db.tangkapan,
          )..where((t) => t.idLokal.equals(idLokal))).write(baris);
        }
        // Nama kolom mengikuti `IsianTangkapan` di contracts/openapi.yaml.
        await _antre(
          EntitasSinkron.tangkapan,
          lama == null ? OperasiSinkron.buat : OperasiSinkron.ubah,
          idLokal,
          {
            'id_lokal_pelayaran': pelayaran.idLokal,
            'id_lokal_jenis': jenis.idLokal,
            'tanggal': baris.tanggal.value,
            'lokasi_perairan': baris.lokasiPerairan.value,
            'berat_x100': isian.beratX100,
          },
        );
      });

  /// Langkahnya mengikuti SRD 5.1. [idLama] kosong berarti penjualan baru.
  Future<void> _simpanPenjualan(
    String? idLama,
    IsianPenjualan isian,
    bool tanggalDikonfirmasi,
  ) => _db.transaction(() async {
    final pelayaran = await _pastikanBerlayar('Penjualan');
    final lama = idLama == null
        ? null
        : await _cariPenjualan(pelayaran.idLokal, idLama);
    final jenis = await _cariJenis(isian.idJenis);
    final lokasi = isian.lokasi.trim();
    if (lokasi.isEmpty) throw const GalatCatatan('Lokasi wajib diisi.');
    _tolakBila(
      periksaTanggalHasil(
        tanggal: isian.tanggal,
        waktuBerangkat: pelayaran.waktuBerangkat!,
        sekarang: DateTime.now(),
        dikonfirmasi: tanggalDikonfirmasi,
      ),
    );

    var stok = await _stok(pelayaran.idLokal, jenis.namaIkan);
    // Jumlah lama dikembalikan dulu, karena akan diganti dengan yang baru.
    if (lama != null && lama.idLokalJenis == jenis.idLokal) {
      stok += lama.jumlahX100;
    }
    _tolakBila(
      periksaPenjualan(
        jumlahX100: isian.jumlahX100,
        hargaPerKg: isian.hargaPerKg,
        stokX100: stok,
        jenis: jenis.namaIkan,
      ),
    );

    final idPersinggahan = _kosongkan(isian.idPersinggahan);
    if (idPersinggahan != null) {
      final ada =
          await (_db.select(_db.persinggahan)
                ..where(
                  (t) =>
                      t.idLokal.equals(idPersinggahan) &
                      t.idLokalPelayaran.equals(pelayaran.idLokal) &
                      t.dihapusPada.isNull(),
                )
                ..limit(1))
              .getSingleOrNull();
      if (ada == null) throw const GalatCatatan('Data tidak ditemukan.');
    }

    final idLokal = idLama ?? const Uuid().v4();
    final baris = PenjualanCompanion.insert(
      idLokal: idLokal,
      idLokalPelayaran: pelayaran.idLokal,
      idLokalJenis: jenis.idLokal,
      idLokalPersinggahan: Value(idPersinggahan),
      tanggal: _tulisTanggal(isian.tanggal),
      lokasi: lokasi,
      jumlahX100: isian.jumlahX100,
      hargaPerKg: isian.hargaPerKg,
      pembeli: Value(_kosongkan(isian.pembeli)),
      namaIkan: jenis.namaIkan,
      totalHarga: Value(
        hitungTotalPenjualan(
          jumlahX100: isian.jumlahX100,
          hargaPerKg: isian.hargaPerKg,
        ),
      ),
    );
    if (lama == null) {
      await _db.into(_db.penjualan).insert(baris);
    } else {
      await (_db.update(
        _db.penjualan,
      )..where((t) => t.idLokal.equals(idLokal))).write(baris);
    }
    // Total tidak dikirim, karena server menghitungnya sendiri.
    await _antre(
      EntitasSinkron.penjualan,
      lama == null ? OperasiSinkron.buat : OperasiSinkron.ubah,
      idLokal,
      {
        'id_lokal_pelayaran': pelayaran.idLokal,
        'id_lokal_jenis': jenis.idLokal,
        'id_lokal_persinggahan': idPersinggahan,
        'tanggal': baris.tanggal.value,
        'lokasi': lokasi,
        'jumlah_x100': isian.jumlahX100,
        'harga_per_kg': isian.hargaPerKg,
        'pembeli': baris.pembeli.value,
        'konfirmasi_tanggal': tanggalDikonfirmasi,
      },
    );
  });

  /// Menolak bila tangkapan yang tersisa kurang dari yang sudah terjual
  /// (SYS-DATA-1).
  Future<void> _periksaSisaTangkapan(
    DataTangkapan lama, {
    required int beratBaruX100,
  }) async {
    var terjual = 0;
    for (final satu in await _muatPenjualan(lama.idLokalPelayaran)) {
      if (satu.idLokalJenis == lama.idLokalJenis) terjual += satu.jumlahX100;
    }
    final stok = await _stok(lama.idLokalPelayaran, lama.namaIkan);
    _tolakBila(
      periksaUbahTangkapan(
        // Stok ditambah terjual = seluruh tangkapan sebelum diubah.
        totalTangkapanBaruX100: stok + terjual - lama.beratX100 + beratBaruX100,
        sudahTerjualX100: terjual,
        jenis: lama.namaIkan,
      ),
    );
  }

  /// Nama ikan unik per kapal, jadi cukup untuk memilih stoknya.
  Future<int> _stok(String idPelayaran, String namaIkan) async {
    final semua = await bacaStokIkan(_db, _sesi.idKapal!, idPelayaran);
    return semua.where((s) => s.namaIkan == namaIkan).firstOrNull?.stokX100 ??
        0;
  }

  void _pastikanNelayan() {
    if (_sesi.peran != Peran.nelayan || _sesi.idKapal == null) {
      throw const GalatCatatan('Hak akses tidak mencukupi.');
    }
  }

  Future<DataPelayaran> _pastikanBerlayar(String catatan) async {
    _pastikanNelayan();
    final pelayaran = await _cariBerlayar();
    if (pelayaran == null) {
      throw GalatCatatan(
        '$catatan hanya dapat dicatat saat pelayaran Berlayar.',
      );
    }
    return pelayaran;
  }

  Future<DataPelayaran?> _cariBerlayar() =>
      (_db.select(_db.pelayaran)..where(
            (t) =>
                t.idKapal.equals(_sesi.idKapal ?? '') &
                t.status.equals(StatusPelayaran.berlayar.teks),
          ))
          .getSingleOrNull();

  Future<List<DataJenisIkan>> _muatJenis() =>
      (_db.select(_db.jenisIkan)
            ..where((t) => t.dihapusPada.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.namaIkan.lower())]))
          .get();

  Future<List<DataPenjualan>> _muatPenjualan(String idPelayaran) =>
      (_db.select(_db.penjualan)..where(
            (t) =>
                t.idLokalPelayaran.equals(idPelayaran) & t.dihapusPada.isNull(),
          ))
          .get();

  Future<DataJenisIkan> _cariJenis(String idLokal) async =>
      (await _muatJenis()).firstWhere(
        (satu) => satu.idLokal == idLokal,
        orElse: () => throw const GalatCatatan('Data tidak ditemukan.'),
      );

  /// Catatan di pelayaran atau kapal lain dianggap tidak ada (SYS-AUTH-3).
  Future<DataTangkapan> _cariTangkapan(String idPelayaran, String id) async =>
      await (_db.select(_db.tangkapan)..where(
            (t) =>
                t.idLokal.equals(id) &
                t.idLokalPelayaran.equals(idPelayaran) &
                t.dihapusPada.isNull(),
          ))
          .getSingleOrNull() ??
      (throw const GalatCatatan('Data tidak ditemukan.'));

  Future<DataPenjualan> _cariPenjualan(String idPelayaran, String id) async =>
      (await _muatPenjualan(idPelayaran)).firstWhere(
        (satu) => satu.idLokal == id,
        orElse: () => throw const GalatCatatan('Data tidak ditemukan.'),
      );

  void _tolakBila(Penolakan? penolakan) {
    if (penolakan != null) throw GalatCatatan(penolakan.pesan);
  }

  String? _kosongkan(String? teks) {
    final bersih = teks?.trim() ?? '';
    return bersih.isEmpty ? null : bersih;
  }

  /// Tanggal lokal sebagai YYYY-MM-DD, tanpa diubah ke UTC.
  String _tulisTanggal(DateTime tanggal) =>
      tanggal.toIso8601String().substring(0, 10);

  Future<void> _antreHapus(EntitasSinkron entitas, String idLokal) async {
    if (await _db.bersihkanAntreanSebelumHapus(idLokal)) {
      await _antre(entitas, OperasiSinkron.hapus, idLokal, null);
    }
  }

  Future<void> _antre(
    EntitasSinkron entitas,
    OperasiSinkron operasi,
    String idLokal,
    Map<String, dynamic>? data,
  ) => _db.tambahAntreanSinkron(
    idOperasi: const Uuid().v4(),
    entitas: entitas,
    operasi: operasi,
    idLokal: idLokal,
    waktuPerubahan: DateTime.now(),
    data: data == null ? null : jsonEncode(data),
  );
}
