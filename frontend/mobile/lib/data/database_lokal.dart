import 'dart:convert';

import 'package:domain/domain.dart'
    show
        Penolakan,
        StatusPelayaran,
        periksaBukaPelayaran,
        periksaNamaJenisIkan,
        periksaTanggalHasil,
        periksaUbahStatus;
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ui_kit/ui_kit.dart' show formatAngka;
import 'package:uuid/uuid.dart';

import '../app/peran.dart';
import '../fitur/catatan/catatan.dart' show GalatCatatan;
import 'sesi.dart';
import 'stok_ikan_lokal.dart';
import 'tabel_antrean_sinkron.dart';
import 'tabel_hasil.dart';
import 'tabel_operasional.dart';
import 'tabel_pelayaran.dart';

part 'database_lokal.g.dart';

/// Batas maksimal operasi per permintaan `POST /sync` (API-7).
const int batasOperasiSync = 100;

final _polaIdPengguna = RegExp(r'^[a-zA-Z0-9-]+$');

/// Menyusun nama berkas SQLite khusus untuk satu akun pengguna (SRS-F16).
String namaBerkasDatabase(String idPengguna) {
  if (!_polaIdPengguna.hasMatch(idPengguna)) {
    throw ArgumentError('ID pengguna tidak valid untuk nama berkas database.');
  }
  return 'nelayanku_$idPengguna';
}

/// Membuka koneksi SQLite khusus untuk satu akun pengguna (SRS-F16).
QueryExecutor bukaKoneksiDatabase(String idPengguna) => driftDatabase(
  name: namaBerkasDatabase(idPengguna),
  native: const DriftNativeOptions(
    databaseDirectory: getApplicationSupportDirectory,
  ),
);

/// Hasil pemrosesan satu operasi dari jawaban `POST /sync` (API-7).
class HasilSinkronOperasi {
  const HasilSinkronOperasi.diterima(this.idOperasi)
    : diterima = true,
      kodePenolakan = null,
      pesanPenolakan = null;

  const HasilSinkronOperasi.ditolak(
    this.idOperasi, {
    this.kodePenolakan,
    this.pesanPenolakan,
  }) : diterima = false;

  final String idOperasi;
  final bool diterima;
  final String? kodePenolakan;
  final String? pesanPenolakan;
}

/// Pengganti galat asli database, karena galat asli memuat isian pengguna.
class GalatDatabase implements Exception {
  const GalatDatabase();

  @override
  String toString() => 'Terjadi gangguan. Coba lagi nanti.';
}

/// Kode server untuk operasi yang mengacu data yang ditolak (API-7).
const _kodeIndukDitolak = 'INDUK_DITOLAK';

/// Kode server bila data yang diacu tidak ada (API-7).
const _kodeTidakDitemukan = 'TIDAK_DITEMUKAN';

/// Satu pelayaran beserta riwayatnya, dari yang terlama.
typedef PelayaranDanRiwayat = ({
  DataPelayaran pelayaran,
  List<DataRiwayat> riwayat,
});

/// Item checklist yang langsung ada di setiap pelayaran baru (NEL-08).
const _checklistBawaan = [
  ('Solar', 'BBM'),
  ('Es balok', 'Es/Freezer'),
  ('Beras', 'Makanan'),
  ('Jaring', 'Alat tangkap'),
  ('Pelampung', 'Keselamatan'),
  ('Radio', 'Keselamatan'),
  ('Kotak P3K', 'Obat'),
  ('Filter oli', 'Suku cadang'),
];

/// Basis data SQLite lokal aplikasi mobile (Drift).
@DriftDatabase(
  tables: [
    AntreanSinkron,
    Kapal,
    Pelayaran,
    Riwayat,
    Persinggahan,
    JenisIkan,
    Tangkapan,
    Penjualan,
    Perbekalan,
    Biaya,
    Perawatan,
    Checklist,
  ],
)
class DatabaseLokal extends _$DatabaseLokal {
  DatabaseLokal(super.executor);

