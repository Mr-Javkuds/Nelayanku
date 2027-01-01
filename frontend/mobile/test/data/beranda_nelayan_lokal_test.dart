import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/beranda_nelayan_lokal.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/catatan/catatan.dart' show GalatCatatan;

Sesi _sesi({Peran peran = Peran.nelayan, String? idKapal = 'k-1'}) => Sesi(
  token: 'tok',
  peran: peran,
  idPengguna: 'u-1',
  namaLengkap: 'Budi',
  idKapal: idKapal,
  kedaluwarsa: DateTime.utc(2028),
);

void main() {
  late DatabaseLokal db;
  final kini = DateTime.utc(2027, 1, 10, 8);

  setUp(() => db = DatabaseLokal.memori());
  tearDown(() => db.close());

  Future<void> isiPelayaran({
    required String id,
    required String idKapal,
    required String status,
    required DateTime estimasi,
  }) => db
      .into(db.pelayaran)
      .insert(
        PelayaranCompanion.insert(
          idLokal: id,
          idKapal: idKapal,
          status: status,
          tglRencanaBerangkat: '2027-01-05',
          estimasiPulang: estimasi,
        ),
      );

  test('menolak peran selain Nelayan dan akun tanpa kapal', () async {
    for (final s in [_sesi(peran: Peran.pengelola), _sesi(idKapal: null)]) {
      await expectLater(
        () => bacaBerandaNelayan(db, sesi: s, sekarang: kini),
        throwsA(
          isA<GalatCatatan>().having(
            (e) => e.pesan,
            'pesan',
            'Hak akses tidak mencukupi.',
          ),
        ),
      );
    }
  });

  test('keadaan kosong dan tidak membaca pelayaran kapal lain', () async {
    await isiPelayaran(
      id: 'p-lain',
      idKapal: 'k-2',
      status: 'Berlayar',
      estimasi: DateTime.utc(2027, 1, 20),
    );
    await db
        .into(db.perbekalan)
        .insert(
          PerbekalanCompanion.insert(
            idLokal: 'pb-1',
            namaItem: 'Solar',
            kategori: 'BBM',
            satuan: 'liter',
            stokMinimumX100: 5000,
            stokX100: 5000,
          ),
        );
    await db
        .into(db.perawatan)
        .insert(
          PerawatanCompanion.insert(
            idLokal: 'pw-1',
            jenis: 'Rutin',
            tanggal: '2027-01-12',
            deskripsi: 'Servis mesin bantu',
            biaya: 1000000,
            status: 'Terjadwal',
          ),
        );

    final data = await bacaBerandaNelayan(db, sesi: _sesi(), sekarang: kini);
    expect(data.keadaan, KeadaanBeranda.kosong);
    expect(data.pelayaranAktif, isNull);
    expect(data.selisihHari, isNull);
    expect(data.stokIkan, isEmpty);
    expect(data.labaRugi, isNull);
    expect(data.perbekalanStokRendah.map((e) => e.isian.nama), ['Solar']);
    expect(data.perawatanTerdekat?.isian.deskripsi, 'Servis mesin bantu');
  });

  test('keadaan Persiapan menghitung checklist belum siap', () async {
    await isiPelayaran(
      id: 'p-1',
      idKapal: 'k-1',
      status: 'Persiapan',
      estimasi: DateTime.utc(2027, 1, 15),
    );
    await db.batch((b) {
      b.insertAll(db.checklist, [
        ChecklistCompanion.insert(
          idLokal: 'c-1',
          idLokalPelayaran: 'p-1',
          namaItem: 'Solar',
          kategori: 'BBM',
          status: 'Siap',
        ),
        ChecklistCompanion.insert(
          idLokal: 'c-2',
          idLokalPelayaran: 'p-1',
          namaItem: 'Es',
          kategori: 'Es/Freezer',
          status: 'Dikecualikan',
          alasanPengecualian: const Value('Dibeli di pelabuhan'),
        ),
        ChecklistCompanion.insert(
          idLokal: 'c-3',
          idLokalPelayaran: 'p-1',
          namaItem: 'P3K',
          kategori: 'Obat',
          status: 'Belum siap',
        ),
        ChecklistCompanion.insert(
          idLokal: 'c-4',
          idLokalPelayaran: 'p-1',
          namaItem: 'Jaring',
          kategori: 'Alat tangkap',
          status: 'Dikecualikan',
        ),
      ]);
    });

    final data = await bacaBerandaNelayan(db, sesi: _sesi(), sekarang: kini);
    expect(data.keadaan, KeadaanBeranda.persiapan);
    expect(data.selisihHari, 5);
    expect(data.checklistBelumSiap, 2);
    expect(data.stokIkan, isEmpty);
    expect(data.labaRugi?.isFinal, isFalse);
  });

  test('keadaan Berlayar dan estimasiTerlewat menghitung stok dan laba/rugi termasuk pembelian', () async {
    await isiPelayaran(
      id: 'p-1',
      idKapal: 'k-1',
      status: 'Berlayar',
      estimasi: DateTime.utc(2027, 1, 17),
    );
    await db.batch((b) {
      b.insert(
        db.tangkapan,
        TangkapanCompanion.insert(
          idLokal: 't-1',
          idLokalPelayaran: 'p-1',
          idLokalJenis: 'j-1',
          tanggal: '2027-01-06',
          beratX100: 100000,
          namaIkan: 'Tongkol',
        ),
      );
      b.insert(
        db.penjualan,
        PenjualanCompanion.insert(
          idLokal: 'pj-1',
          idLokalPelayaran: 'p-1',
          idLokalJenis: 'j-1',
          tanggal: '2027-01-07',
          lokasi: 'Juwana',
          jumlahX100: 40000,
          hargaPerKg: 25000,
          namaIkan: 'Tongkol',
          totalHarga: const Value(10000000),
        ),
      );
      b.insert(
        db.biaya,
        BiayaCompanion.insert(
          idLokal: 'b-1',
          idLokalPelayaran: const Value('p-1'),
          kategori: 'Pelabuhan',
          tanggal: '2027-01-07',
          jumlah: 1000000,
        ),
      );
      b.insert(
        db.perbekalan,
        PerbekalanCompanion.insert(
          idLokal: 'pb-1',
          namaItem: 'Es',
          kategori: 'Es/Freezer',
          satuan: 'balok',
          stokMinimumX100: 1000,
          stokX100: 2000,
        ),
      );
      b.insert(
        db.biaya,
        BiayaCompanion.insert(
          idLokal: 'b-2',
          idLokalPelayaran: const Value('p-1'),
          idLokalPerbekalan: const Value('pb-1'),
          kategori: 'Perbekalan',
          tanggal: '2027-01-07',
          jumlah: 2000000,
          kuantitasX100: const Value(1000),
          hargaSatuan: const Value(200000),
        ),
      );
      b.insert(
        db.perawatan,
        PerawatanCompanion.insert(
          idLokal: 'pw-1',
          idLokalPelayaran: const Value('p-1'),
          jenis: 'Perbaikan',
          tanggal: '2027-01-08',
          deskripsi: 'Las lambung',
          biaya: 500000,
          status: 'Selesai',
        ),
      );
    });

    final berlayar = await bacaBerandaNelayan(
      db,
      sesi: _sesi(),
      sekarang: kini,
    );
    expect(berlayar.keadaan, KeadaanBeranda.berlayar);
    expect(berlayar.selisihHari, 7);
    expect(berlayar.stokIkan, [(namaIkan: 'Tongkol', stokX100: 60000)]);
    expect(berlayar.perbekalanStokRendah, isEmpty);
    expect(berlayar.perawatanTerdekat, isNull);
    expect(berlayar.labaRugi?.pendapatan, 10000000);
    expect(berlayar.labaRugi?.biayaOperasional, 3000000);
    expect(berlayar.labaRugi?.biayaPerawatan, 500000);
    expect(berlayar.labaRugi?.labaRugi, 6500000);
    expect(berlayar.labaRugi?.isFinal, isFalse);

    final terlewat = await bacaBerandaNelayan(
      db,
      sesi: _sesi(),
      sekarang: DateTime.utc(2027, 1, 20),
    );
    expect(terlewat.keadaan, KeadaanBeranda.estimasiTerlewat);
    expect(terlewat.selisihHari, -3);
  });

  test(
    'selisihHari mengikuti tanggal lokal saat lintas tengah malam UTC',
    () async {
      int harapan(DateTime est, DateTime waktu) {
        final e = est.toLocal();
        final w = waktu.toLocal();
        return DateTime.utc(
          e.year,
          e.month,
          e.day,
        ).difference(DateTime.utc(w.year, w.month, w.day)).inDays;
      }

      // Di WIB (UTC+7): 10 Jan 18:00Z = 11 Jan 01:00; 10 Jan 10:00Z = 10 Jan 17:00.
      final estDepan = DateTime.utc(2027, 1, 10, 18);
      final kiniDepan = DateTime.utc(2027, 1, 10, 10);
      await isiPelayaran(
        id: 'p-malam',
        idKapal: 'k-1',
        status: 'Berlayar',
        estimasi: estDepan,
      );
      final depan = await bacaBerandaNelayan(
        db,
        sesi: _sesi(),
        sekarang: kiniDepan,
      );
      expect(depan.keadaan, KeadaanBeranda.berlayar);
      expect(depan.selisihHari, harapan(estDepan, kiniDepan));
      if (DateTime.now().timeZoneOffset == const Duration(hours: 7)) {
        expect(depan.selisihHari, 1);
      }

      // Kasus negatif/terlewat: di WIB, estimasi 10 Jan 17:00 vs kini 11 Jan 01:00.
      final estLewat = DateTime.utc(2027, 1, 10, 10);
      final kiniLewat = DateTime.utc(2027, 1, 10, 18);
      await (db.update(db.pelayaran)..where((t) => t.idLokal.equals('p-malam')))
          .write(PelayaranCompanion(estimasiPulang: Value(estLewat)));
      final lewat = await bacaBerandaNelayan(
        db,
        sesi: _sesi(),
        sekarang: kiniLewat,
      );
      expect(lewat.keadaan, KeadaanBeranda.estimasiTerlewat);
      expect(lewat.selisihHari, harapan(estLewat, kiniLewat));
      if (DateTime.now().timeZoneOffset == const Duration(hours: 7)) {
        expect(lewat.selisihHari, -1);
      }
    },
  );
}
