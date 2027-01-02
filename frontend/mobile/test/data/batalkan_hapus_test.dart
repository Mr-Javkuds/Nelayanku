import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/layanan_hasil_lokal.dart';
import 'package:nelayanku/data/layanan_perbekalan_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/stok_ikan_lokal.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/data/tabel_pelayaran.dart' show JenisRiwayat;
import 'package:nelayanku/fitur/catatan/catatan.dart';

final _sesi = Sesi(
  token: 't',
  peran: Peran.nelayan,
  idPengguna: 'u1',
  namaLengkap: 'Sutrisno',
  idKapal: 'k1',
  kedaluwarsa: DateTime.utc(2100),
);

void main() {
  late DatabaseLokal db;

  setUp(() => db = DatabaseLokal.memori());
  tearDown(() => db.close());

  /// Server menolak operasi terakhir di antrean.
  Future<String> tolakTerakhir([String kode = 'DITOLAK']) async {
    final id = (await db.ambilAntreanMenunggu()).last.idOperasi;
    await db.terapkanHasilSync([
      HasilSinkronOperasi.ditolak(id, kodePenolakan: kode),
    ]);
    return id;
  }

  Future<void> terimaSemua() async => db.terapkanHasilSync([
    for (final o in await db.ambilAntreanMenunggu())
      HasilSinkronOperasi.diterima(o.idOperasi),
  ]);

  Matcher galat(String isi) => throwsA(
    isA<GalatCatatan>().having((g) => g.pesan, 'pesan', contains(isi)),
  );

  group('pembelian', () {
    late LayananPerbekalanLokal layanan;
    late String item;

    Future<int> stok() async => (await layanan.muat()).item.single.stokX100;

    /// Stok awal 50, beli 100, lalu pembeliannya dihapus.
    setUp(() async {
      layanan = LayananPerbekalanLokal(db, 'Sutrisno');
      await layanan.tambahItem((
        nama: 'Es balok',
        kategori: 'Es/Freezer',
        satuan: 'balok',
        minimumX100: 0,
      ), stokAwalX100: 5000);
      item = (await layanan.muat()).item.single.idLokal;
      await layanan.catatPembelian((
        idItem: item,
        pemasok: null,
        kuantitasX100: 10000,
        hargaSatuan: 25000,
        tanggal: DateTime(2026, 12, 24),
        pelayaran: null,
      ));
      await terimaSemua();
      await layanan.hapusPembelian(
        (await layanan.muat()).pembelian.single.idLokal,
      );
    });

    test('batalkan hapus mengembalikan data dan stok satu kali', () async {
      final id = await tolakTerakhir();
      expect(await stok(), 5000);

      expect(await db.batalkanHapus(id, sesi: _sesi), isTrue);
      expect(await db.batalkanHapus(id, sesi: _sesi), isFalse);
      expect((await layanan.muat()).pembelian, hasLength(1));
      expect(await stok(), 15000);
      expect(await db.ambilAntreanDitolak(sesi: _sesi), isEmpty);
      expect(await db.ambilAntreanMenunggu(), isEmpty);
    });

    test('stok yang disesuaikan setelah dihapus tidak ditimpa', () async {
      final id = await tolakTerakhir();
      await layanan.sesuaikanStok(item, stokBaruX100: 7000, alasan: 'dihitung');

      expect(await db.batalkanHapus(id, sesi: _sesi), isTrue);
      expect((await layanan.muat()).pembelian, hasLength(1));
      expect(await stok(), 7000);
    });

    test('ditolak selama itemnya masih terhapus', () async {
      final id = await tolakTerakhir();
      await layanan.hapusItem(item);
      final idHapusItem = await tolakTerakhir('MASIH_DIPAKAI');

      await expectLater(
        db.batalkanHapus(id, sesi: _sesi),
        galat('Es balok sudah dihapus'),
      );
      expect((await layanan.muat()).pembelian, isEmpty);
      expect(await db.ambilAntreanDitolak(sesi: _sesi), hasLength(2));

      await db.batalkanHapus(idHapusItem, sesi: _sesi);
      expect(await db.batalkanHapus(id, sesi: _sesi), isTrue);
      expect(await stok(), 15000);
    });

    test('data yang tidak ada di server tetap terhapus dan selesai', () async {
      await tolakTerakhir('TIDAK_DITEMUKAN');
      expect(await db.ambilAntreanDitolak(sesi: _sesi), isEmpty);
      expect(await db.ambilAntreanMenunggu(), isEmpty);
      expect((await layanan.muat()).pembelian, isEmpty);
      expect(await stok(), 5000);

      // Kode yang sama untuk "ubah" tetap harus diperbaiki pengguna.
      await layanan.sesuaikanStok(item, stokBaruX100: 7000, alasan: 'dihitung');
      await tolakTerakhir('TIDAK_DITEMUKAN');
      expect(await db.ambilAntreanDitolak(sesi: _sesi), hasLength(1));
    });
  });

  /// Pelayaran p1 sedang Berlayar dengan tangkapan 400 kg Tongkol.
  Future<(LayananHasilLokal, String)> tangkap() async {
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p1',
            idKapal: 'k1',
            status: 'Berlayar',
            tglRencanaBerangkat: '2026-12-20',
            waktuBerangkat: Value(DateTime.utc(2026, 12, 20)),
            estimasiPulang: DateTime.utc(2100),
          ),
        );
    final layanan = LayananHasilLokal(db, _sesi);
    final idJenis = await layanan.tambahJenis(nama: 'Tongkol');
    await layanan.catatTangkapan((
      idJenis: idJenis,
      tanggal: DateTime(2026, 12, 21),
      lokasiPerairan: null,
      beratX100: 40000,
    ));
    return (layanan, idJenis);
  }

  Future<void> jual(LayananHasilLokal layanan, String idJenis) =>
      layanan.catatPenjualan((
        idJenis: idJenis,
        idPersinggahan: null,
        tanggal: DateTime(2026, 12, 21),
        lokasi: 'Ambon',
        jumlahX100: 40000,
        hargaPerKg: 20000,
        pembeli: null,
      ), tanggalDikonfirmasi: true);

  Future<void> tutupPelayaran() => db
      .update(db.pelayaran)
      .write(const PelayaranCompanion(status: Value('Selesai')));

  test('batalkan hapus penjualan ditolak bila stok ikan minus (D03)', () async {
    final (layanan, idJenis) = await tangkap();
    Future<void> jualSemua() => jual(layanan, idJenis);
    await jualSemua();
    await terimaSemua();
    await layanan.hapusPenjualan(
      (await layanan.muat()).penjualan.single.idLokal,
    );
    final id = await tolakTerakhir();
    await jualSemua();

    await expectLater(
      db.batalkanHapus(id, sesi: _sesi),
      galat('Stok Tongkol tidak cukup'),
    );
    expect((await layanan.muat()).penjualan, hasLength(1));
    expect((await db.ambilAntreanDitolak(sesi: _sesi)).single.idOperasi, id);

    await layanan.hapusPenjualan(
      (await layanan.muat()).penjualan.single.idLokal,
    );
    expect(await db.batalkanHapus(id, sesi: _sesi), isTrue);
  });

  test('batalkan hapus tangkapan mengembalikan stok ikan', () async {
    final (layanan, _) = await tangkap();
    await terimaSemua();
    await layanan.hapusTangkapan(
      (await layanan.muat()).tangkapan.single.idLokal,
    );
    final id = await tolakTerakhir();
    expect(await bacaStokIkan(db, 'k1', 'p1'), isEmpty);

    expect(await db.batalkanHapus(id, sesi: _sesi), isTrue);
    expect((await bacaStokIkan(db, 'k1', 'p1')).single.stokX100, 40000);
  });

  test('batalkan hapus jenis ikan ditolak bila nama aktif sudah ada', () async {
    final layanan = LayananHasilLokal(db, _sesi);
    final idLama = await layanan.tambahJenis(nama: 'Tongkol');
    await terimaSemua();
    await layanan.hapusJenis(idLama);
    final idHapus = await tolakTerakhir('MASIH_DIPAKAI');
    await layanan.tambahJenis(nama: 'tongkol');

    await expectLater(
      db.batalkanHapus(idHapus, sesi: _sesi),
      galat('Jenis ikan sudah ada.'),
    );
    expect(
      (await layanan.muat()).jenis.map((j) => j.idLokal),
      isNot(contains(idLama)),
    );
    expect(
      (await db.ambilAntreanDitolak(sesi: _sesi)).single.idOperasi,
      idHapus,
    );
  });

  test(
    'batalkan hapus tangkapan dan penjualan ditolak selama jenis ikan terhapus',
    () async {
      final (layanan, idJenis) = await tangkap();
      await jual(layanan, idJenis);
      await terimaSemua();
      final idJual = (await layanan.muat()).penjualan.single.idLokal;
      final idTangkap = (await layanan.muat()).tangkapan.single.idLokal;
      await layanan.hapusPenjualan(idJual);
      final opHapusJual = await tolakTerakhir();
      await layanan.hapusTangkapan(idTangkap);
      final opHapusTangkap = await tolakTerakhir();
      await layanan.hapusJenis(idJenis);
      final opHapusJenis = await tolakTerakhir('MASIH_DIPAKAI');

      await expectLater(
        db.batalkanHapus(opHapusTangkap, sesi: _sesi),
        galat('Tongkol sudah dihapus.'),
      );
      await expectLater(
        db.batalkanHapus(opHapusJual, sesi: _sesi),
        galat('Tongkol sudah dihapus.'),
      );
      expect((await layanan.muat()).tangkapan, isEmpty);
      expect((await layanan.muat()).penjualan, isEmpty);

      expect(await db.batalkanHapus(opHapusJenis, sesi: _sesi), isTrue);
      expect(await db.batalkanHapus(opHapusTangkap, sesi: _sesi), isTrue);
      expect(await db.batalkanHapus(opHapusJual, sesi: _sesi), isTrue);
    },
  );

  test(
    'jenis ikan dibuat lalu dihapus offline, buat ditolak: antrean bersih',
    () async {
      final layanan = LayananHasilLokal(db, _sesi);
      final id = await layanan.tambahJenis(nama: 'Tongkol');
      final buat = (await db.ambilAntreanMenunggu()).single.idOperasi;
      await layanan.hapusJenis(id);
      expect(await db.ambilAntreanMenunggu(), hasLength(2));

      await db.terapkanHasilSync([
        HasilSinkronOperasi.ditolak(
          buat,
          kodePenolakan: 'NAMA_IKAN_DIPAKAI',
          pesanPenolakan: 'Jenis ikan sudah ada.',
        ),
      ]);
      expect(await db.ambilAntreanDitolak(sesi: _sesi), isEmpty);
      expect(await db.ambilAntreanMenunggu(), isEmpty);
      expect((await layanan.muat()).jenis, isEmpty);
    },
  );

  group('buang data ditolak', () {
    test('tangkapan dan penjualan dari pelayaran yang ditutup', () async {
      final (layanan, idJenis) = await tangkap();
      final tangkapan = await tolakTerakhir();
      await jual(layanan, idJenis);
      final penjualan = await tolakTerakhir('STOK_TIDAK_CUKUP');
      expect(await db.hitungDitolakPelayaran('p1'), 2);
      expect(await db.hitungDitolakPelayaran('p2'), 0);
      // Selama masih Berlayar, datanya harus diperbaiki.
      expect(await db.buangDataDitolak(tangkapan, sesi: _sesi), isFalse);

      await tutupPelayaran();
      await expectLater(
        db.buangDataDitolak(tangkapan, sesi: _sesi),
        galat('Buang penjualannya lebih dulu'),
      );
      expect(await db.select(db.tangkapan).get(), hasLength(1));
      expect(await db.hitungDitolakPelayaran('p1'), 2);

      expect(await db.buangDataDitolak(penjualan, sesi: _sesi), isTrue);
      expect(await db.buangDataDitolak(tangkapan, sesi: _sesi), isTrue);
      expect(await db.select(db.tangkapan).get(), isEmpty);
      expect(await db.select(db.penjualan).get(), isEmpty);
      // Yang tersisa hanya jenis ikan, karena tidak terkait pelayaran.
      final sisa = await db.select(db.antreanSinkron).get();
      expect(sisa.single.entitas, EntitasSinkron.jenisIkan);
    });

    test('"ubah" dan "hapus" yang ditolak tidak bisa dibuang', () async {
      final (layanan, idJenis) = await tangkap();
      await terimaSemua();
      final id = (await layanan.muat()).tangkapan.single.idLokal;
      await layanan.ubahTangkapan(id, (
        idJenis: idJenis,
        tanggal: DateTime(2026, 12, 21),
        lokasiPerairan: null,
        beratX100: 50000,
      ));
      final ubah = await tolakTerakhir();
      await layanan.hapusTangkapan(id);
      final hapus = await tolakTerakhir();
      await tutupPelayaran();

      expect(await db.hitungDitolakPelayaran('p1'), 1);
      expect(await db.buangDataDitolak(ubah, sesi: _sesi), isFalse);
      expect(await db.buangDataDitolak(hapus, sesi: _sesi), isFalse);
      expect(await db.select(db.tangkapan).get(), hasLength(1));
    });

    test('pembelian mengurangi stok, dan ditolak bila stok minus', () async {
      await tangkap();
      final layanan = LayananPerbekalanLokal(db, 'Sutrisno');
      await layanan.tambahItem((
        nama: 'Solar',
        kategori: 'BBM',
        satuan: 'liter',
        minimumX100: 0,
      ), stokAwalX100: 5000);
      await layanan.catatPembelian((
        idItem: (await layanan.muat()).item.single.idLokal,
        pemasok: null,
        kuantitasX100: 10000,
        hargaSatuan: 6800,
        tanggal: DateTime(2026, 12, 21),
        pelayaran: (idLokal: 'p1', kode: null, ditutup: false),
      ));
      final id = await tolakTerakhir();
      await tutupPelayaran();
      Future<void> isiStok(int stok) => db
          .update(db.perbekalan)
          .write(PerbekalanCompanion(stokX100: Value(stok)));

      await isiStok(9000);
      await expectLater(
        db.buangDataDitolak(id, sesi: _sesi),
        galat('Stok Solar tinggal 90 liter. Sesuaikan stok lebih dulu.'),
      );
      expect((await layanan.muat()).pembelian, hasLength(1));

      await isiStok(15000);
      expect(await db.buangDataDitolak(id, sesi: _sesi), isTrue);
      expect((await layanan.muat()).item.single.stokX100, 5000);
      expect(await db.select(db.biaya).get(), isEmpty);
    });

    test('turunan yang belum sampai ke server ikut dibuang', () async {
      final (layanan, idJenis) = await tangkap();
      await jual(layanan, idJenis);
      final antrean = await db.ambilAntreanMenunggu();
      await db
          .into(db.persinggahan)
          .insert(
            PersinggahanCompanion.insert(
              idLokal: 'id-singgah',
              idLokalPelayaran: 'p1',
              lokasi: 'Ambon',
              tglTiba: '2026-12-21',
            ),
          );
      await db.tambahAntreanSinkron(
        idOperasi: 'singgah',
        entitas: EntitasSinkron.persinggahan,
        operasi: OperasiSinkron.buat,
        idLokal: 'id-singgah',
        waktuPerubahan: DateTime.utc(2026, 12, 21),
      );
      await (db.update(
        db.penjualan,
      )..where((t) => t.idLokal.equals(antrean.last.idLokal))).write(
        const PenjualanCompanion(idLokalPersinggahan: Value('id-singgah')),
      );
      await (db.update(
        db.antreanSinkron,
      )..where((t) => t.idOperasi.equals(antrean.last.idOperasi))).write(
        const AntreanSinkronCompanion(
          data: Value('{"id_lokal_persinggahan":"id-singgah"}'),
        ),
      );
      await db.terapkanHasilSync([
        const HasilSinkronOperasi.ditolak('singgah'),
        HasilSinkronOperasi.ditolak(
          antrean.last.idOperasi,
          kodePenolakan: 'INDUK_DITOLAK',
        ),
      ]);
      await tutupPelayaran();

      expect(await db.buangDataDitolak('singgah', sesi: _sesi), isTrue);
      expect(await db.select(db.persinggahan).get(), isEmpty);
      expect(await db.select(db.penjualan).get(), isEmpty);
      expect(await db.select(db.tangkapan).get(), hasLength(1));
      expect(await db.select(db.antreanSinkron).get(), hasLength(2));
    });
  });

  test(
    'kirim ulang pelayaran memakai id baru dan melepas turunannya',
    () async {
      await db.bukaPelayaran(
        rencanaBerangkat: DateTime(2027, 1, 5),
        estimasiPulang: DateTime.utc(2027, 1, 9),
        waktuPerubahan: DateTime.utc(2027),
        sesi: _sesi,
      );
      final [lama, ...checklist] = await db.ambilAntreanMenunggu();
      await db.terapkanHasilSync([
        HasilSinkronOperasi.ditolak(
          lama.idOperasi,
          kodePenolakan: 'PELAYARAN_AKTIF_ADA',
        ),
        for (final o in checklist)
          HasilSinkronOperasi.ditolak(
            o.idOperasi,
            kodePenolakan: 'INDUK_DITOLAK',
          ),
      ]);
      // Bukan "hapus", dan turunan bukan pelayaran: tidak mengubah apa pun.
      expect(await db.batalkanHapus(lama.idOperasi, sesi: _sesi), isFalse);
      expect(
        await db.kirimUlangPelayaran(checklist.first.idOperasi, sesi: _sesi),
        isFalse,
      );
      expect(await db.ambilAntreanSiapKirim(), isEmpty);

      expect(await db.kirimUlangPelayaran(lama.idOperasi, sesi: _sesi), isTrue);
      final [baru, ...turunan] = await db.ambilAntreanSiapKirim();
      expect(baru.idOperasi, isNot(lama.idOperasi));
      expect(baru.idLokal, lama.idLokal);
      expect(
        [baru.data, baru.waktuPerubahan],
        [lama.data, lama.waktuPerubahan],
      );
      expect((await db.select(db.riwayat).getSingle()).idLokal, baru.idOperasi);
      expect(turunan, hasLength(checklist.length));
    },
  );

  test(
    'antrean ditolak, batalkanHapus, dan buangDataDitolak dibatasi kapal sesi',
    () async {
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p-lain',
              idKapal: 'k2',
              status: 'Selesai',
              tglRencanaBerangkat: '2026-12-20',
              waktuBerangkat: Value(DateTime.utc(2026, 12, 20)),
              estimasiPulang: DateTime.utc(2027),
            ),
          );
      await db
          .into(db.persinggahan)
          .insert(
            PersinggahanCompanion.insert(
              idLokal: 's-buat',
              idLokalPelayaran: 'p-lain',
              lokasi: 'Rembang',
              tglTiba: '2026-12-21',
            ),
          );
      await db
          .into(db.persinggahan)
          .insert(
            PersinggahanCompanion.insert(
              idLokal: 's-hapus',
              idLokalPelayaran: 'p-lain',
              lokasi: 'Pati',
              tglTiba: '2026-12-21',
              dihapusPada: Value(DateTime.utc(2026, 12, 22)),
            ),
          );
      await db.tambahAntreanSinkron(
        idOperasi: 'op-buat',
        entitas: EntitasSinkron.persinggahan,
        operasi: OperasiSinkron.buat,
        idLokal: 's-buat',
        waktuPerubahan: DateTime.utc(2026, 12, 21),
      );
      await db.tambahAntreanSinkron(
        idOperasi: 'op-hapus',
        entitas: EntitasSinkron.persinggahan,
        operasi: OperasiSinkron.hapus,
        idLokal: 's-hapus',
        waktuPerubahan: DateTime.utc(2026, 12, 22),
      );
      await db.terapkanHasilSync(const [
        HasilSinkronOperasi.ditolak('op-buat'),
        HasilSinkronOperasi.ditolak('op-hapus'),
      ]);

      final pengelola = Sesi(
        token: 't',
        peran: Peran.pengelola,
        idPengguna: 'u2',
        namaLengkap: 'Budi',
        idKapal: 'k2',
        kedaluwarsa: DateTime.utc(2100),
      );
      final kapal2 = Sesi(
        token: 't',
        peran: Peran.nelayan,
        idPengguna: 'u3',
        namaLengkap: 'Andi',
        idKapal: 'k2',
        kedaluwarsa: DateTime.utc(2100),
      );

      expect(await db.ambilAntreanDitolak(sesi: _sesi), isEmpty);
      expect(await db.ambilAntreanDitolak(sesi: pengelola), isEmpty);
      expect(await db.ambilAntreanDitolak(sesi: kapal2), hasLength(2));
      expect(await db.buangDataDitolak('op-buat', sesi: _sesi), isFalse);
      expect(await db.buangDataDitolak('op-buat', sesi: pengelola), isFalse);
      expect(await db.batalkanHapus('op-hapus', sesi: _sesi), isFalse);
      expect(await db.batalkanHapus('op-hapus', sesi: pengelola), isFalse);

      expect(await db.batalkanHapus('op-hapus', sesi: kapal2), isTrue);
      expect(await db.buangDataDitolak('op-buat', sesi: kapal2), isTrue);
      expect(await db.ambilAntreanDitolak(sesi: kapal2), isEmpty);
    },
  );

  test(
    'buangDataDitolak tidak salah membuang idLokal yang mirip (substring)',
    () async {
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p1',
              idKapal: 'k1',
              status: 'Selesai',
              tglRencanaBerangkat: '2026-12-20',
              waktuBerangkat: Value(DateTime.utc(2026, 12, 20)),
              estimasiPulang: DateTime.utc(2027),
            ),
          );
      await db
          .into(db.persinggahan)
          .insert(
            PersinggahanCompanion.insert(
              idLokal: 's-1',
              idLokalPelayaran: 'p1',
              lokasi: 'Ambon',
              tglTiba: '2026-12-21',
            ),
          );
      await db
          .into(db.persinggahan)
          .insert(
            PersinggahanCompanion.insert(
              idLokal: 's-10',
              idLokalPelayaran: 'p1',
              lokasi: 'Tual',
              tglTiba: '2026-12-22',
            ),
          );
      await db.tambahAntreanSinkron(
        idOperasi: 'op-s1',
        entitas: EntitasSinkron.persinggahan,
        operasi: OperasiSinkron.buat,
        idLokal: 's-1',
        waktuPerubahan: DateTime.utc(2026, 12, 21),
      );
      await db.tambahAntreanSinkron(
        idOperasi: 'op-s10',
        entitas: EntitasSinkron.persinggahan,
        operasi: OperasiSinkron.buat,
        idLokal: 's-10',
        waktuPerubahan: DateTime.utc(2026, 12, 22),
        data: '{"id_lokal_persinggahan":"s-10"}',
      );
      await db.terapkanHasilSync(const [HasilSinkronOperasi.ditolak('op-s1')]);
      await tutupPelayaran();

      expect(await db.buangDataDitolak('op-s1', sesi: _sesi), isTrue);
      final sisa = await db.select(db.persinggahan).get();
      expect(sisa.map((s) => s.idLokal), ['s-10']);
    },
  );

  test(
    'estimasi ditolak hanya bisa dibuang saat pelayaran sudah ditutup',
    () async {
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p1',
              idKapal: 'k1',
              status: 'Berlayar',
              tglRencanaBerangkat: '2026-12-01',
              waktuBerangkat: Value(DateTime.utc(2026, 12, 1)),
              estimasiPulang: DateTime.utc(2026, 12, 20),
            ),
          );
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: 'p1',
        idLokalRiwayat: 'riw-est',
        estimasiBaru: DateTime.utc(2026, 12, 25),
        alasan: 'Cuaca buruk',
        waktuPerubahan: DateTime.utc(2026, 12, 5),
        sesi: _sesi,
      );
      final id = await tolakTerakhir();
      final op = (await db.ambilAntreanDitolak(sesi: _sesi)).single;
      expect(await db.bisaDibuang(op), isFalse);
      expect(await db.buangDataDitolak(id, sesi: _sesi), isFalse);

      await tutupPelayaran();
      expect(await db.hitungDitolakPelayaran('p1'), 1);
      expect(await db.bisaDibuang(op), isTrue);
      expect(await db.buangDataDitolak(id, sesi: _sesi), isTrue);
      expect(await db.select(db.riwayat).get(), isEmpty);
      expect(await db.ambilAntreanDitolak(sesi: _sesi), isEmpty);
      expect(
        (await db.select(db.pelayaran).getSingle()).estimasiPulang,
        DateTime.utc(2026, 12, 20),
      );
    },
  );

  test(
    'buangDataDitolak estimasi mengembalikan ke estimasi terbaru yang tersisa',
    () async {
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p1',
              idKapal: 'k1',
              status: 'Berlayar',
              tglRencanaBerangkat: '2026-12-01',
              waktuBerangkat: Value(DateTime.utc(2026, 12, 1)),
              estimasiPulang: DateTime.utc(2026, 12, 20),
            ),
          );
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: 'p1',
        idLokalRiwayat: 'riw-0',
        estimasiBaru: DateTime.utc(2026, 12, 22),
        alasan: 'Perkiraan awal',
        waktuPerubahan: DateTime.utc(2026, 12, 5),
        sesi: _sesi,
      );
      final id0 = await tolakTerakhir();
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: 'p1',
        idLokalRiwayat: 'riw-1',
        estimasiBaru: DateTime.utc(2026, 12, 25),
        alasan: 'Cuaca buruk',
        waktuPerubahan: DateTime.utc(2026, 12, 6),
        sesi: _sesi,
      );
      await terimaSemua();
      // Dua estimasi dengan waktuPerubahan sama menguji tie-breaker rowId.
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: 'p1',
        idLokalRiwayat: 'riw-2',
        estimasiBaru: DateTime.utc(2026, 12, 28),
        alasan: 'Ombak sedang',
        waktuPerubahan: DateTime.utc(2026, 12, 7),
        sesi: _sesi,
      );
      await terimaSemua();
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: 'p1',
        idLokalRiwayat: 'riw-3',
        estimasiBaru: DateTime.utc(2026, 12, 30),
        alasan: 'Ombak tinggi',
        waktuPerubahan: DateTime.utc(2026, 12, 7),
        sesi: _sesi,
      );
      await terimaSemua();
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: 'p1',
        idLokalRiwayat: 'riw-4',
        estimasiBaru: DateTime.utc(2026, 12, 31),
        alasan: 'Badai',
        waktuPerubahan: DateTime.utc(2026, 12, 8),
        sesi: _sesi,
      );
      final id4 = await tolakTerakhir();
      // Baris STATUS lebih baru tidak boleh dianggap riwayat ESTIMASI.
      await db
          .into(db.riwayat)
          .insert(
            RiwayatCompanion.insert(
              idLokal: 'riw-status',
              idLokalPelayaran: 'p1',
              jenis: JenisRiwayat.status,
              nilaiLama: const Value('Berlayar'),
              nilaiBaru: 'Selesai',
              waktuPerubahan: DateTime.utc(2026, 12, 10),
              namaPelaku: 'Sutrisno',
              peranPelaku: 'NELAYAN',
              sumber: 'offline',
            ),
          );
      await tutupPelayaran();

      // Buang estimasi terbaru: kembali ke riw-3 (30 Des), bukan riw-2 (28 Des)
      // atau tetap 31 Des karena baris STATUS lebih baru.
      expect(await db.buangDataDitolak(id4, sesi: _sesi), isTrue);
      expect(
        (await db.select(db.pelayaran).getSingle()).estimasiPulang,
        DateTime.utc(2026, 12, 30),
      );

      // Buang estimasi lebih lama (nilaiLama 20 Des): tetap di riw-3 (30 Des),
      // dan nilaiLama riw-1 yang sudah diterima server tidak tertimpa.
      expect(await db.buangDataDitolak(id0, sesi: _sesi), isTrue);
      expect(
        (await db.select(db.pelayaran).getSingle()).estimasiPulang,
        DateTime.utc(2026, 12, 30),
      );
      final sisaRiwayat = await db.select(db.riwayat).get();
      expect(sisaRiwayat.map((r) => r.idLokal), [
        'riw-1',
        'riw-2',
        'riw-3',
        'riw-status',
      ]);
      expect(
        sisaRiwayat.firstWhere((r) => r.idLokal == 'riw-1').nilaiLama,
        '2026-12-22T00:00:00.000Z',
      );
    },
  );

  test('buangDataDitolak rantai estimasi 20 -> 25 -> 30 kembali ke 20 untuk '
      'kedua urutan buang', () async {
    Future<({String id1, String id2})> siapkanRantai(String idPel) async {
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: idPel,
              idKapal: 'k1',
              status: 'Berlayar',
              tglRencanaBerangkat: '2026-12-01',
              waktuBerangkat: Value(DateTime.utc(2026, 12, 1)),
              estimasiPulang: DateTime.utc(2026, 12, 20),
            ),
          );
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: idPel,
        idLokalRiwayat: '$idPel-r1',
        estimasiBaru: DateTime.utc(2026, 12, 25),
        alasan: 'Cuaca buruk',
        waktuPerubahan: DateTime.utc(2026, 12, 5),
        sesi: _sesi,
      );
      final id1 = await tolakTerakhir();
      // Baris STATUS di antara dua estimasi tidak boleh tersentuh.
      await db
          .into(db.riwayat)
          .insert(
            RiwayatCompanion.insert(
              idLokal: '$idPel-status',
              idLokalPelayaran: idPel,
              jenis: JenisRiwayat.status,
              nilaiLama: const Value('Persiapan'),
              nilaiBaru: 'Berlayar',
              waktuPerubahan: DateTime.utc(2026, 12, 6),
              namaPelaku: 'Sutrisno',
              peranPelaku: 'NELAYAN',
              sumber: 'offline',
            ),
          );
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: idPel,
        idLokalRiwayat: '$idPel-r2',
        estimasiBaru: DateTime.utc(2026, 12, 30),
        alasan: 'Ombak tinggi',
        waktuPerubahan: DateTime.utc(2026, 12, 7),
        sesi: _sesi,
      );
      final id2 = await tolakTerakhir();
      await (db.update(db.pelayaran)..where((t) => t.idLokal.equals(idPel)))
          .write(const PelayaranCompanion(status: Value('Selesai')));
      return (id1: id1, id2: id2);
    }

    Future<DateTime> estimasiPelayaran(String idPel) async => (await (db.select(
      db.pelayaran,
    )..where((t) => t.idLokal.equals(idPel))).getSingle()).estimasiPulang;

    Future<String?> nilaiLamaRiwayat(String idRiwayat) async =>
        (await (db.select(
          db.riwayat,
        )..where((t) => t.idLokal.equals(idRiwayat))).getSingle()).nilaiLama;

    // Pelayaran kedua hadir bersamaan dengan riwayat di tengah waktu p-lama
    // agar penghapusan filter idLokalPelayaran pasti tertangkap.
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p-lain',
            idKapal: 'k1',
            status: 'Berlayar',
            tglRencanaBerangkat: '2026-12-01',
            waktuBerangkat: Value(DateTime.utc(2026, 12, 1)),
            estimasiPulang: DateTime.utc(2026, 12, 24),
          ),
        );
    await db.ubahEstimasiPelayaran(
      idLokalPelayaran: 'p-lain',
      idLokalRiwayat: 'p-lain-r1',
      estimasiBaru: DateTime.utc(2026, 12, 29),
      alasan: 'Estimasi pelayaran lain',
      waktuPerubahan: DateTime.utc(2026, 12, 6),
      sesi: _sesi,
    );
    await tolakTerakhir();
    await (db.update(db.pelayaran)..where((t) => t.idLokal.equals('p-lain')))
        .write(const PelayaranCompanion(status: Value('Selesai')));

    // 1. Buang lama dulu (25 Des) lalu baru (30 Des) -> kembali ke 20 Des.
    final lamaDulu = await siapkanRantai('p-lama');
    expect(await db.buangDataDitolak(lamaDulu.id1, sesi: _sesi), isTrue);
    expect(await estimasiPelayaran('p-lama'), DateTime.utc(2026, 12, 30));
    expect(await nilaiLamaRiwayat('p-lama-r2'), '2026-12-20T00:00:00.000Z');
    expect(await nilaiLamaRiwayat('p-lama-status'), 'Persiapan');
    expect(await nilaiLamaRiwayat('p-lain-r1'), '2026-12-24T00:00:00.000Z');

    expect(await db.buangDataDitolak(lamaDulu.id2, sesi: _sesi), isTrue);
    expect(await estimasiPelayaran('p-lama'), DateTime.utc(2026, 12, 20));
    expect(await nilaiLamaRiwayat('p-lain-r1'), '2026-12-24T00:00:00.000Z');

    // 2. Buang baru dulu (30 Des) lalu lama (25 Des) -> kembali ke 20 Des.
    final baruDulu = await siapkanRantai('p-baru');
    expect(await db.buangDataDitolak(baruDulu.id2, sesi: _sesi), isTrue);
    expect(await estimasiPelayaran('p-baru'), DateTime.utc(2026, 12, 25));
    expect(await nilaiLamaRiwayat('p-baru-r1'), '2026-12-20T00:00:00.000Z');
    expect(await db.buangDataDitolak(baruDulu.id1, sesi: _sesi), isTrue);
    expect(await estimasiPelayaran('p-baru'), DateTime.utc(2026, 12, 20));
  });

  test(
    'buangDataDitolak rantai 3 estimasi dengan waktu sama menjaga nilaiLama',
    () async {
      Future<List<String>> siapkan3(String idPel) async {
        await db
            .into(db.pelayaran)
            .insert(
              PelayaranCompanion.insert(
                idLokal: idPel,
                idKapal: 'k1',
                status: 'Berlayar',
                tglRencanaBerangkat: '2026-12-01',
                waktuBerangkat: Value(DateTime.utc(2026, 12, 1)),
                estimasiPulang: DateTime.utc(2026, 12, 20),
              ),
            );
        // r1 dan r2 punya waktuPerubahan sama untuk menguji tie-breaker rowId.
        await db.ubahEstimasiPelayaran(
          idLokalPelayaran: idPel,
          idLokalRiwayat: '$idPel-r1',
          estimasiBaru: DateTime.utc(2026, 12, 25),
          alasan: 'Alasan 1',
          waktuPerubahan: DateTime.utc(2026, 12, 5),
          sesi: _sesi,
        );
        final id1 = await tolakTerakhir();
        await db.ubahEstimasiPelayaran(
          idLokalPelayaran: idPel,
          idLokalRiwayat: '$idPel-r2',
          estimasiBaru: DateTime.utc(2026, 12, 30),
          alasan: 'Alasan 2',
          waktuPerubahan: DateTime.utc(2026, 12, 5),
          sesi: _sesi,
        );
        final id2 = await tolakTerakhir();
        await db.ubahEstimasiPelayaran(
          idLokalPelayaran: idPel,
          idLokalRiwayat: '$idPel-r3',
          estimasiBaru: DateTime.utc(2026, 12, 31),
          alasan: 'Alasan 3',
          waktuPerubahan: DateTime.utc(2026, 12, 6),
          sesi: _sesi,
        );
        final id3 = await tolakTerakhir();
        await (db.update(db.pelayaran)..where((t) => t.idLokal.equals(idPel)))
            .write(const PelayaranCompanion(status: Value('Selesai')));
        return [id1, id2, id3];
      }

      Future<DateTime> estimasiPelayaran(String idPel) async =>
          (await (db.select(
            db.pelayaran,
          )..where((t) => t.idLokal.equals(idPel))).getSingle()).estimasiPulang;

      // Buang tengah dulu (30 Des), lalu lama (25 Des), lalu baru (31 Des).
      final [t1, t2, t3] = await siapkan3('p-tengah');
      expect(await db.buangDataDitolak(t2, sesi: _sesi), isTrue);
      expect(await estimasiPelayaran('p-tengah'), DateTime.utc(2026, 12, 31));
      expect(
        (await (db.select(
              db.riwayat,
            )..where((t) => t.idLokal.equals('p-tengah-r3'))).getSingle())
            .nilaiLama,
        '2026-12-25T00:00:00.000Z',
      );
      expect(await db.buangDataDitolak(t1, sesi: _sesi), isTrue);
      expect(await estimasiPelayaran('p-tengah'), DateTime.utc(2026, 12, 31));
      expect(
        (await (db.select(
              db.riwayat,
            )..where((t) => t.idLokal.equals('p-tengah-r3'))).getSingle())
            .nilaiLama,
        '2026-12-20T00:00:00.000Z',
      );
      expect(await db.buangDataDitolak(t3, sesi: _sesi), isTrue);
      expect(await estimasiPelayaran('p-tengah'), DateTime.utc(2026, 12, 20));

      // Buang urut lama ke baru (25 Des, 30 Des, 31 Des).
      final [u1, u2, u3] = await siapkan3('p-urut');
      expect(await db.buangDataDitolak(u1, sesi: _sesi), isTrue);
      expect(await estimasiPelayaran('p-urut'), DateTime.utc(2026, 12, 31));
      expect(
        (await (db.select(
          db.riwayat,
        )..where((t) => t.idLokal.equals('p-urut-r2'))).getSingle()).nilaiLama,
        '2026-12-20T00:00:00.000Z',
      );
      expect(await db.buangDataDitolak(u2, sesi: _sesi), isTrue);
      expect(await estimasiPelayaran('p-urut'), DateTime.utc(2026, 12, 31));
      expect(
        (await (db.select(
          db.riwayat,
        )..where((t) => t.idLokal.equals('p-urut-r3'))).getSingle()).nilaiLama,
        '2026-12-20T00:00:00.000Z',
      );
      expect(await db.buangDataDitolak(u3, sesi: _sesi), isTrue);
      expect(await estimasiPelayaran('p-urut'), DateTime.utc(2026, 12, 20));
    },
  );

  test('buangDataDitolak tidak menimpa nilaiLama baris estimasi dari server '
      'maupun dengan nilaiLama null', () async {
    await db
        .into(db.pelayaran)
        .insert(
          PelayaranCompanion.insert(
            idLokal: 'p-guard',
            idKapal: 'k1',
            status: 'Berlayar',
            tglRencanaBerangkat: '2026-12-01',
            waktuBerangkat: Value(DateTime.utc(2026, 12, 1)),
            estimasiPulang: DateTime.utc(2026, 12, 20),
          ),
        );
    // 1. Baris r-null punya nilaiLama null: tidak boleh mengosongkan r-lokal.
    await db.ubahEstimasiPelayaran(
      idLokalPelayaran: 'p-guard',
      idLokalRiwayat: 'r-null',
      estimasiBaru: DateTime.utc(2026, 12, 25),
      alasan: 'Awal tanpa nilaiLama',
      waktuPerubahan: DateTime.utc(2026, 12, 5),
      sesi: _sesi,
    );
    final opNull = await tolakTerakhir();
    await (db.update(db.riwayat)..where((t) => t.idLokal.equals('r-null')))
        .write(const RiwayatCompanion(nilaiLama: Value(null)));
    await db.ubahEstimasiPelayaran(
      idLokalPelayaran: 'p-guard',
      idLokalRiwayat: 'r-lokal',
      estimasiBaru: DateTime.utc(2026, 12, 28),
      alasan: 'Perubahan lokal',
      waktuPerubahan: DateTime.utc(2026, 12, 6),
      sesi: _sesi,
    );
    final opLokal = await tolakTerakhir();

    // 2. Baris dari server (punya idRiwayat) tidak boleh diubah saat r-lokal
    // dibuang.
    await db
        .into(db.riwayat)
        .insert(
          RiwayatCompanion.insert(
            idRiwayat: const Value('srv-riw-1'),
            idLokal: 'r-server',
            idLokalPelayaran: 'p-guard',
            jenis: JenisRiwayat.estimasi,
            nilaiLama: const Value('2026-12-28T00:00:00.000Z'),
            nilaiBaru: '2026-12-30T00:00:00.000Z',
            alasan: const Value('Dari server'),
            waktuPerubahan: DateTime.utc(2026, 12, 7),
            namaPelaku: 'Pengelola',
            peranPelaku: 'PENGELOLA',
            sumber: 'online',
          ),
        );
    await (db.update(db.pelayaran)..where((t) => t.idLokal.equals('p-guard')))
        .write(const PelayaranCompanion(status: Value('Selesai')));

    expect(await db.buangDataDitolak(opNull, sesi: _sesi), isTrue);
    expect(
      (await (db.select(
        db.riwayat,
      )..where((t) => t.idLokal.equals('r-lokal'))).getSingle()).nilaiLama,
      '2026-12-25T00:00:00.000Z',
    );

    expect(await db.buangDataDitolak(opLokal, sesi: _sesi), isTrue);
    expect(
      (await (db.select(
        db.riwayat,
      )..where((t) => t.idLokal.equals('r-server'))).getSingle()).nilaiLama,
      '2026-12-28T00:00:00.000Z',
    );
    expect(
      (await db.select(db.pelayaran).getSingle()).estimasiPulang,
      DateTime.utc(2026, 12, 30),
    );
  });

  test(
    'pantauBelumTerkirim mengabaikan diterima dengan INDUK_DITOLAK basi dan '
    'menghitung menunggu serta INDUK_DITOLAK pada id_lokal sama sebagai satu',
    () async {
      await db
          .into(db.antreanSinkron)
          .insert(
            AntreanSinkronCompanion.insert(
              idOperasi: 'op-basi',
              entitas: EntitasSinkron.biaya,
              operasi: OperasiSinkron.buat,
              idLokal: 'b-basi',
              waktuPerubahan: DateTime.utc(2026, 12, 20),
              status: const Value(StatusSinkron.diterima),
              kodePenolakan: const Value('INDUK_DITOLAK'),
            ),
          );
      expect(await db.pantauBelumTerkirim().first, isEmpty);

      await db.tambahAntreanSinkron(
        idOperasi: 'op-induk-ditolak',
        entitas: EntitasSinkron.tangkapan,
        operasi: OperasiSinkron.buat,
        idLokal: 't-sama',
        waktuPerubahan: DateTime.utc(2026, 12, 21),
      );
      await db.terapkanHasilSync(const [
        HasilSinkronOperasi.ditolak(
          'op-induk-ditolak',
          kodePenolakan: 'INDUK_DITOLAK',
        ),
      ]);
      await db.tambahAntreanSinkron(
        idOperasi: 'op-ubah-menunggu',
        entitas: EntitasSinkron.tangkapan,
        operasi: OperasiSinkron.ubah,
        idLokal: 't-sama',
        waktuPerubahan: DateTime.utc(2026, 12, 22),
      );

      expect(await db.pantauBelumTerkirim().first, {
        EntitasSinkron.tangkapan: 1,
      });
    },
  );

  test(
    'buangDataDitolak aman bila ada operasi lain dengan JSON rusak',
    () async {
      final (layanan, _) = await tangkap();
      final idTangkap = (await db.ambilAntreanMenunggu()).last.idOperasi;
      await db.tambahAntreanSinkron(
        idOperasi: 'op-rusak',
        entitas: EntitasSinkron.biaya,
        operasi: OperasiSinkron.buat,
        idLokal: 'biaya-rusak',
        waktuPerubahan: DateTime.utc(2026, 12, 22),
        data: '{json rusak',
      );
      await db
          .into(db.biaya)
          .insert(
            BiayaCompanion.insert(
              idLokal: 'biaya-rusak',
              idLokalPelayaran: const Value('p1'),
              kategori: 'Pelabuhan',
              tanggal: '2026-12-22',
              jumlah: 10000,
            ),
          );
      await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(idTangkap)]);
      await tutupPelayaran();

      expect(await db.buangDataDitolak(idTangkap, sesi: _sesi), isTrue);
      expect((await layanan.muat()).tangkapan, isEmpty);
      // Operasi dan catatan lain dengan JSON rusak tidak ikut terhapus.
      expect((await db.select(db.biaya).get()).single.idLokal, 'biaya-rusak');
      expect(
        (await db.ambilAntreanMenunggu()).map((o) => o.idOperasi),
        contains('op-rusak'),
      );
    },
  );

  test('kirimUlangPelayaran dan ambilAntreanDitolak menolak kapal lain, '
      'pengelola, dan sesi tanpa kapal', () async {
    await db.bukaPelayaran(
      rencanaBerangkat: DateTime(2027, 1, 5),
      estimasiPulang: DateTime.utc(2027, 1, 9),
      waktuPerubahan: DateTime.utc(2027),
      sesi: _sesi,
    );
    final idPelayaran = (await db.ambilAntreanMenunggu()).first.idOperasi;
    await db.terapkanHasilSync([
      HasilSinkronOperasi.ditolak(
        idPelayaran,
        kodePenolakan: 'PELAYARAN_AKTIF_ADA',
      ),
    ]);

    final kapalLain = Sesi(
      token: 't',
      peran: Peran.nelayan,
      idPengguna: 'u2',
      namaLengkap: 'Andi',
      idKapal: 'k2',
      kedaluwarsa: DateTime.utc(2100),
    );
    final tanpaKapal = Sesi(
      token: 't',
      peran: Peran.nelayan,
      idPengguna: 'u3',
      namaLengkap: 'Candra',
      idKapal: null,
      kedaluwarsa: DateTime.utc(2100),
    );
    final pengelola = Sesi(
      token: 't',
      peran: Peran.pengelola,
      idPengguna: 'u4',
      namaLengkap: 'Budi',
      idKapal: 'k1',
      kedaluwarsa: DateTime.utc(2100),
    );

    for (final ditolakSesi in [kapalLain, tanpaKapal, pengelola]) {
      expect(await db.ambilAntreanDitolak(sesi: ditolakSesi), isEmpty);
      expect(
        await db.kirimUlangPelayaran(idPelayaran, sesi: ditolakSesi),
        isFalse,
      );
    }
    expect(
      (await db.ambilAntreanDitolak(sesi: _sesi)).single.idOperasi,
      idPelayaran,
    );
    expect(await db.kirimUlangPelayaran(idPelayaran, sesi: _sesi), isTrue);
  });

  test(
    'hitungDitolakPelayaran mengecualikan INDUK_DITOLAK dan menghormati sesi',
    () async {
      final (layanan, idJenis) = await tangkap();
      final opTangkap = await tolakTerakhir('ISIAN_TIDAK_SAH');
      await jual(layanan, idJenis);
      final opJual = await tolakTerakhir('INDUK_DITOLAK');

      expect(
        (await db.ambilAntreanDitolak(sesi: _sesi)).map((o) => o.idOperasi),
        [opTangkap],
      );
      expect(opJual, isNot(opTangkap));
      expect(await db.hitungDitolakPelayaran('p1'), 1);
      expect(await db.hitungDitolakPelayaran('p1', sesi: _sesi), 1);

      final kapalLain = Sesi(
        token: 't',
        peran: Peran.nelayan,
        idPengguna: 'u2',
        namaLengkap: 'Andi',
        idKapal: 'k2',
        kedaluwarsa: DateTime.utc(2100),
      );
      expect(await db.hitungDitolakPelayaran('p1', sesi: kapalLain), 0);
    },
  );

  test(
    'idOperasiDitolak kapal lain tidak ikut berubah saat simpan estimasi',
    () async {
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p1',
              idKapal: 'k1',
              status: 'Berlayar',
              tglRencanaBerangkat: '2026-12-01',
              waktuBerangkat: Value(DateTime.utc(2026, 12, 1)),
              estimasiPulang: DateTime.utc(2026, 12, 20),
            ),
          );
      await db
          .into(db.pelayaran)
          .insert(
            PelayaranCompanion.insert(
              idLokal: 'p-lain',
              idKapal: 'k2',
              status: 'Berlayar',
              tglRencanaBerangkat: '2026-12-01',
              waktuBerangkat: Value(DateTime.utc(2026, 12, 1)),
              estimasiPulang: DateTime.utc(2026, 12, 20),
            ),
          );
      final sesiLain = Sesi(
        token: 't2',
        peran: Peran.nelayan,
        idPengguna: 'u2',
        namaLengkap: 'Budi',
        idKapal: 'k2',
        kedaluwarsa: DateTime.utc(2100),
      );
      await db.ubahEstimasiPelayaran(
        idLokalPelayaran: 'p-lain',
        estimasiBaru: DateTime.utc(2026, 12, 25),
        alasan: 'Alasan k2',
        waktuPerubahan: DateTime.utc(2026, 12, 5),
        sesi: sesiLain,
      );
      final idLain = await tolakTerakhir();

      expect(
        await db.ubahEstimasiPelayaran(
          idLokalPelayaran: 'p1',
          estimasiBaru: DateTime.utc(2026, 12, 26),
          alasan: 'Alasan k1',
          waktuPerubahan: DateTime.utc(2026, 12, 6),
          sesi: _sesi,
          idOperasiDitolak: idLain,
        ),
        isNull,
      );
      expect(await db.hitungDitolakPelayaran('p-lain'), 1);
      expect(
        (await db.ambilAntreanDitolak(sesi: sesiLain)).single.idOperasi,
        idLain,
      );
    },
  );
}