  /// Membuka database di memori untuk kebutuhan pengujian otomatis.
  DatabaseLokal.memori() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Versi 2 hanya menambah tabel checklist; data lama tidak disentuh.
    onUpgrade: (m, dari, ke) async {
      if (dari < 2) await m.createTable(checklist);
    },
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE UNIQUE INDEX idx_pelayaran_aktif_per_kapal '
        'ON pelayaran (id_kapal) '
        "WHERE status IN ('Persiapan', 'Berlayar')",
      );
    },
  );

  /// Menambahkan satu operasi ke antrean sinkronisasi dengan status `menunggu`.
  /// "Ubah" pada catatan yang ditolak juga memperbaiki operasi yang ditolak.
  Future<int> tambahAntreanSinkron({
    required String idOperasi,
    required EntitasSinkron entitas,
    required OperasiSinkron operasi,
    required String idLokal,
    required DateTime waktuPerubahan,
    String? data,
  }) => transaction(() async {
    if (operasi == OperasiSinkron.ubah && data != null) {
      await perbaikiCatatanDitolak(
        entitas,
        idLokal,
        jsonDecode(data) as Map<String, dynamic>,
      );
    }
    return into(antreanSinkron).insert(
      AntreanSinkronCompanion.insert(
        idOperasi: idOperasi,
        entitas: entitas,
        operasi: operasi,
        idLokal: idLokal,
        waktuPerubahan: waktuPerubahan.toUtc(),
        data: Value(data),
      ),
    );
  });

  /// Bila ada operasi yang ditolak milik satu catatan, mengisi semua operasinya
  /// yang belum terkirim dengan nilai dari [dataBaru] dan `id_operasi` baru.
  /// Yang ditolak diantre lagi; turunan (`INDUK_DITOLAK`) tetap tertahan.
  ///
  /// Waktunya tetap waktu lama, dan "ubah" yang baru tetap diantre di akhir.
  /// Server memakai perubahan dengan waktu terbaru (API-7). Bila operasi ini
  /// diberi waktu sekarang, "ubah" lain yang sudah menunggu akan kalah.
  Future<void> perbaikiCatatanDitolak(
    EntitasSinkron entitas,
    String idLokal,
    Map<String, dynamic> dataBaru,
  ) => transaction(() async {
    // `id_operasi` pelayaran dipakai riwayat status, jadi tidak diganti.
    if (entitas == EntitasSinkron.pelayaran) return;
    final belumTerkirim =
        await (select(antreanSinkron)..where(
              (t) =>
                  t.entitas.equalsValue(entitas) &
                  t.idLokal.equals(idLokal) &
                  t.status.equalsValue(StatusSinkron.diterima).not(),
            ))
            .get();
    if (!belumTerkirim.any((o) => o.status == StatusSinkron.ditolak)) return;

    var adaYangDiperbaiki = false;
    for (final lama in belumTerkirim) {
      // "Hapus" tidak punya isi dan tidak boleh menjadi "ubah".
      if (lama.operasi == OperasiSinkron.hapus || lama.data == null) continue;
      // "Buat" yang menunggu mungkin sudah sampai di server. Dengan id baru,
      // datanya bisa dibuat dua kali.
      if (lama.operasi == OperasiSinkron.buat &&
          lama.status == StatusSinkron.menunggu) {
        continue;
      }

      final dataLama = jsonDecode(lama.data!) as Map<String, dynamic>;
      // Hanya kolom yang sudah ada, karena isi "buat" dan "ubah" bisa beda.
      final data = jsonEncode({
        for (final MapEntry(:key, :value) in dataLama.entries)
          key: dataBaru.containsKey(key) ? dataBaru[key] : value,
      });
      final diperbaiki =
          lama.status == StatusSinkron.ditolak &&
          lama.kodePenolakan != _kodeIndukDitolak;
      adaYangDiperbaiki |= diperbaiki;
      await (update(
        antreanSinkron,
      )..where((t) => t.nomorUrut.equals(lama.nomorUrut))).write(
        AntreanSinkronCompanion(
          idOperasi: Value(const Uuid().v4()),
          data: Value(data),
          status: Value(diperbaiki ? StatusSinkron.menunggu : lama.status),
          kodePenolakan: Value(diperbaiki ? null : lama.kodePenolakan),
          pesanPenolakan: Value(diperbaiki ? null : lama.pesanPenolakan),
        ),
      );
    }
    if (adaYangDiperbaiki) await _kirimUlangTurunan();
  });

  /// Membaca operasi yang masih `menunggu` sesuai urutan dibuat (FIFO).
  Future<List<ItemAntreanSinkron>> ambilAntreanMenunggu() {
    return (select(antreanSinkron)
          ..where((t) => t.status.equalsValue(StatusSinkron.menunggu))
          ..orderBy([(t) => OrderingTerm.asc(t.nomorUrut)]))
        .get();
  }

  /// Memantau jumlah data `menunggu`. Beberapa operasi dengan `id_lokal` sama
  /// dihitung satu. Nilai baru dikirim setiap kali antrean berubah (SRS-F16).
  Stream<int> pantauJumlahMenunggu() {
    final jumlah = antreanSinkron.idLokal.count(distinct: true);
    return (selectOnly(antreanSinkron)
          ..addColumns([jumlah])
          ..where(antreanSinkron.status.equalsValue(StatusSinkron.menunggu)))
        .map((baris) => baris.read(jumlah)!)
        .watchSingle();
  }

  /// Memantau jumlah data yang belum terkirim per jenis (NEL-16). Turunan yang
  /// tertahan (`INDUK_DITOLAK`) ikut dihitung, karena belum ada di server.
  Stream<Map<EntitasSinkron, int>> pantauBelumTerkirim() {
    final entitas = antreanSinkron.entitas;
    final jumlah = antreanSinkron.idLokal.count(distinct: true);
    return (selectOnly(antreanSinkron)
          ..addColumns([entitas, jumlah])
          ..where(
            antreanSinkron.status.equalsValue(StatusSinkron.menunggu) |
                (antreanSinkron.status.equalsValue(StatusSinkron.ditolak) &
                    antreanSinkron.kodePenolakan.equals(_kodeIndukDitolak)),
          )
          ..groupBy([entitas]))
        .watch()
        .map(
          (baris) => {
            for (final b in baris)
              b.readWithConverter(entitas)!: b.read(jumlah)!,
          },
        );
  }

  /// Mengubah status satu operasi berdasarkan `id_operasi`, termasuk menyimpan
  /// kode dan pesan penolakan bila ditolak server.
  Future<int> ubahStatusAntrean({
    required String idOperasi,
    required StatusSinkron status,
    String? kodePenolakan,
    String? pesanPenolakan,
  }) {
    return (update(
      antreanSinkron,
    )..where((t) => t.idOperasi.equals(idOperasi))).write(
      AntreanSinkronCompanion(
        status: Value(status),
        kodePenolakan: Value(kodePenolakan),
        pesanPenolakan: Value(pesanPenolakan),
      ),
    );
  }

  /// Mengambil paling banyak 100 operasi `menunggu` urut `nomor_urut` naik,
  /// menahan operasi yang didahului operasi `ditolak` dengan `id_lokal` sama.
  Future<List<ItemAntreanSinkron>> ambilAntreanSiapKirim() {
    final ditolak = alias(antreanSinkron, 'ditolak');
    return (select(antreanSinkron)
          ..where(
            (t) =>
                t.status.equalsValue(StatusSinkron.menunggu) &
                notExistsQuery(
                  selectOnly(ditolak)
                    ..addColumns([ditolak.nomorUrut])
                    ..where(
                      ditolak.status.equalsValue(StatusSinkron.ditolak) &
                          ditolak.idLokal.equalsExp(t.idLokal) &
                          ditolak.nomorUrut.isSmallerThan(t.nomorUrut),
                    ),
                ),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.nomorUrut)])
          ..limit(batasOperasiSync))
        .get();
  }

  /// Menerapkan hasil jawaban `POST /sync` per `id_operasi` dalam satu
  /// transaksi. Hanya mengubah baris `menunggu`; operasi tanpa jawaban tetap
  /// `menunggu`. "Hapus" yang datanya tidak ada di server sudah selesai, jadi
  /// operasinya dibuang. "Buat" yang ditolak padahal datanya sudah dihapus di
  /// HP juga dibuang beserta seluruh antrean yang belum diterima untuk data itu.
  Future<void> terapkanHasilSync(List<HasilSinkronOperasi> hasil) {
    return transaction(() async {
      for (final item in hasil) {
        if (!item.diterima) {
          final lama =
              await (select(antreanSinkron)..where(
                    (t) =>
                        t.idOperasi.equals(item.idOperasi) &
                        t.status.equalsValue(StatusSinkron.menunggu),
                  ))
                  .getSingleOrNull();
          if (lama == null) continue;
          if (item.kodePenolakan == _kodeTidakDitemukan &&
              lama.operasi == OperasiSinkron.hapus) {
            await (delete(
              antreanSinkron,
            )..where((t) => t.idOperasi.equals(item.idOperasi))).go();
            continue;
          }
          if (lama.operasi == OperasiSinkron.buat &&
              await _sudahDihapusLokal(lama)) {
            await (delete(antreanSinkron)..where(
                  (t) =>
                      t.idLokal.equals(lama.idLokal) &
                      t.status.equalsValue(StatusSinkron.diterima).not(),
                ))
                .go();
            continue;
          }
        }
        await (update(antreanSinkron)..where(
              (t) =>
                  t.idOperasi.equals(item.idOperasi) &
                  t.status.equalsValue(StatusSinkron.menunggu),
            ))
            .write(
              AntreanSinkronCompanion(
                status: Value(
                  item.diterima
                      ? StatusSinkron.diterima
                      : StatusSinkron.ditolak,
                ),
                kodePenolakan: Value(item.diterima ? null : item.kodePenolakan),
                pesanPenolakan: Value(
                  item.diterima ? null : item.pesanPenolakan,
                ),
              ),
            );
      }
    });
  }

  Future<bool> _sudahDihapusLokal(ItemAntreanSinkron operasi) async {
    final tabel = _tabelCatatan(operasi.entitas);
    if (tabel?.columnsByName['dihapus_pada'] == null) return false;
    final baris = await customSelect(
      'SELECT dihapus_pada FROM ${tabel!.actualTableName} WHERE id_lokal = ?',
      variables: [Variable(operasi.idLokal)],
    ).getSingleOrNull();
    return baris?.read<String?>('dihapus_pada') != null;
  }

  /// Memperbaiki operasi `ditolak` dalam satu transaksi: menghapus baris lama
  /// dan memasukkan operasi baru ber-`id_operasi` baru dengan `id_lokal` sama.
  /// Turunannya (`INDUK_DITOLAK`) ikut menunggu lagi.
  Future<int> perbaikiOperasiDitolak({
    required String idOperasiLama,
    required String idOperasiBaru,
    required DateTime waktuPerubahan,
    String? data,
  }) {
    if (idOperasiBaru == idOperasiLama) {
      throw ArgumentError('id_operasi baru harus berbeda dari id_operasi lama');
    }

    return transaction(() async {
      final lama = await (select(
        antreanSinkron,
      )..where((t) => t.idOperasi.equals(idOperasiLama))).getSingleOrNull();
      if (lama == null || lama.status != StatusSinkron.ditolak) {
        throw StateError('Operasi $idOperasiLama tidak berstatus ditolak');
      }

      await (delete(
        antreanSinkron,
      )..where((t) => t.idOperasi.equals(idOperasiLama))).go();

      final nomorUrut = await into(antreanSinkron).insert(
        AntreanSinkronCompanion.insert(
          nomorUrut: Value(lama.nomorUrut),
          idOperasi: idOperasiBaru,
          entitas: lama.entitas,
          operasi: lama.operasi,
          idLokal: lama.idLokal,
          waktuPerubahan: waktuPerubahan.toUtc(),
          data: Value(data ?? lama.data),
        ),
      );
      await _gantiIdRiwayat(idOperasiLama, idOperasiBaru);
      await _kirimUlangTurunan();
      return nomorUrut;
    });
  }

  /// Mengembalikan semua operasi `INDUK_DITOLAK` ke `menunggu` dengan
  /// `id_operasi` baru, karena server menjawab id lama dengan penolakan lama.
  /// `nomor_urut` tetap, jadi induknya selalu terkirim lebih dulu.
  Future<void> _kirimUlangTurunan() async {
    final turunan =
        await (select(antreanSinkron)..where(
              (t) =>
                  t.status.equalsValue(StatusSinkron.ditolak) &
                  t.kodePenolakan.equals(_kodeIndukDitolak),
            ))
            .get();
    for (final item in turunan) {
      final idBaru = const Uuid().v4();
      await (update(
        antreanSinkron,
      )..where((t) => t.nomorUrut.equals(item.nomorUrut))).write(
        AntreanSinkronCompanion(
          idOperasi: Value(idBaru),
          status: const Value(StatusSinkron.menunggu),
          kodePenolakan: const Value(null),
          pesanPenolakan: const Value(null),
        ),
      );
      await _gantiIdRiwayat(item.idOperasi, idBaru);
    }
  }

  /// Mengantre ulang semua turunan yang tertahan, misalnya karena jawaban
  /// server sempat hilang. Tetap dijalankan walau ada data lain yang harus
  /// diperbaiki: antrean tidak mencatat induk tiap turunan, jadi server yang
  /// menentukan. Yang induknya masih ditolak akan tertahan lagi.
  Future<void> antreUlangTurunanTertahan() => transaction(_kirimUlangTurunan);

  /// Riwayat status memakai `id_operasi` sebagai `id_lokal`, jadi ikut diganti.
  /// Operasi tanpa riwayat status tidak mengubah apa pun.
  Future<void> _gantiIdRiwayat(String idLama, String idBaru) =>
      (update(riwayat)..where((t) => t.idLokal.equals(idLama))).write(
        RiwayatCompanion(idLokal: Value(idBaru)),
      );

  /// Dipanggil sebelum mengantre "hapus". Operasi yang ditolak menahan operasi
  /// sesudahnya, padahal datanya akan dihapus dan tidak perlu diperbaiki lagi.
  /// Bila ada yang ditolak, semua operasi data itu yang belum diterima dibuang.
  /// Mengembalikan `false` bila "buat"-nya ditolak: server belum pernah punya
  /// datanya, jadi "hapus" tidak perlu dikirim.
  Future<bool> bersihkanAntreanSebelumHapus(String idLokal) =>
      transaction(() async {
        final ditolak =
            await (select(antreanSinkron)..where(
                  (t) =>
                      t.idLokal.equals(idLokal) &
                      t.status.equalsValue(StatusSinkron.ditolak),
                ))
                .get();
        if (ditolak.isEmpty) return true;

        await (delete(antreanSinkron)..where(
              (t) =>
                  t.idLokal.equals(idLokal) &
                  t.status.equalsValue(StatusSinkron.diterima).not(),
            ))
            .go();
        return !ditolak.any((o) => o.operasi == OperasiSinkron.buat);
      });

  /// Tabel tempat data jenis ini disimpan di HP.
  TableInfo? _tabelCatatan(EntitasSinkron entitas) => switch (entitas) {
    EntitasSinkron.checklist => checklist,
    EntitasSinkron.persinggahan => persinggahan,
    EntitasSinkron.jenisIkan => jenisIkan,
    EntitasSinkron.tangkapan => tangkapan,
    EntitasSinkron.penjualan => penjualan,
    EntitasSinkron.perbekalan => perbekalan,
    // Pembelian disimpan di tabel biaya.
    EntitasSinkron.pembelian || EntitasSinkron.biaya => biaya,
    EntitasSinkron.perawatan => perawatan,
    // Menurut kontrak, keduanya tidak bisa dihapus.
    EntitasSinkron.pelayaran || EntitasSinkron.estimasi => null,
  };

  /// Tabel data untuk pelacakan pelayaran dan pembuangan operasi `buat`.
  TableInfo? _tabelData(EntitasSinkron entitas) =>
      entitas == EntitasSinkron.estimasi ? riwayat : _tabelCatatan(entitas);

  /// Memastikan operasi milik kapal pada [sesi] (SYS-AUTH-3).
  /// Data tanpa pelayaran (mis. jenis ikan, perbekalan, biaya umum) tetap
  /// diizinkan untuk akun Nelayan pemilik database lokal ini.
  Future<bool> _milikKapalSesi(ItemAntreanSinkron operasi, Sesi sesi) async {
    if (sesi.peran != Peran.nelayan || sesi.idKapal == null) return false;
    final id = await _idPelayaran(operasi);
    if (id == null) return true;
    final induk = await (select(
      pelayaran,
    )..where((t) => t.idLokal.equals(id))).getSingleOrNull();
    return induk != null && induk.idKapal == sesi.idKapal;
  }

  /// Membatalkan "hapus" yang ditolak server: datanya tampil lagi di HP dan
  /// operasi "hapus"-nya dibuang. Mengembalikan `false` bila [idOperasi] bukan
  /// "hapus" yang ditolak, bukan milik kapal [sesi], atau tertekan dua kali.
  /// Melempar [GalatCatatan] tanpa mengubah apa pun bila melanggar aturan stok.
  Future<bool> batalkanHapus(
    String idOperasi, {
    required Sesi sesi,
  }) => transaction(() async {
    final hapus = await _cariDitolak(idOperasi, sesi: sesi);
    if (hapus == null || hapus.operasi != OperasiSinkron.hapus) {
      return false;
    }
    final tabel = _tabelCatatan(hapus.entitas);
    if (tabel == null) return false;

    await customUpdate(
      'UPDATE ${tabel.actualTableName} SET dihapus_pada = NULL '
      'WHERE id_lokal = ?',
      variables: [Variable(hapus.idLokal)],
      updates: {tabel},
    );
    if (hapus.entitas == EntitasSinkron.jenisIkan) {
      final ikan = await (select(
        jenisIkan,
      )..where((t) => t.idLokal.equals(hapus.idLokal))).getSingle();
      final aktif =
          await (select(jenisIkan)..where(
                (t) =>
                    t.dihapusPada.isNull() &
                    t.idLokal.equals(hapus.idLokal).not(),
              ))
              .get();
      final ditolak = periksaNamaJenisIkan(
        ikan.namaIkan,
        aktif.map((j) => j.namaIkan),
      );
      if (ditolak != null) throw GalatCatatan(ditolak.pesan);
    }
    if (hapus.entitas == EntitasSinkron.tangkapan) {
      final tangkap = await (select(
        tangkapan,
      )..where((t) => t.idLokal.equals(hapus.idLokal))).getSingle();
      await _pastikanJenisIkanAktif(tangkap.idLokalJenis);
    }
    // Stok ikan dihitung dari tangkapan dan penjualan, jadi pulih sendiri.
    // Penjualan yang muncul lagi bisa membuatnya minus (D03).
    if (hapus.entitas == EntitasSinkron.penjualan) {
      final jual = await (select(
        penjualan,
      )..where((t) => t.idLokal.equals(hapus.idLokal))).getSingle();
      await _pastikanJenisIkanAktif(jual.idLokalJenis);
      if (jual.idLokalPersinggahan != null) {
        final singgah =
            await (select(persinggahan)
                  ..where((t) => t.idLokal.equals(jual.idLokalPersinggahan!)))
                .getSingleOrNull();
        if (singgah == null || singgah.dihapusPada != null) {
          final nama = singgah?.lokasi ?? 'Persinggahan';
          throw GalatCatatan(
            '$nama sudah dihapus. Batalkan hapus persinggahan itu lebih dulu.',
          );
        }
      }
      await _tolakStokIkanMinus(
        jual.idLokalPelayaran,
        'Hapus atau kurangi penjualan lain lebih dulu.',
      );
    }
    if (hapus.entitas == EntitasSinkron.pembelian) {
      await _ubahStokPembelian(hapus, 1);
    }
    await (delete(
      antreanSinkron,
    )..where((t) => t.idOperasi.equals(idOperasi))).go();
    return true;
  });

  Future<void> _pastikanJenisIkanAktif(String idLokalJenis) async {
    final ikan = await (select(
      jenisIkan,
    )..where((t) => t.idLokal.equals(idLokalJenis))).getSingleOrNull();
    if (ikan == null || ikan.dihapusPada != null) {
      final nama = ikan?.namaIkan ?? 'Jenis ikan';
      throw GalatCatatan(
        '$nama sudah dihapus. Batalkan hapus jenis ikan itu lebih dulu.',
      );
    }
  }

  /// Dipanggil setelah data diubah. Galatnya membatalkan seluruh transaksi.
  Future<void> _tolakStokIkanMinus(String idPelayaran, String saran) async {
    final idKapal = (await _ambilPelayaran(idPelayaran)).idKapal;
    for (final ikan in await bacaStokIkan(this, idKapal, idPelayaran)) {
      if (ikan.stokX100 < 0) {
        throw GalatCatatan('Stok ${ikan.namaIkan} tidak cukup. $saran');
      }
    }
  }

  /// Menambah stok ([arah] 1) saat hapus pembelian dibatalkan, atau
  /// menguranginya ([arah] -1) saat pembelian dibuang.
  Future<void> _ubahStokPembelian(ItemAntreanSinkron operasi, int arah) async {
    final beli = await (select(
      biaya,
    )..where((t) => t.idLokal.equals(operasi.idLokal))).getSingle();
    final barang = await (select(
      perbekalan,
    )..where((t) => t.idLokal.equals(beli.idLokalPerbekalan!))).getSingle();
    if (barang.dihapusPada != null) {
      throw GalatCatatan(
        '${barang.namaItem} sudah dihapus. Batalkan hapus item itu lebih dulu.',
      );
    }
    // Stok yang disesuaikan sesudah operasi ini adalah hasil hitung nyata.
    if (barang.diubahPada?.isAfter(operasi.waktuPerubahan) ?? false) return;
    final stokBaru = barang.stokX100 + arah * beli.kuantitasX100!;
    if (stokBaru < 0) {
      final sisa = formatAngka(barang.stokX100, desimal: 2);
      throw GalatCatatan(
        'Stok ${barang.namaItem} tinggal $sisa ${barang.satuan}. '
        'Sesuaikan stok lebih dulu.',
      );
    }
    await (update(perbekalan)..where((t) => t.idLokal.equals(barang.idLokal)))
        .write(PerbekalanCompanion(stokX100: Value(stokBaru)));
  }

  /// Id pelayaran tempat data ini dicatat, atau `null` bila tidak terkait.
  Future<String?> _idPelayaran(ItemAntreanSinkron operasi) async {
    if (operasi.entitas == EntitasSinkron.pelayaran) return operasi.idLokal;
    // Dibaca dari tabelnya, karena operasi "hapus" tidak punya isi.
    final tabel = _tabelData(operasi.entitas);
    if (tabel?.columnsByName['id_lokal_pelayaran'] == null) return null;
    final baris = await customSelect(
      'SELECT id_lokal_pelayaran AS id FROM ${tabel!.actualTableName} '
      'WHERE id_lokal = ?',
      variables: [Variable(operasi.idLokal)],
    ).getSingleOrNull();
    return baris?.read<String?>('id');
  }

  /// Jumlah data satu pelayaran yang ada di daftar "Perlu diperbaiki".
  /// Konsisten dengan [ambilAntreanDitolak] (`INDUK_DITOLAK` tidak dihitung).
  Future<int> hitungDitolakPelayaran(String idPelayaran, {Sesi? sesi}) async {
    final daftar = sesi == null
        ? await _ambilSemuaAntreanDitolak()
        : await ambilAntreanDitolak(sesi: sesi);
    final idData = <String>{};
    for (final operasi in daftar) {
      if (await _idPelayaran(operasi) == idPelayaran) {
        idData.add(operasi.idLokal);
      }
    }
    return idData.length;
  }

  /// Hanya "buat" yang ditolak dari pelayaran yang sudah ditutup: datanya belum
  /// pernah ada di server dan tidak bisa diperbaiki lagi.
  Future<bool> bisaDibuang(ItemAntreanSinkron ditolak) async {
    if (ditolak.operasi != OperasiSinkron.buat) return false;
    if (_tabelData(ditolak.entitas) == null) return false;
    final id = await _idPelayaran(ditolak);
    if (id == null) return false;
    final induk = await (select(
      pelayaran,
    )..where((t) => t.idLokal.equals(id))).getSingleOrNull();
    return induk?.status == StatusPelayaran.selesai.teks ||
        induk?.status == StatusPelayaran.dibatalkan.teks;
  }

  /// Membuang data yang ditolak beserta turunannya dan semua operasinya.
  /// Mengembalikan `false` bila tidak [bisaDibuang] atau bukan milik kapal
  /// [sesi], dan melempar [GalatCatatan] tanpa mengubah apa pun bila stoknya
  /// menjadi minus atau persinggahan masih dipakai penjualan lain.
  Future<bool> buangDataDitolak(
    String idOperasi, {
    required Sesi sesi,
  }) => transaction(() async {
    final ditolak = await _cariDitolak(idOperasi, sesi: sesi);
    if (ditolak == null || !await bisaDibuang(ditolak)) return false;
    final idPelayaran = (await _idPelayaran(ditolak))!;
    // Isi turunan memuat `id_lokal` induknya secara persis (bukan substring).
    final calon =
        await (select(antreanSinkron)..where(
              (t) =>
                  t.operasi.equalsValue(OperasiSinkron.buat) &
                  t.status.equalsValue(StatusSinkron.diterima).not(),
            ))
            .get();
    bool merujukInduk(ItemAntreanSinkron item) {
      if (item.idLokal == ditolak.idLokal) return true;
      if (item.data == null) return false;
      try {
        final isi = jsonDecode(item.data!);
        return isi is Map &&
            isi.entries.any(
              (e) =>
                  e.key is String &&
                  (e.key as String).startsWith('id_lokal') &&
                  e.value == ditolak.idLokal,
            );
      } on FormatException {
        return false;
      }
    }

    final List<ItemAntreanSinkron> dibuang;
    if (ditolak.entitas == EntitasSinkron.persinggahan) {
      // Turunan ditentukan dari tabel penjualan aktif sekarang, bukan payload
      // antrean lama yang bisa basi setelah penjualan diubah.
      final pemakai =
          await (select(penjualan)..where(
                (t) =>
                    t.idLokalPersinggahan.equals(ditolak.idLokal) &
                    t.dihapusPada.isNull(),
              ))
              .get();
      final idPemakai = {for (final p in pemakai) p.idLokal};
      // Hanya penjualan yang operasi buatnya sudah ditolak yang ikut dibuang.
      final penjualanDitolak = [
        for (final b in calon)
          if (b.entitas == EntitasSinkron.penjualan &&
              b.status == StatusSinkron.ditolak &&
              idPemakai.contains(b.idLokal))
            b,
      ];
      final idDibuang = {for (final b in penjualanDitolak) b.idLokal};
      if (pemakai.any((p) => !idDibuang.contains(p.idLokal))) {
        final singgah = await (select(
          persinggahan,
        )..where((t) => t.idLokal.equals(ditolak.idLokal))).getSingle();
        throw GalatCatatan(
          '${singgah.lokasi} sudah dipakai dan tidak bisa dihapus.',
        );
      }
      dibuang = [
        for (final b in calon)
          if (b.idLokal == ditolak.idLokal) b,
        ...penjualanDitolak,
      ];
    } else {
      dibuang = calon.where(merujukInduk).toList();
    }
    for (final buat in dibuang) {
      if (buat.entitas == EntitasSinkron.pembelian) {
        await _ubahStokPembelian(buat, -1);
      }
      String? estimasiSebelum;
      DataRiwayat? estimasiBerikutnya;
      if (buat.entitas == EntitasSinkron.estimasi) {
        final daftar =
            await (select(riwayat)
                  ..where(
                    (t) =>
                        t.idLokalPelayaran.equals(idPelayaran) &
                        t.jenis.equals(JenisRiwayat.estimasi),
                  )
                  ..orderBy([
                    (t) => OrderingTerm.asc(t.waktuPerubahan),
                    (t) => OrderingTerm.asc(t.rowId),
                  ]))
                .get();
        final indeks = daftar.indexWhere((r) => r.idLokal == buat.idLokal);
        if (indeks != -1) {
          estimasiSebelum = daftar[indeks].nilaiLama;
          if (indeks + 1 < daftar.length) {
            estimasiBerikutnya = daftar[indeks + 1];
          }
        }
      }
      final tabel = _tabelData(buat.entitas)!;
      await customUpdate(
        'DELETE FROM ${tabel.actualTableName} WHERE id_lokal = ?',
        variables: [Variable(buat.idLokal)],
        updates: {tabel},
        updateKind: UpdateKind.delete,
      );
      await (delete(
        antreanSinkron,
      )..where((t) => t.idLokal.equals(buat.idLokal))).go();
      if (buat.entitas == EntitasSinkron.estimasi) {
        // Sambung rantai nilaiLama hanya ke riwayat lokal yang belum diterima
        // server dan bila nilaiLama yang dibuang tersedia (SRS-F04).
        if (estimasiBerikutnya != null &&
            estimasiSebelum != null &&
            await _estimasiBelumDiterima(estimasiBerikutnya)) {
          await (update(riwayat)
                ..where((t) => t.idLokal.equals(estimasiBerikutnya!.idLokal)))
              .write(RiwayatCompanion(nilaiLama: Value(estimasiSebelum)));
        }
        await _pulihkanEstimasiPelayaran(idPelayaran, estimasiSebelum);
      }
    }
    if (ditolak.entitas == EntitasSinkron.tangkapan) {
      await _tolakStokIkanMinus(idPelayaran, 'Buang penjualannya lebih dulu.');
    }
    return true;
  });

  /// Benar hanya bila riwayat `ESTIMASI` [baris] masih murni lokal: belum
  /// punya `idRiwayat` server dan seluruh operasinya di antrean belum berstatus
  /// `diterima`. Riwayat yang sudah diterima server tidak boleh diubah
  /// (SRS-F04).
  Future<bool> _estimasiBelumDiterima(DataRiwayat baris) async {
    if (baris.idRiwayat != null) return false;
    final antrean =
        await (select(antreanSinkron)..where(
              (t) =>
                  t.entitas.equalsValue(EntitasSinkron.estimasi) &
                  t.idLokal.equals(baris.idLokal),
            ))
            .get();
    if (antrean.isEmpty) return false;
    return antrean.every((o) => o.status != StatusSinkron.diterima);
  }

  /// Mengembalikan `estimasi_pulang` lokal setelah riwayat estimasi ditolak
  /// dibuang: memakai riwayat `ESTIMASI` terbaru yang tersisa, atau
  /// [nilaiLama] milik riwayat yang baru dibuang bila tidak ada yang tersisa.
  Future<void> _pulihkanEstimasiPelayaran(
    String idPelayaran,
    String? nilaiLama,
  ) async {
    final terbaru =
        await (select(riwayat)
              ..where(
                (t) =>
                    t.idLokalPelayaran.equals(idPelayaran) &
                    t.jenis.equals(JenisRiwayat.estimasi),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.waktuPerubahan),
                (t) => OrderingTerm.desc(t.rowId),
              ])
              ..limit(1))
            .getSingleOrNull();
    final teks = terbaru?.nilaiBaru ?? nilaiLama;
    final estimasiPulih = teks == null
        ? null
        : DateTime.tryParse(teks)?.toUtc();
    if (estimasiPulih == null) return;
    await (update(pelayaran)..where((t) => t.idLokal.equals(idPelayaran)))
        .write(PelayaranCompanion(estimasiPulang: Value(estimasiPulih)));
  }

  /// Mengirim ulang pelayaran yang ditolak milik kapal pada [sesi]
  /// (SYS-AUTH-3). Isi dan waktunya tetap, hanya `id_operasi` yang baru.
  /// Mengembalikan `false` bila [idOperasi] bukan pelayaran yang ditolak atau
  /// bukan milik kapal [sesi].
  Future<bool> kirimUlangPelayaran(String idOperasi, {required Sesi sesi}) =>
      transaction(() async {
        final lama = await _cariDitolak(idOperasi, sesi: sesi);
        if (lama == null || lama.entitas != EntitasSinkron.pelayaran) {
          return false;
        }
        await perbaikiOperasiDitolak(
          idOperasiLama: idOperasi,
          idOperasiBaru: const Uuid().v4(),
          waktuPerubahan: lama.waktuPerubahan,
        );
        return true;
      });

  Future<ItemAntreanSinkron?> _cariDitolak(
    String idOperasi, {
    required Sesi sesi,
  }) async =>
      (await ambilAntreanDitolak(sesi: sesi))
          .where((o) => o.idOperasi == idOperasi)
          .firstOrNull;

  Future<List<ItemAntreanSinkron>> _ambilSemuaAntreanDitolak() =>
      (select(antreanSinkron)
            ..where(
              (t) =>
                  t.status.equalsValue(StatusSinkron.ditolak) &
                  (t.kodePenolakan.isNull() |
                      t.kodePenolakan.equals(_kodeIndukDitolak).not()),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.nomorUrut)]))
          .get();

  /// Mengembalikan operasi `ditolak` yang harus diperbaiki pengguna, urut
  /// `nomor_urut` naik, khusus milik kapal pada [sesi] (SYS-AUTH-3).
  /// `INDUK_DITOLAK` tidak termasuk: dikirim ulang otomatis setelah induknya
  /// diperbaiki.
  Future<List<ItemAntreanSinkron>> ambilAntreanDitolak({
    required Sesi sesi,
  }) async {
    final semua = await _ambilSemuaAntreanDitolak();
    return [
      for (final item in semua)
        if (await _milikKapalSesi(item, sesi)) item,
    ];
  }

  Future<DataPelayaran> _ambilPelayaran(String idLokalPelayaran) async {
    final data = await (select(
      pelayaran,
    )..where((t) => t.idLokal.equals(idLokalPelayaran))).getSingleOrNull();
    if (data == null) {
      throw StateError('Pelayaran $idLokalPelayaran tidak ditemukan');
    }
    return data;
  }

  /// Membuka pelayaran untuk kapal di [sesi] (SRS-F03, D01, N06).
  ///
  /// Mengembalikan `null` bila tersimpan, atau [Penolakan] bila melanggar
  /// aturan dan tidak ada yang berubah.
  Future<Penolakan?> bukaPelayaran({
    required DateTime rencanaBerangkat,
    required DateTime estimasiPulang,
    required DateTime waktuPerubahan,
    required Sesi sesi,
    String? catatan,
  }) => _transaksiAman(() async {
    final idKapal = sesi.idKapal;
    if (idKapal == null) throw StateError('Akun ini tidak punya kapal');

    final aktif =
        await (select(pelayaran)
              ..where((t) => t.idKapal.equals(idKapal) & _aktif(t))
              ..limit(1))
            .getSingleOrNull();
    final penolakan = periksaBukaPelayaran(
      adaPelayaranAktif: aktif != null,
      rencanaBerangkat: rencanaBerangkat,
      estimasiPulang: estimasiPulang,
    );
    if (penolakan != null) return penolakan;

    final idLokal = const Uuid().v4();
    // Tanggal kalender tanpa jam, mis. "2027-01-05".
    final tanggal = rencanaBerangkat.toIso8601String().substring(0, 10);
    await into(pelayaran).insert(
      PelayaranCompanion.insert(
        idLokal: idLokal,
        idKapal: idKapal,
        status: StatusPelayaran.persiapan.teks,
        tglRencanaBerangkat: tanggal,
        estimasiPulang: estimasiPulang,
        catatan: Value(catatan),
      ),
    );
    await _catatStatus(
      idLokalPelayaran: idLokal,
      operasi: OperasiSinkron.buat,
      statusBaru: StatusPelayaran.persiapan,
      waktuPerubahan: waktuPerubahan,
      sesi: sesi,
      data: {
        'tgl_rencana_berangkat': tanggal,
        'estimasi_pulang': estimasiPulang.toUtc().toIso8601String(),
        'catatan': catatan,
      },
    );
    await _isiChecklistBawaan(idLokal, waktuPerubahan);
    return null;
  });

  /// Dipanggil di dalam transaksi buka pelayaran, setelah antrean
  /// pelayarannya, supaya server menerima induknya lebih dulu.
  Future<void> _isiChecklistBawaan(
    String idLokalPelayaran,
    DateTime waktuPerubahan,
  ) async {
    for (final (nama, kategori) in _checklistBawaan) {
      final idLokal = const Uuid().v4();
      await into(checklist).insert(
        ChecklistCompanion.insert(
          idLokal: idLokal,
          idLokalPelayaran: idLokalPelayaran,
          namaItem: nama,
          kategori: kategori,
          status: NilaiStatusChecklist.belumSiap,
        ),
      );
      await tambahAntreanSinkron(
        idOperasi: const Uuid().v4(),
        entitas: EntitasSinkron.checklist,
        operasi: OperasiSinkron.buat,
        idLokal: idLokal,
        waktuPerubahan: waktuPerubahan,
        data: jsonEncode({
          'id_lokal_pelayaran': idLokalPelayaran,
          'nama_item': nama,
          'kategori': kategori,
          'status': NilaiStatusChecklist.belumSiap,
          'alasan_pengecualian': null,
        }),
      );
    }
  }

  /// Mulai berlayar, tutup, atau batalkan (SRS-F03, D02, D04, N06).
  ///
  /// [waktu] adalah waktu berangkat untuk Berlayar dan waktu pulang aktual
  /// untuk Selesai. Kesiapan dihitung dari checklist: item Dikecualikan tanpa
  /// alasan dianggap belum siap. Hasilnya sama seperti [bukaPelayaran].
  Future<Penolakan?> ubahStatusPelayaran({
    required String idLokalPelayaran,
    required StatusPelayaran statusBaru,
    required DateTime waktuPerubahan,
    required Sesi sesi,
    DateTime? waktu,
    String? alasan,
  }) => _transaksiAman(() async {
    final lama = await _ambilPelayaran(idLokalPelayaran);
    if (lama.idKapal != sesi.idKapal) {
      // Kapal lain: pesannya sama dengan yang tidak ada (SYS-AUTH-3).
      throw StateError('Pelayaran $idLokalPelayaran tidak ditemukan');
    }
    final berlayar = statusBaru == StatusPelayaran.berlayar;
    final batal = statusBaru == StatusPelayaran.dibatalkan;
    // Tanpa detik, supaya server tidak menolak waktu yang diterima HP.
    final waktuMenit = waktu?.toUtc().copyWith(
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
    final item =
        await (select(checklist)..where(
              (t) =>
                  t.idLokalPelayaran.equals(idLokalPelayaran) &
                  t.dihapusPada.isNull(),
            ))
            .get();
    bool dikecualikan(DataChecklist i) =>
        i.status == NilaiStatusChecklist.dikecualikan &&
        (i.alasanPengecualian ?? '').trim().isNotEmpty;
    final itemBelumSiap = item
        .where((i) => i.status != NilaiStatusChecklist.siap && !dikecualikan(i))
        .length;
    final penolakan = periksaUbahStatus(
      dari: StatusPelayaran.values.firstWhere((s) => s.teks == lama.status),
      ke: statusBaru,
      totalItem: item.length,
      itemBelumSiap: itemBelumSiap,
      sekarang: waktuPerubahan,
      alasan: alasan,
      waktuBerangkat: berlayar ? waktuMenit : lama.waktuBerangkat,
      waktuPulang: waktuMenit,
    );
    if (penolakan != null) return penolakan;

    final alasanBatal = batal ? alasan?.trim() : null;
    await (update(
      pelayaran,
    )..where((t) => t.idLokal.equals(idLokalPelayaran))).write(
      PelayaranCompanion(
        status: Value(statusBaru.teks),
        waktuBerangkat: berlayar ? Value(waktuMenit) : const Value.absent(),
        waktuPulangAktual: statusBaru == StatusPelayaran.selesai
            ? Value(waktuMenit)
            : const Value.absent(),
        alasanBatal: Value(alasanBatal),
        // Ditetapkan sekali, saat mulai berlayar.
        denganPengecualian: berlayar
            ? Value(item.any(dikecualikan))
            : const Value.absent(),
      ),
    );
    await _catatStatus(
      idLokalPelayaran: idLokalPelayaran,
      operasi: OperasiSinkron.ubahStatus,
      statusLama: lama.status,
      statusBaru: statusBaru,
      alasan: alasanBatal,
      waktuPerubahan: waktuPerubahan,
      sesi: sesi,
      data: {
        'status_baru': statusBaru.teks,
        if (batal)
          'alasan': alasanBatal
        else
          'waktu': waktuMenit!.toIso8601String(),
      },
    );
    return null;
  });

  /// Menulis satu baris riwayat dan satu operasi antrean. Menurut kontrak,
  /// `id_lokal` riwayat status sama dengan `id_operasi`.
  Future<void> _catatStatus({
    required String idLokalPelayaran,
    required OperasiSinkron operasi,
    required StatusPelayaran statusBaru,
    required DateTime waktuPerubahan,
    required Sesi sesi,
    required Map<String, Object?> data,
    String? statusLama,
    String? alasan,
  }) async {
    final idOperasi = const Uuid().v4();
    await into(riwayat).insert(
      RiwayatCompanion.insert(
        idLokal: idOperasi,
        idLokalPelayaran: idLokalPelayaran,
        jenis: JenisRiwayat.status,
        nilaiLama: Value(statusLama),
        nilaiBaru: statusBaru.teks,
        alasan: Value(alasan),
        waktuPerubahan: waktuPerubahan,
        namaPelaku: sesi.namaLengkap,
        peranPelaku: sesi.peran.name.toUpperCase(),
        sumber: 'offline',
      ),
    );
    await tambahAntreanSinkron(
      idOperasi: idOperasi,
      entitas: EntitasSinkron.pelayaran,
      operasi: operasi,
      idLokal: idLokalPelayaran,
      waktuPerubahan: waktuPerubahan,
      data: jsonEncode(data),
    );
  }

  /// Menjalankan [isi] dalam satu transaksi. Bila gagal, semua batal dan
  /// galatnya diganti [GalatDatabase].
  Future<T> _transaksiAman<T>(Future<T> Function() isi) async {
    try {
      return await transaction(isi);
    } on Exception {
      throw const GalatDatabase();
    }
  }

  Expression<bool> _aktif($PelayaranTable t) => t.status.isIn([
    for (final s in StatusPelayaran.values)
      if (s.aktif) s.teks,
  ]);

  /// Memantau pelayaran satu kapal: yang aktif di atas, lalu yang terbaru.
  Stream<List<DataPelayaran>> pantauDaftarPelayaran(String idKapal) =>
      (select(pelayaran)
            ..where((t) => t.idKapal.equals(idKapal))
            ..orderBy([
              (t) => OrderingTerm.desc(_aktif(t)),
              (t) => OrderingTerm.desc(t.tglRencanaBerangkat),
              (t) => OrderingTerm.desc(t.rowId),
            ]))
          .watch();

  /// Memantau satu pelayaran milik [idKapal] beserta riwayatnya. `null` bila
  /// tidak ada atau milik kapal lain.
  Stream<PelayaranDanRiwayat?> pantauPelayaran({
    required String idLokal,
    required String idKapal,
  }) {
    final kueri =
        select(pelayaran).join([
            leftOuterJoin(
              riwayat,
              riwayat.idLokalPelayaran.equalsExp(pelayaran.idLokal),
            ),
          ])
          ..where(
            pelayaran.idLokal.equals(idLokal) &
                pelayaran.idKapal.equals(idKapal),
          )
          ..orderBy([
            OrderingTerm.asc(riwayat.waktuPerubahan),
            OrderingTerm.asc(riwayat.rowId),
          ]);
    return kueri.watch().map(
      (baris) => baris.isEmpty
          ? null
          : (
              pelayaran: baris.first.readTable(pelayaran),
              riwayat: [for (final b in baris) ?b.readTableOrNull(riwayat)],
            ),
    );
  }

  /// Mengubah estimasi pulang pelayaran dan mencatat riwayat `ESTIMASI` serta
  /// antrean sinkron dalam satu transaksi (SRS-F04, D08, N06).
  ///
  /// Mengembalikan `null` bila tersimpan, atau [Penolakan] bila melanggar
  /// aturan dan tidak ada yang berubah.
  Future<Penolakan?> ubahEstimasiPelayaran({
    required String idLokalPelayaran,
    required DateTime estimasiBaru,
    required String alasan,
    required DateTime waktuPerubahan,
    required Sesi sesi,
    String? idLokalRiwayat,
    String? idOperasiDitolak,
  }) => _transaksiAman(() async {
    if (sesi.peran != Peran.nelayan || sesi.idKapal == null) {
      return const Penolakan('AKSES_DITOLAK', 'Hak akses tidak mencukupi.');
    }
    final lama = await (select(
      pelayaran,
    )..where((t) => t.idLokal.equals(idLokalPelayaran))).getSingleOrNull();
    // Kapal lain dijawab sama dengan data yang tidak ada (SYS-AUTH-3).
    if (lama == null || lama.idKapal != sesi.idKapal) {
      return const Penolakan('TIDAK_DITEMUKAN', 'Data tidak ditemukan.');
    }
    if (lama.status != StatusPelayaran.berlayar.teks) {
      final ditutup =
          lama.status == StatusPelayaran.selesai.teks ||
          lama.status == StatusPelayaran.dibatalkan.teks;
      return ditutup
          ? const Penolakan(
              'PELAYARAN_SUDAH_DITUTUP',
              'Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.',
            )
          : const Penolakan(
              'PELAYARAN_TIDAK_BERLAYAR',
              'Estimasi hanya dapat diubah saat pelayaran Berlayar.',
            );
    }
    final alasanBersih = alasan.trim();
    if (alasanBersih.isEmpty) {
      return const Penolakan(
        'ISIAN_TIDAK_SAH',
        'Alasan perubahan wajib diisi.',
      );
    }

    final idRiwayat = idLokalRiwayat ?? const Uuid().v4();
    final estimasiUtc = estimasiBaru.toUtc();
    final waktuUtc = waktuPerubahan.toUtc();
    final payload = jsonEncode({
      'id_lokal_pelayaran': idLokalPelayaran,
      'estimasi_baru': estimasiUtc.toIso8601String(),
      'alasan': alasanBersih,
    });
    final ditolak = idOperasiDitolak == null
        ? null
        : await _cariDitolak(idOperasiDitolak, sesi: sesi);
    final perbaiki =
        ditolak != null &&
        ditolak.entitas == EntitasSinkron.estimasi &&
        ditolak.operasi == OperasiSinkron.buat &&
        await _idPelayaran(ditolak) == idLokalPelayaran;
    await (update(pelayaran)..where((t) => t.idLokal.equals(idLokalPelayaran)))
        .write(PelayaranCompanion(estimasiPulang: Value(estimasiUtc)));
    if (perbaiki) {
      await (update(
        riwayat,
      )..where((t) => t.idLokal.equals(ditolak.idLokal))).write(
        RiwayatCompanion(
          nilaiBaru: Value(estimasiUtc.toIso8601String()),
          alasan: Value(alasanBersih),
          waktuPerubahan: Value(waktuUtc),
          namaPelaku: Value(sesi.namaLengkap),
          peranPelaku: Value(sesi.peran.name.toUpperCase()),
          sumber: const Value('offline'),
        ),
      );
      await perbaikiOperasiDitolak(
        idOperasiLama: ditolak.idOperasi,
        idOperasiBaru: const Uuid().v4(),
        waktuPerubahan: waktuUtc,
        data: payload,
      );
    } else {
      await into(riwayat).insert(
        RiwayatCompanion.insert(
          idLokal: idRiwayat,
          idLokalPelayaran: idLokalPelayaran,
          jenis: JenisRiwayat.estimasi,
          nilaiLama: Value(lama.estimasiPulang.toUtc().toIso8601String()),
          nilaiBaru: estimasiUtc.toIso8601String(),
          alasan: Value(alasanBersih),
          waktuPerubahan: waktuUtc,
          namaPelaku: sesi.namaLengkap,
          peranPelaku: sesi.peran.name.toUpperCase(),
          sumber: 'offline',
        ),
      );
      await tambahAntreanSinkron(
        idOperasi: const Uuid().v4(),
        entitas: EntitasSinkron.estimasi,
        operasi: OperasiSinkron.buat,
        idLokal: idRiwayat,
        waktuPerubahan: waktuUtc,
        data: payload,
      );
    }
    return null;
  });

  /// Menandai jenis ikan terhapus bila tak dipakai tangkapan/penjualan aktif.
  Future<bool> hapusJenisIkan({
    required String idLokal,
    required DateTime dihapusPada,
  }) => transaction(() async {
    final dipakaiTangkapan =
        await (select(tangkapan)
              ..where(
                (t) => t.idLokalJenis.equals(idLokal) & t.dihapusPada.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (dipakaiTangkapan != null) return false;

    final dipakaiPenjualan =
        await (select(penjualan)
              ..where(
                (t) => t.idLokalJenis.equals(idLokal) & t.dihapusPada.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (dipakaiPenjualan != null) return false;

    final berubah =
        await (update(
              jenisIkan,
            )..where((t) => t.idLokal.equals(idLokal) & t.dihapusPada.isNull()))
            .write(JenisIkanCompanion(dihapusPada: Value(dihapusPada.toUtc())));
    return berubah > 0;
  });

  /// Memeriksa akses Nelayan, keberadaan data, kepemilikan kapal, dan status
  /// Berlayar untuk persinggahan (SRS-F05, SYS-AUTH-2, SYS-AUTH-3).
  Future<({DataPelayaran? pelayaran, DataPersinggahan? lama, Penolakan? galat})>
  _aksesPersinggahan(Sesi sesi, {String? idLokal, String? idPelayaran}) async {
    if (sesi.peran != Peran.nelayan || sesi.idKapal == null) {
      return (
        pelayaran: null,
        lama: null,
        galat: const Penolakan('AKSES_DITOLAK', 'Hak akses tidak mencukupi.'),
      );
    }
    DataPersinggahan? lama;
    var idInduk = idPelayaran;
    if (idLokal != null) {
      lama =
          await (select(persinggahan)..where(
                (t) => t.idLokal.equals(idLokal) & t.dihapusPada.isNull(),
              ))
              .getSingleOrNull();
      if (lama == null) {
        return (
          pelayaran: null,
          lama: null,
          galat: const Penolakan('TIDAK_DITEMUKAN', 'Data tidak ditemukan.'),
        );
      }
      idInduk = lama.idLokalPelayaran;
    }
    final induk = await (select(
      pelayaran,
    )..where((t) => t.idLokal.equals(idInduk!))).getSingleOrNull();
    // Kapal lain dijawab sama dengan data yang tidak ada (SYS-AUTH-3).
    if (induk == null || induk.idKapal != sesi.idKapal) {
      return (
        pelayaran: null,
        lama: null,
        galat: const Penolakan('TIDAK_DITEMUKAN', 'Data tidak ditemukan.'),
      );
    }
    if (induk.status != StatusPelayaran.berlayar.teks) {
      final ditutup =
          induk.status == StatusPelayaran.selesai.teks ||
          induk.status == StatusPelayaran.dibatalkan.teks;
      return (
        pelayaran: null,
        lama: null,
        galat: ditutup
            ? const Penolakan(
                'PELAYARAN_SUDAH_DITUTUP',
                'Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.',
              )
            : const Penolakan(
                'PELAYARAN_TIDAK_BERLAYAR',
                'Persinggahan hanya dapat dicatat saat pelayaran Berlayar.',
              ),
      );
    }
    return (pelayaran: induk, lama: lama, galat: null);
  }

  /// Mencatat persinggahan baru saat pelayaran Berlayar (SRS-F05, D02).
  Future<Penolakan?> catatPersinggahan({
    required String idLokalPelayaran,
    required String lokasi,
    required DateTime tglTiba,
    DateTime? tglBerangkat,
    String? catatan,
    bool konfirmasiTanggal = false,
    required DateTime waktuPerubahan,
    required Sesi sesi,
    String? idLokal,
  }) => _simpanPersinggahan(
    idLokal: idLokal ?? const Uuid().v4(),
    idPelayaran: idLokalPelayaran,
    lokasi: lokasi,
    tglTiba: tglTiba,
    tglBerangkat: tglBerangkat,
    catatan: catatan,
    konfirmasiTanggal: konfirmasiTanggal,
    waktuPerubahan: waktuPerubahan,
    sesi: sesi,
  );

  /// Mengubah persinggahan saat pelayaran Berlayar (SRS-F05, D02).
  Future<Penolakan?> ubahPersinggahan({
    required String idLokal,
    required String lokasi,
    required DateTime tglTiba,
    DateTime? tglBerangkat,
    String? catatan,
    bool konfirmasiTanggal = false,
    required DateTime waktuPerubahan,
    required Sesi sesi,
  }) => _simpanPersinggahan(
    idLokal: idLokal,
    lokasi: lokasi,
    tglTiba: tglTiba,
    tglBerangkat: tglBerangkat,
    catatan: catatan,
    konfirmasiTanggal: konfirmasiTanggal,
    waktuPerubahan: waktuPerubahan,
    sesi: sesi,
  );

  Future<Penolakan?> _simpanPersinggahan({
    required String idLokal,
    String? idPelayaran,
    required String lokasi,
    required DateTime tglTiba,
    DateTime? tglBerangkat,
    String? catatan,
    required bool konfirmasiTanggal,
    required DateTime waktuPerubahan,
    required Sesi sesi,
  }) => _transaksiAman(() async {
    final baru = idPelayaran != null;
    final cek = await _aksesPersinggahan(
      sesi,
      idLokal: baru ? null : idLokal,
      idPelayaran: idPelayaran,
    );
    if (cek.galat != null) return cek.galat;

    final lokasiBersih = lokasi.trim();
    if (lokasiBersih.isEmpty) {
      return const Penolakan(
        'ISIAN_TIDAK_SAH',
        'Lokasi pelabuhan wajib diisi.',
      );
    }
    if (lokasiBersih.length > 100) {
      return const Penolakan(
        'ISIAN_TIDAK_SAH',
        'Lokasi pelabuhan maksimal 100 karakter.',
      );
    }
    final tiba = DateTime(tglTiba.year, tglTiba.month, tglTiba.day);
    final berangkat = tglBerangkat == null
        ? null
        : DateTime(tglBerangkat.year, tglBerangkat.month, tglBerangkat.day);
    if (berangkat != null && berangkat.isBefore(tiba)) {
      return const Penolakan(
        'ISIAN_TIDAK_SAH',
        'Tanggal berangkat tidak boleh sebelum tanggal tiba.',
      );
    }
    final mulai = cek.pelayaran!.waktuBerangkat;
    if (mulai != null) {
      for (final tanggal in [tiba, ?berangkat]) {
        final tolak = periksaTanggalHasil(
          tanggal: tanggal,
          waktuBerangkat: mulai,
          sekarang: waktuPerubahan,
          dikonfirmasi: konfirmasiTanggal,
        );
        if (tolak != null) return tolak;
      }
    }

    String iso(DateTime d) => d.toIso8601String().substring(0, 10);
    final idInduk = cek.pelayaran!.idLokal;
    final tibaIso = iso(tiba);
    final berangkatIso = berangkat == null ? null : iso(berangkat);
    final catatanBersih = (catatan?.trim().isEmpty ?? true)
        ? null
        : catatan!.trim();
    final baris = PersinggahanCompanion.insert(
      idLokal: idLokal,
      idLokalPelayaran: idInduk,
      lokasi: lokasiBersih,
      tglTiba: tibaIso,
      tglBerangkat: Value(berangkatIso),
      catatan: Value(catatanBersih),
    );
    if (baru) {
      await into(persinggahan).insert(baris);
    } else {
      await (update(
        persinggahan,
      )..where((t) => t.idLokal.equals(idLokal))).write(baris);
    }
    await tambahAntreanSinkron(
      idOperasi: const Uuid().v4(),
      entitas: EntitasSinkron.persinggahan,
      operasi: baru ? OperasiSinkron.buat : OperasiSinkron.ubah,
      idLokal: idLokal,
      waktuPerubahan: waktuPerubahan,
      data: jsonEncode({
        'id_lokal_pelayaran': idInduk,
        'lokasi': lokasiBersih,
        'tgl_tiba': tibaIso,
        'tgl_berangkat': berangkatIso,
        'catatan': catatanBersih,
        'konfirmasi_tanggal': konfirmasiTanggal,
      }),
    );
    return null;
  });

  /// Menandai persinggahan terhapus bila tak dipakai penjualan aktif
  /// (SRS-F05, SYS-DATA-2, SYS-DATA-3).
  Future<Penolakan?> hapusPersinggahan({
    required String idLokal,
    required DateTime dihapusPada,
    required Sesi sesi,
  }) => _transaksiAman(() async {
    final cek = await _aksesPersinggahan(sesi, idLokal: idLokal);
    if (cek.galat != null) return cek.galat;
    final dipakai =
        await (select(penjualan)
              ..where(
                (t) =>
                    t.idLokalPersinggahan.equals(idLokal) &
                    t.dihapusPada.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (dipakai != null) {
      return Penolakan(
        'MASIH_DIPAKAI',
        '${cek.lama!.lokasi} sudah dipakai dan tidak bisa dihapus.',
      );
    }
    final waktuUtc = dihapusPada.toUtc();
    await (update(persinggahan)..where((t) => t.idLokal.equals(idLokal))).write(
      PersinggahanCompanion(dihapusPada: Value(waktuUtc)),
    );
    if (await bersihkanAntreanSebelumHapus(idLokal)) {
      await tambahAntreanSinkron(
        idOperasi: const Uuid().v4(),
        entitas: EntitasSinkron.persinggahan,
        operasi: OperasiSinkron.hapus,
        idLokal: idLokal,
        waktuPerubahan: waktuUtc,
      );
    }
    return null;
  });

  /// Menandai perbekalan terhapus bila tak dipakai pembelian aktif.
  Future<bool> hapusPerbekalan({
    required String idLokal,
    required DateTime dihapusPada,
  }) => transaction(() async {
    final dipakai =
        await (select(biaya)
              ..where(
                (t) =>
                    t.idLokalPerbekalan.equals(idLokal) &
                    t.dihapusPada.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (dipakai != null) return false;

    final berubah =
        await (update(
              perbekalan,
            )..where((t) => t.idLokal.equals(idLokal) & t.dihapusPada.isNull()))
            .write(
              PerbekalanCompanion(dihapusPada: Value(dihapusPada.toUtc())),
            );
    return berubah > 0;
  });
}
