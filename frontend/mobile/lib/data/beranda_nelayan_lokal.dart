import 'package:domain/domain.dart'
    show Keuangan, StatusPelayaran, hitungKeuangan;
import 'package:drift/drift.dart';

import '../app/peran.dart';
import '../fitur/biaya/biaya.dart' show biayaPembelian;
import '../fitur/catatan/catatan.dart' show GalatCatatan;
import '../fitur/pantauan/pantauan.dart' show StokIkan;
import '../fitur/perawatan/perawatan.dart'
    show CatatanPerawatan, perawatanTerjadwal;
import '../fitur/perbekalan/perbekalan.dart' show ItemPerbekalan, stokRendah;
import 'database_lokal.dart';
import 'layanan_biaya_lokal.dart';
import 'layanan_laba_rugi_lokal.dart';
import 'layanan_perawatan_lokal.dart';
import 'layanan_perbekalan_lokal.dart';
import 'sesi.dart';
import 'stok_ikan_lokal.dart';
import 'tabel_pelayaran.dart';

/// Keadaan tampilan utama Beranda Nelayan (SRS-F12, NEL-02).
enum KeadaanBeranda { kosong, persiapan, berlayar, estimasiTerlewat }

/// Ringkasan seluruh data Beranda Nelayan untuk kapal pada sesi aktif.
typedef DataBerandaNelayan = ({
  KeadaanBeranda keadaan,
  DataPelayaran? pelayaranAktif,

  /// Selisih hari menuju estimasi pulang (negatif = sudah terlewat).
  /// `null` bila belum ada pelayaran aktif.
  int? selisihHari,
  int checklistBelumSiap,
  List<StokIkan> stokIkan,
  List<ItemPerbekalan> perbekalanStokRendah,
  CatatanPerawatan? perawatanTerdekat,
  Keuangan? labaRugi,
});

/// Membaca semua data Beranda Nelayan dari database lokal khusus kapal di
/// [sesi] (SRS-F12, D05, N07). Memakai ulang fungsi baca dan hitung yang sudah
/// ada. Menolak peran selain Nelayan atau akun tanpa kapal.
Future<DataBerandaNelayan> bacaBerandaNelayan(
  DatabaseLokal db, {
  required Sesi sesi,
  DateTime? sekarang,
}) async {
  if (sesi.peran != Peran.nelayan || sesi.idKapal == null) {
    throw const GalatCatatan('Hak akses tidak mencukupi.');
  }
  final idKapal = sesi.idKapal!;
  final kini = (sekarang ?? DateTime.now()).toUtc();

  final pelayaran =
      await (db.select(db.pelayaran)
            ..where(
              (t) =>
                  t.idKapal.equals(idKapal) &
                  t.status.isIn([
                    StatusPelayaran.persiapan.teks,
                    StatusPelayaran.berlayar.teks,
                  ]),
            )
            ..limit(1))
          .getSingleOrNull();

  final perbekalan = await LayananPerbekalanLokal(db, sesi.namaLengkap).muat();
  final stokRendahDaftar = perbekalan.item.where(stokRendah).toList();
  final perawatan = await LayananPerawatanLokal(db).muat();
  final terdekat = perawatanTerjadwal(perawatan.catatan).firstOrNull;

  if (pelayaran == null) {
    return (
      keadaan: KeadaanBeranda.kosong,
      pelayaranAktif: null,
      selisihHari: null,
      checklistBelumSiap: 0,
      stokIkan: const <StokIkan>[],
      perbekalanStokRendah: stokRendahDaftar,
      perawatanTerdekat: terdekat,
      labaRugi: null,
    );
  }

  final persiapan = pelayaran.status == StatusPelayaran.persiapan.teks;
  final terlewat = !persiapan && kini.isAfter(pelayaran.estimasiPulang.toUtc());
  final keadaan = persiapan
      ? KeadaanBeranda.persiapan
      : terlewat
      ? KeadaanBeranda.estimasiTerlewat
      : KeadaanBeranda.berlayar;

  final kiniLokal = kini.toLocal();
  final hariKini = DateTime.utc(kiniLokal.year, kiniLokal.month, kiniLokal.day);
  final estLokal = pelayaran.estimasiPulang.toLocal();
  final hariEst = DateTime.utc(estLokal.year, estLokal.month, estLokal.day);
  final selisihHari = hariEst.difference(hariKini).inDays;

  var belumSiap = 0;
  if (persiapan) {
    final item =
        await (db.select(db.checklist)..where(
              (t) =>
                  t.idLokalPelayaran.equals(pelayaran.idLokal) &
                  t.dihapusPada.isNull(),
            ))
            .get();
    belumSiap = item.where((i) {
      final dikecualikan =
          i.status == NilaiStatusChecklist.dikecualikan &&
          (i.alasanPengecualian ?? '').trim().isNotEmpty;
      return i.status != NilaiStatusChecklist.siap && !dikecualikan;
    }).length;
  }

  final stokIkan = persiapan
      ? const <StokIkan>[]
      : await bacaStokIkan(db, idKapal, pelayaran.idLokal);

  final biaya = await LayananBiayaLokal(db).muat();
  final semuaBiaya = [...biaya.catatan, ...biayaPembelian(perbekalan)];
  final (kode: _, :status, :penjualan) = await LayananLabaRugiLokal(
    db,
    idKapal,
  ).muat(pelayaran.idLokal);
  final keuangan = hitungKeuangan(
    idPelayaran: pelayaran.idLokal,
    ditutup: !status.aktif,
    penjualan: penjualan,
    biaya: [
      for (final (:isian, idLokal: _, pembelian: _) in semuaBiaya)
        (idPelayaran: isian.pelayaran?.idLokal, jumlah: isian.jumlah),
    ],
    perawatan: [
      for (final (:isian, idLokal: _) in perawatan.catatan)
        (idPelayaran: isian.pelayaran?.idLokal, jumlah: isian.biaya),
    ],
  );

  return (
    keadaan: keadaan,
    pelayaranAktif: pelayaran,
    selisihHari: selisihHari,
    checklistBelumSiap: belumSiap,
    stokIkan: stokIkan,
    perbekalanStokRendah: stokRendahDaftar,
    perawatanTerdekat: terdekat,
    labaRugi: keuangan,
  );
}

/// Memantau perubahan tabel lokal yang dibaca Beranda Nelayan (SRS-F12,
/// NEL-02), khusus kapal pada [sesi], tanpa polling waktu.
Stream<DataBerandaNelayan> pantauBerandaNelayan(
  DatabaseLokal db, {
  required Sesi sesi,
  DateTime? sekarang,
}) async* {
  yield await bacaBerandaNelayan(db, sesi: sesi, sekarang: sekarang);
  final pantauan = TableUpdateQuery.onAllTables([
    db.pelayaran,
    db.checklist,
    db.jenisIkan,
    db.tangkapan,
    db.penjualan,
    db.perbekalan,
    db.biaya,
    db.perawatan,
  ]);
  await for (final _ in db.tableUpdates(pantauan)) {
    yield await bacaBerandaNelayan(db, sesi: sesi, sekarang: sekarang);
  }
}
