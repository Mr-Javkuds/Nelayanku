import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/layanan_perawatan_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/perawatan/perawatan.dart';

final _sesi = Sesi(
  token: 't',
  peran: Peran.nelayan,
  idPengguna: 'u1',
  namaLengkap: 'Sutrisno',
  idKapal: 'k1',
  kedaluwarsa: DateTime.utc(2100),
);

const PelayaranCatatan pelayaran = (idLokal: 'p1', kode: null, ditutup: false);

IsianPerawatan isian({
  String deskripsi = 'Ganti oli',
  int biaya = 50000,
  DateTime? jadwal,
  PelayaranCatatan? tautan,
}) => (
  jenis: JenisPerawatan.rutin,
  tanggal: DateTime(2026, 12, 24),
  deskripsi: deskripsi,
  biaya: biaya,
  status: StatusPerawatan.terjadwal,
  jadwalBerikutnya: jadwal,
  pelayaran: tautan,
);

void main() {
  late DatabaseLokal db;
  late LayananPerawatanLokal layanan;

  setUp(() {
    db = DatabaseLokal.memori();
    layanan = LayananPerawatanLokal(db);
  });
  tearDown(() => db.close());

  Future<void> tambahPelayaran(String status) => db
      .into(db.pelayaran)
      .insert(
        PelayaranCompanion.insert(
          idLokal: 'p1',
          idKapal: 'k1',
          status: status,
          tglRencanaBerangkat: '2026-12-20',
          estimasiPulang: DateTime.utc(2027),
        ),
      );

  Future<void> tutupPelayaran() => db
      .update(db.pelayaran)
      .write(const PelayaranCompanion(status: Value('Selesai')));

  Matcher ditolak(String pesan) =>
      throwsA(isA<GalatCatatan>().having((g) => g.pesan, 'pesan', pesan));

  test('catat menyimpan data dan antrean memakai nama kolom kontrak', () async {
    await tambahPelayaran('Berlayar');
    await layanan.catat(isian(jadwal: DateTime(2027, 1, 5), tautan: pelayaran));

    final isi = await layanan.muat();
    final antrean = (await db.ambilAntreanMenunggu()).single;
    expect(isi.pelayaranAktif, pelayaran);
    expect(isi.catatan.single.isian.pelayaran, pelayaran);
    expect(isi.catatan.single.idLokal, antrean.idLokal);
    expect(antrean.entitas, EntitasSinkron.perawatan);
    expect(antrean.operasi, OperasiSinkron.buat);
    expect(jsonDecode(antrean.data!), {
      'id_lokal_pelayaran': 'p1',
      'jenis': 'Rutin',
      'tanggal': '2026-12-24',
      'deskripsi': 'Ganti oli',
      'biaya': 50000,
      'status': 'Terjadwal',
      'jadwal_berikutnya': '2027-01-05',
    });
  });

  test('ubah lalu hapus masuk antrean, yang terhapus tidak tampil', () async {
    await layanan.catat(isian());
    final id = (await layanan.muat()).catatan.single.idLokal;

    await layanan.ubah(id, isian(biaya: 0));
    expect((await layanan.muat()).catatan.single.isian.biaya, 0);

    await layanan.hapus(id);
    expect((await layanan.muat()).catatan, isEmpty);
    final baris = await db.select(db.perawatan).getSingle();
    expect(baris.dihapusPada, isNotNull);
    final antrean = await db.ambilAntreanMenunggu();
    expect(antrean.map((a) => a.operasi), [
      OperasiSinkron.buat,
      OperasiSinkron.ubah,
      OperasiSinkron.hapus,
    ]);
    expect(antrean.map((a) => a.idOperasi).toSet(), hasLength(3));
    expect(antrean.last.data, isNull);
    await expectLater(layanan.hapus(id), ditolak('Data tidak ditemukan.'));
  });

  test('isian yang salah ditolak dan tidak disimpan', () async {
    final salah = {
      'Deskripsi wajib diisi.': isian(deskripsi: '   '),
      'Deskripsi maksimal 500 huruf.': isian(deskripsi: 'a' * 501),
      'Biaya tidak boleh negatif.': isian(biaya: -1),
      'Jadwal berikutnya harus setelah tanggal perawatan.': isian(
        jadwal: DateTime(2026, 12, 24),
      ),
    };
    for (final MapEntry(key: pesan, value: data) in salah.entries) {
      await expectLater(layanan.catat(data), ditolak(pesan));
    }
    expect(await db.select(db.perawatan).get(), isEmpty);
    expect(await db.ambilAntreanMenunggu(), isEmpty);
  });

  test('pelayaran yang sudah ditutup tidak bisa diubah catatannya', () async {
    await tambahPelayaran('Berlayar');
    await layanan.catat(isian(tautan: pelayaran));
    await layanan.catat(isian());
    final catatan = (await layanan.muat()).catatan;
    final tertaut = catatan.first.idLokal;
    final lepas = catatan.last.idLokal;
    await tutupPelayaran();
    final sebelum = await db.select(db.perawatan).get();

    final pesan = ditolak(pesanPelayaranDitutup);
    await expectLater(layanan.catat(isian(tautan: pelayaran)), pesan);
    await expectLater(layanan.ubah(tertaut, isian()), pesan);
    await expectLater(layanan.ubah(lepas, isian(tautan: pelayaran)), pesan);
    await expectLater(layanan.hapus(tertaut), pesan);
    expect(await db.ambilAntreanMenunggu(), hasLength(2));
    expect(await db.select(db.perawatan).get(), sebelum);
  });

  test('tautan ke pelayaran yang tidak ada di HP tidak hilang', () async {
    await layanan.catat(isian(tautan: pelayaran));
    final satu = (await layanan.muat()).catatan.single;

    await layanan.ubah(satu.idLokal, satu.isian);

    final baris = await db.select(db.perawatan).getSingle();
    expect(baris.idLokalPelayaran, 'p1');
  });

  Future<void> jawab(ItemAntreanSinkron operasi, {bool diterima = false}) =>
      db.terapkanHasilSync([
        diterima
            ? HasilSinkronOperasi.diterima(operasi.idOperasi)
            : HasilSinkronOperasi.ditolak(operasi.idOperasi),
      ]);

  test('hapus setelah "buat" ditolak tidak menyisakan antrean', () async {
    await layanan.catat(isian());
    final buat = (await db.ambilAntreanMenunggu()).single;
    await jawab(buat);

    await layanan.hapus(buat.idLokal);

    expect(await db.select(db.antreanSinkron).get(), isEmpty);
    expect((await layanan.muat()).catatan, isEmpty);
  });

  test('hapus setelah "ubah" ditolak tetap siap dikirim', () async {
    await layanan.catat(isian());
    final buat = (await db.ambilAntreanMenunggu()).single;
    await jawab(buat, diterima: true);
    await layanan.ubah(buat.idLokal, isian(biaya: 0));
    await jawab((await db.ambilAntreanMenunggu()).single);

    await layanan.hapus(buat.idLokal);

    final siap = await db.ambilAntreanSiapKirim();
    expect(siap.single.operasi, OperasiSinkron.hapus);
    expect(await db.ambilAntreanDitolak(sesi: _sesi), isEmpty);
  });

  test('antrean gagal ditulis membatalkan perubahan data', () async {
    await layanan.catat(isian());
    final sebelum = await db.select(db.perawatan).get();
    final id = sebelum.single.idLokal;
    await db.customStatement('DROP TABLE antrean_sinkron');

    await expectLater(layanan.catat(isian()), throwsA(anything));
    await expectLater(layanan.ubah(id, isian(biaya: 0)), throwsA(anything));
    await expectLater(layanan.hapus(id), throwsA(anything));
    expect(await db.select(db.perawatan).get(), sebelum);
  });
}
