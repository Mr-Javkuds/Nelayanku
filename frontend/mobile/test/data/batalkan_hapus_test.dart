import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/layanan_hasil_lokal.dart';
import 'package:nelayanku/data/layanan_perbekalan_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/stok_ikan_lokal.dart';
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

      expect(await db.batalkanHapus(id), isTrue);
      expect(await db.batalkanHapus(id), isFalse);
      expect((await layanan.muat()).pembelian, hasLength(1));
      expect(await stok(), 15000);
      expect(await db.ambilAntreanDitolak(), isEmpty);
      expect(await db.ambilAntreanMenunggu(), isEmpty);
    });

    test('stok yang disesuaikan setelah dihapus tidak ditimpa', () async {
      final id = await tolakTerakhir();
      await layanan.sesuaikanStok(item, stokBaruX100: 7000, alasan: 'dihitung');

      expect(await db.batalkanHapus(id), isTrue);
      expect((await layanan.muat()).pembelian, hasLength(1));
      expect(await stok(), 7000);
    });

    test('ditolak selama itemnya masih terhapus', () async {
      final id = await tolakTerakhir();
      await layanan.hapusItem(item);
      final idHapusItem = await tolakTerakhir('MASIH_DIPAKAI');

      await expectLater(db.batalkanHapus(id), galat('Es balok sudah dihapus'));
      expect((await layanan.muat()).pembelian, isEmpty);
      expect(await db.ambilAntreanDitolak(), hasLength(2));

      await db.batalkanHapus(idHapusItem);
      expect(await db.batalkanHapus(id), isTrue);
      expect(await stok(), 15000);
    });

    test('data yang tidak ada di server tetap terhapus dan selesai', () async {
      await tolakTerakhir('TIDAK_DITEMUKAN');
      expect(await db.ambilAntreanDitolak(), isEmpty);
      expect(await db.ambilAntreanMenunggu(), isEmpty);
      expect((await layanan.muat()).pembelian, isEmpty);
      expect(await stok(), 5000);

      // Kode yang sama untuk "ubah" tetap harus diperbaiki pengguna.
      await layanan.sesuaikanStok(item, stokBaruX100: 7000, alasan: 'dihitung');
      await tolakTerakhir('TIDAK_DITEMUKAN');
      expect(await db.ambilAntreanDitolak(), hasLength(1));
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

  test('batalkan hapus penjualan ditolak bila stok ikan minus (D03)', () async {
    final (layanan, idJenis) = await tangkap();
    Future<void> jualSemua() => layanan.catatPenjualan((
      idJenis: idJenis,
      tanggal: DateTime(2026, 12, 21),
      lokasi: 'Ambon',
      jumlahX100: 40000,
      hargaPerKg: 20000,
      pembeli: null,
    ), tanggalDikonfirmasi: true);
    await jualSemua();
    await terimaSemua();
    await layanan.hapusPenjualan(
      (await layanan.muat()).penjualan.single.idLokal,
    );
    final id = await tolakTerakhir();
    await jualSemua();

    await expectLater(db.batalkanHapus(id), galat('Stok Tongkol tidak cukup'));
    expect((await layanan.muat()).penjualan, hasLength(1));
    expect((await db.ambilAntreanDitolak()).single.idOperasi, id);

    await layanan.hapusPenjualan(
      (await layanan.muat()).penjualan.single.idLokal,
    );
    expect(await db.batalkanHapus(id), isTrue);
  });

  test('batalkan hapus tangkapan mengembalikan stok ikan', () async {
    final (layanan, _) = await tangkap();
    await terimaSemua();
    await layanan.hapusTangkapan(
      (await layanan.muat()).tangkapan.single.idLokal,
    );
    final id = await tolakTerakhir();
    expect(await bacaStokIkan(db, 'k1', 'p1'), isEmpty);

    expect(await db.batalkanHapus(id), isTrue);
    expect((await bacaStokIkan(db, 'k1', 'p1')).single.stokX100, 40000);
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
      expect(await db.batalkanHapus(lama.idOperasi), isFalse);
      expect(await db.kirimUlangPelayaran(checklist.first.idOperasi), isFalse);
      expect(await db.ambilAntreanSiapKirim(), isEmpty);

      expect(await db.kirimUlangPelayaran(lama.idOperasi), isTrue);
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
}
