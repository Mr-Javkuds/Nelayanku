import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';
import 'package:nelayanku/fitur/laba_rugi/laba_rugi.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';

const idPelayaran = 'p1';

class _SesiNelayan extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 'token',
    peran: Peran.nelayan,
    idPengguna: 'u1',
    namaLengkap: 'Sutrisno',
    idKapal: 'k1',
    kedaluwarsa: DateTime.utc(2028),
  );
}

void main() {
  late DatabaseLokal db;
  late ProviderContainer wadah;

  Future<void> jual(String id, {int? total, DateTime? dihapus}) => db
      .into(db.penjualan)
      .insert(
        PenjualanCompanion.insert(
          idLokal: id,
          idLokalPelayaran: idPelayaran,
          idLokalJenis: 'ikan-1',
          tanggal: '2027-01-08',
          lokasi: 'TPI Juwana',
          jumlahX100: 50000,
          hargaPerKg: 22000,
          namaIkan: 'Tongkol',
          totalHarga: Value(total),
          dihapusPada: Value(dihapus),
        ),
      );

  Future<void> bukaPelayaran(String idKapal) => db
      .into(db.pelayaran)
      .insert(
        PelayaranCompanion.insert(
          idLokal: idPelayaran,
          idKapal: idKapal,
          status: 'Berlayar',
          tglRencanaBerangkat: '2027-01-05',
          estimasiPulang: DateTime.utc(2027, 6),
        ),
      );

  setUp(() {
    db = DatabaseLokal.memori();
    wadah = ProviderContainer(
      overrides: [
        databaseLokalProvider.overrideWithValue(db),
        sesiProvider.overrideWith(_SesiNelayan.new),
      ],
    );
  });
  tearDown(() async {
    wadah.dispose();
    await db.close();
  });

  Future<PenjualanPelayaran> muat() =>
      wadah.read(layananLabaRugiProvider).muat(idPelayaran);

  test('penjualan terhapus tidak ikut, total kosong diteruskan', () async {
    await bukaPelayaran('k1');
    await jual('j1');
    await jual('j2', total: 1, dihapus: DateTime.utc(2027));

    final hasil = await muat();
    expect((hasil.kode, hasil.status), (null, StatusPelayaran.berlayar));
    expect(hasil.penjualan, [
      (jumlahX100: 50000, hargaPerKg: 22000, total: null),
    ]);
  });

  test('pelayaran kapal lain dianggap tidak ditemukan', () async {
    await bukaPelayaran('k2');
    await expectLater(
      muat(),
      throwsA(
        isA<GalatCatatan>().having(
          (g) => g.pesan,
          'pesan',
          'Data tidak ditemukan.',
        ),
      ),
    );
  });

  test('laba/rugi dari penjualan, biaya, pembelian, dan perawatan', () async {
    await bukaPelayaran('k1');
    await jual('j1', total: 11000000);
    final PelayaranCatatan tautan = (
      idLokal: idPelayaran,
      kode: null,
      ditutup: false,
    );
    await wadah.read(layananBiayaProvider).catat((
      kategori: KategoriBiaya.pelabuhan,
      tanggal: DateTime(2027, 1, 8),
      jumlah: 500000,
      keterangan: null,
      pelayaran: tautan,
    ));
    await wadah.read(layananPerawatanProvider).catat((
      jenis: JenisPerawatan.rutin,
      tanggal: DateTime(2027, 1, 8),
      deskripsi: 'Ganti oli',
      biaya: 200000,
      status: StatusPerawatan.selesai,
      jadwalBerikutnya: null,
      pelayaran: tautan,
    ));

    final perbekalan = wadah.read(layananPerbekalanProvider);
    await perbekalan.tambahItem((
      nama: 'Es balok',
      kategori: 'Es',
      satuan: 'balok',
      minimumX100: 0,
    ), stokAwalX100: 0);
    await perbekalan.catatPembelian((
      idItem: (await perbekalan.muat()).item.single.idLokal,
      pemasok: null,
      kuantitasX100: 10000,
      hargaSatuan: 7500,
      tanggal: DateTime(2027, 1, 8),
      pelayaran: tautan,
    ));
    // Ditutup setelah dicatat, karena pelayaran tertutup menolak catatan baru.
    await db
        .update(db.pelayaran)
        .write(const PelayaranCompanion(status: Value('Selesai')));

    // Didengarkan supaya provider autoDispose tidak dibuang saat ditunggu.
    wadah.listen(labaRugiProvider(idPelayaran), (_, _) {});
    final hasil = await wadah.read(labaRugiProvider(idPelayaran).future);

    final k = hasil.keuangan;
    expect(k.pendapatan, 11000000);
    // Biaya pelabuhan 500.000 dan pembelian es 750.000, masing-masing sekali.
    expect(k.biayaOperasional, 1250000);
    expect(k.biayaPerawatan, 200000);
    expect((k.labaRugi, k.perluDicek), (9550000, false));
    expect((hasil.status, k.isFinal), (StatusPelayaran.selesai, true));
  });
}
