import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/layanan_perbekalan_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/perbekalan/perbekalan.dart';

const PelayaranCatatan pelayaran = (idLokal: 'p1', kode: null, ditutup: false);

IsianItem isianItem({
  String nama = 'Es balok',
  String kategori = 'Es/Freezer',
  String satuan = 'balok',
  int minimum = 6000,
}) => (nama: nama, kategori: kategori, satuan: satuan, minimumX100: minimum);

IsianPembelian beli(
  String idItem, {
  int kuantitas = 10000,
  int harga = 25000,
  PelayaranCatatan? tautan,
}) => (
  idItem: idItem,
  pemasok: ' CV Es ',
  kuantitasX100: kuantitas,
  hargaSatuan: harga,
  tanggal: DateTime(2026, 12, 24),
  pelayaran: tautan,
);

class _SesiTes extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 't',
    peran: Peran.nelayan,
    idPengguna: 'u1',
    namaLengkap: 'Budi',
    kedaluwarsa: DateTime.utc(2027),
  );
}

void main() {
  late DatabaseLokal db;
  late LayananPerbekalanLokal layanan;

  setUp(() {
    db = DatabaseLokal.memori();
    layanan = LayananPerbekalanLokal(db, 'Sutrisno');
  });
  tearDown(() => db.close());

  Matcher ditolak(String pesan) =>
      throwsA(isA<GalatCatatan>().having((g) => g.pesan, 'pesan', pesan));

  Future<String> tambah({String nama = 'Es balok', int stok = 5000}) async {
    await layanan.tambahItem(isianItem(nama: nama), stokAwalX100: stok);
    return (await layanan.muat()).item.last.idLokal;
  }

  Future<String> catat(IsianPembelian isian) async {
    await layanan.catatPembelian(isian);
    return (await layanan.muat()).pembelian.last.idLokal;
  }

  Future<List<int>> stok() async => [
    for (final item in (await layanan.muat()).item) item.stokX100,
  ];

  Future<List<ItemAntreanSinkron>> antrean() => db.ambilAntreanMenunggu();

  /// Seluruh isi tabel, untuk memastikan penolakan tidak menulis apa pun.
  Future<List<Object>> potret() async => [
    ...await db.select(db.perbekalan).get(),
    ...await db.select(db.biaya).get(),
    ...await antrean(),
  ];

  Future<void> tambahPelayaran() => db
      .into(db.pelayaran)
      .insert(
        PelayaranCompanion.insert(
          idLokal: 'p1',
          idKapal: 'k1',
          status: 'Berlayar',
          tglRencanaBerangkat: '2026-12-20',
          estimasiPulang: DateTime.utc(2027),
        ),
      );

  test('tambah item, lalu ubah hanya mengirim kolom yang berubah', () async {
    final id = await tambah();
    await layanan.ubahItem(id, isianItem());
    await layanan.ubahItem(id, isianItem(nama: ' Es curah ', minimum: 0));

    final item = (await layanan.muat()).item.single;
    expect(item.isian, isianItem(nama: 'Es curah', minimum: 0));
    expect(item.stokX100, 5000);
    final [buat, ubah] = await antrean();
    expect(buat.entitas, EntitasSinkron.perbekalan);
    expect(
      [buat.operasi, ubah.operasi],
      [OperasiSinkron.buat, OperasiSinkron.ubah],
    );
    expect([buat.idLokal, ubah.idLokal], [id, id]);
    expect(jsonDecode(buat.data!), {
      'nama_item': 'Es balok',
      'kategori': 'Es/Freezer',
      'satuan': 'balok',
      'stok_minimum_x100': 6000,
      'stok_x100': 5000,
    });
    expect(jsonDecode(ubah.data!), {
      'nama_item': 'Es curah',
      'stok_minimum_x100': 0,
    });
  });

  test('sesuaikan stok menyimpan alasan, pelaku, dan waktu', () async {
    final id = await tambah();
    await layanan.sesuaikanStok(id, stokBaruX100: 3000, alasan: ' mencair ');

    final baris = await db.select(db.perbekalan).getSingle();
    expect([baris.stokX100, baris.catatanPenyesuaian], [3000, 'mencair']);
    expect(baris.diubahOleh, 'Sutrisno');
    expect(baris.diubahPada, isNotNull);
    expect(jsonDecode((await antrean()).last.data!), {
      'stok_x100': 3000,
      'alasan_penyesuaian': 'mencair',
    });
  });

  test('beli 100 stok 150, diubah 80 stok 130, dihapus stok 50', () async {
    await tambahPelayaran();
    final item = await tambah();
    final id = await catat(beli(item, tautan: pelayaran));

    expect(await stok(), [15000]);
    final biaya = await db.select(db.biaya).getSingle();
    expect([biaya.kategori, biaya.jumlah], ['Perbekalan', 2500000]);
    expect([biaya.idLokalPerbekalan, biaya.tanggal], [item, '2026-12-24']);
    expect((await layanan.muat()).pembelian.single.isian.pelayaran, pelayaran);

    await layanan.ubahPembelian(id, beli(item, kuantitas: 8000));
    expect(await stok(), [13000]);
    expect((await db.select(db.biaya).getSingle()).jumlah, 2000000);

    await layanan.hapusPembelian(id);
    expect(await stok(), [5000]);
    expect((await layanan.muat()).pembelian, isEmpty);
    expect((await db.select(db.biaya).getSingle()).dihapusPada, isNotNull);

    // Perubahan stok karena pembelian tidak diantre sebagai perbekalan.
    final operasi = (await antrean()).skip(1).toList();
    expect(operasi.map((o) => (o.entitas, o.operasi)), [
      (EntitasSinkron.pembelian, OperasiSinkron.buat),
      (EntitasSinkron.pembelian, OperasiSinkron.ubah),
      (EntitasSinkron.pembelian, OperasiSinkron.hapus),
    ]);
    expect(jsonDecode(operasi.first.data!), {
      'id_lokal_perbekalan': item,
      'id_lokal_pelayaran': 'p1',
      'tanggal': '2026-12-24',
      'kuantitas_x100': 10000,
      'harga_satuan': 25000,
      'pemasok': 'CV Es',
    });
    expect(operasi.last.data, isNull);
  });

  test('mengganti barang memindahkan stok pembeliannya', () async {
    final es = await tambah();
    final solar = await tambah(nama: 'Solar', stok: 0);
    final id = await catat(beli(es));

    await layanan.ubahPembelian(id, beli(solar, kuantitas: 2000));

    expect(await stok(), [5000, 2000]);
  });

  test('stok yang menjadi negatif ditolak sebelum menulis', () async {
    final es = await tambah();
    final solar = await tambah(nama: 'Solar');
    final id = await catat(beli(es));
    await layanan.sesuaikanStok(es, stokBaruX100: 3000, alasan: 'terpakai');
    final sebelum = await potret();

    final pesan = ditolak(
      'Stok Es balok tinggal 30 balok. Sesuaikan stok lebih dulu.',
    );
    await expectLater(layanan.hapusPembelian(id), pesan);
    await expectLater(
      layanan.ubahPembelian(id, beli(es, kuantitas: 100)),
      pesan,
    );
    await expectLater(layanan.ubahPembelian(id, beli(solar)), pesan);
    expect(await potret(), sebelum);
  });

  test('barang yang punya pembelian tidak bisa dihapus', () async {
    final item = await tambah();
    final id = await catat(beli(item));
    await expectLater(
      layanan.hapusItem(item),
      ditolak('Es balok sudah dipakai dan tidak bisa dihapus.'),
    );

    await layanan.hapusPembelian(id);
    await layanan.hapusItem(item);

    expect((await layanan.muat()).item, isEmpty);
    expect((await antrean()).last.entitas, EntitasSinkron.perbekalan);
    expect((await antrean()).last.operasi, OperasiSinkron.hapus);
    final sebelum = await potret();
    final pesan = ditolak('Data tidak ditemukan.');
    await expectLater(layanan.catatPembelian(beli(item)), pesan);
    await expectLater(layanan.ubahPembelian(id, beli(item)), pesan);
    await expectLater(layanan.hapusPembelian(id), pesan);
    await expectLater(layanan.ubahItem(item, isianItem()), pesan);
    await expectLater(layanan.hapusItem(item), pesan);
    await expectLater(
      layanan.sesuaikanStok(item, stokBaruX100: 1, alasan: 'x'),
      pesan,
    );
    expect(await potret(), sebelum);
  });

  test('isian yang salah ditolak dan tidak disimpan', () async {
    final item = await tambah();
    final sebelum = await potret();
    for (final (pesan, isian) in [
      ('Nama item wajib diisi.', isianItem(nama: ' ')),
      ('Kategori wajib dipilih.', isianItem(kategori: '')),
      ('Satuan wajib diisi.', isianItem(satuan: ' ')),
      ('Stok tidak boleh negatif.', isianItem(minimum: -1)),
    ]) {
      final tambah = layanan.tambahItem(isian, stokAwalX100: 0);
      await expectLater(tambah, ditolak(pesan));
      await expectLater(layanan.ubahItem(item, isian), ditolak(pesan));
    }
    await expectLater(
      layanan.tambahItem(isianItem(), stokAwalX100: -1),
      ditolak('Stok tidak boleh negatif.'),
    );
    await expectLater(
      layanan.sesuaikanStok(item, stokBaruX100: -1, alasan: 'x'),
      ditolak('Stok tidak boleh negatif.'),
    );
    await expectLater(
      layanan.sesuaikanStok(item, stokBaruX100: 1, alasan: ' '),
      ditolak('Alasan penyesuaian wajib diisi.'),
    );
    for (final (pesan, isian) in [
      ('Jumlah harus lebih dari 0.', beli(item, kuantitas: 0)),
      ('Harga satuan harus lebih dari 0.', beli(item, harga: 0)),
      ('Jumlah atau harga terlalu besar.', beli(item, harga: 1 << 62)),
      ('Total pembelian minimal Rp1.', beli(item, kuantitas: 1, harga: 1)),
    ]) {
      await expectLater(layanan.catatPembelian(isian), ditolak(pesan));
    }
    expect(await potret(), sebelum);
  });

  test('pembelian di pelayaran yang sudah ditutup tidak bisa diubah', () async {
    await tambahPelayaran();
    final item = await tambah();
    final tertaut = await catat(beli(item, tautan: pelayaran));
    final lepas = await catat(beli(item));
    await db
        .update(db.pelayaran)
        .write(const PelayaranCompanion(status: Value('Selesai')));
    final sebelum = await potret();

    final pesan = ditolak(pesanPelayaranDitutup);
    final keDitutup = beli(item, tautan: pelayaran);
    await expectLater(layanan.catatPembelian(keDitutup), pesan);
    await expectLater(layanan.ubahPembelian(tertaut, beli(item)), pesan);
    await expectLater(layanan.ubahPembelian(lepas, keDitutup), pesan);
    await expectLater(layanan.hapusPembelian(tertaut), pesan);
    expect(await potret(), sebelum);
  });

  test('hapus setelah "buat" ditolak tidak menyisakan antrean', () async {
    final item = await tambah();
    final id = await catat(beli(item));
    await db.terapkanHasilSync([
      for (final operasi in await antrean())
        HasilSinkronOperasi.ditolak(operasi.idOperasi),
    ]);

    await layanan.hapusPembelian(id);
    await layanan.hapusItem(item);

    expect(await db.select(db.antreanSinkron).get(), isEmpty);
  });

  test('simpan tanpa perubahan mengirim ulang item yang ditolak', () async {
    final id = await tambah();
    final lama = (await antrean()).single;
    await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(lama.idOperasi)]);

    await layanan.ubahItem(id, isianItem());

    final ulang = (await db.ambilAntreanSiapKirim()).single;
    expect(ulang.idOperasi, isNot(lama.idOperasi));
    expect(ulang, lama.copyWith(idOperasi: ulang.idOperasi));
  });

  test('memperbaiki nama tidak mengalahkan "ubah kategori" yang sudah '
      'menunggu', () async {
    final id = await tambah();
    final buat = (await antrean()).single;
    await layanan.ubahItem(id, isianItem(kategori: 'Lainnya'));
    await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(buat.idOperasi)]);

    await layanan.ubahItem(id, isianItem(nama: 'Es', kategori: 'Lainnya'));

    final [buatBaru, kategori, nama] = await db.ambilAntreanSiapKirim();
    expect(jsonDecode(buatBaru.data!), {
      'nama_item': 'Es',
      'kategori': 'Lainnya',
      'satuan': 'balok',
      'stok_minimum_x100': 6000,
      'stok_x100': 5000,
    });
    expect(buatBaru.waktuPerubahan, buat.waktuPerubahan);
    expect(jsonDecode(kategori.data!), {'kategori': 'Lainnya'});
    expect(jsonDecode(nama.data!), {'nama_item': 'Es'});
  });

  test('sesuaikan stok item yang ditolak berakhir di 140', () async {
    final id = await tambah();
    await catat(beli(id));
    final [buat, pembelian] = await antrean();
    await db.terapkanHasilSync([
      HasilSinkronOperasi.ditolak(buat.idOperasi),
      HasilSinkronOperasi.ditolak(
        pembelian.idOperasi,
        kodePenolakan: 'INDUK_DITOLAK',
      ),
    ]);

    await layanan.sesuaikanStok(id, stokBaruX100: 14000, alasan: 'rusak');

    final operasi = await db.ambilAntreanSiapKirim();
    expect(operasi.map((o) => (o.entitas, o.operasi)), [
      (EntitasSinkron.perbekalan, OperasiSinkron.buat),
      (EntitasSinkron.pembelian, OperasiSinkron.buat),
      (EntitasSinkron.perbekalan, OperasiSinkron.ubah),
    ]);
    // "Buat" tidak mengenal alasan. Stok akhir ditentukan "ubah" terakhir.
    expect(
      jsonDecode(operasi.first.data!),
      isNot(contains('alasan_penyesuaian')),
    );
    expect(jsonDecode(operasi.last.data!), {
      'stok_x100': 14000,
      'alasan_penyesuaian': 'rusak',
    });
    expect(await stok(), [14000]);
  });

  test('antrean gagal ditulis membatalkan data dan stok', () async {
    final item = await tambah();
    final id = await catat(beli(item));
    final sebelum = await layanan.muat();
    await db.customStatement('DROP TABLE antrean_sinkron');

    for (final aksi in [
      () => layanan.tambahItem(isianItem(), stokAwalX100: 0),
      () => layanan.ubahItem(item, isianItem(nama: 'Solar')),
      () => layanan.sesuaikanStok(item, stokBaruX100: 1, alasan: 'x'),
      () => layanan.catatPembelian(beli(item)),
      () => layanan.ubahPembelian(id, beli(item, kuantitas: 1000)),
      () => layanan.hapusPembelian(id),
    ]) {
      await expectLater(aksi(), throwsA(anything));
    }
    final sesudah = await layanan.muat();
    expect(sesudah.item, sebelum.item);
    expect(sesudah.pembelian, sebelum.pembelian);
  });

  test('layar memakai database lokal dan nama akun yang masuk', () async {
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiTes.new),
        databaseLokalProvider.overrideWithValue(db),
      ],
    );
    addTearDown(wadah.dispose);
    final id = await tambah();

    await wadah
        .read(layananPerbekalanProvider)
        .sesuaikanStok(id, stokBaruX100: 1, alasan: 'x');

    expect((await layanan.muat()).item.single.diubahOleh, 'Budi');
  });
}
