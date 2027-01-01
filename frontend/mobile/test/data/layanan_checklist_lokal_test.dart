import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/layanan_checklist_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/catatan/catatan.dart';

IsianChecklist isian({
  String nama = 'Kotak P3K',
  String status = 'Belum siap',
  String? alasan,
}) => (namaItem: nama, kategori: 'Obat', status: status, alasan: alasan);

PelayaranCompanion pelayaran() => PelayaranCompanion.insert(
  idLokal: 'p1',
  idKapal: 'k1',
  status: 'Persiapan',
  tglRencanaBerangkat: '2027-01-05',
  estimasiPulang: DateTime.utc(2027, 6),
);

void main() {
  late DatabaseLokal db;
  late LayananChecklistLokal layanan;

  setUp(() async {
    db = DatabaseLokal.memori();
    layanan = LayananChecklistLokal(db, 'k1');
    await db.into(db.pelayaran).insert(pelayaran());
  });
  tearDown(() => db.close());

  Future<List<DataChecklist>> daftar() => layanan.pantau('p1').first;

  Matcher ditolak(String pesan) =>
      throwsA(isA<GalatCatatan>().having((g) => g.pesan, 'pesan', pesan));

  Future<Penolakan?> berlayar() => db.ubahStatusPelayaran(
    idLokalPelayaran: 'p1',
    statusBaru: StatusPelayaran.berlayar,
    waktu: DateTime.utc(2027, 1, 5),
    waktuPerubahan: DateTime.utc(2027, 1, 5),
    sesi: Sesi(
      token: 'token',
      peran: Peran.nelayan,
      idPengguna: 'u1',
      namaLengkap: 'Sutrisno',
      idKapal: 'k1',
      kedaluwarsa: DateTime.utc(2028),
    ),
  );

  test('tambah, ubah, hapus beserta antreannya', () async {
    await layanan.tambah('p1', isian(alasan: 'diabaikan'));
    final id = (await daftar()).single.idLokal;
    await layanan.ubah(id, isian(status: 'Siap'));
    await layanan.hapus(id);

    expect(await daftar(), isEmpty);
    expect((await db.select(db.checklist).getSingle()).dihapusPada, isNotNull);
    final antrean = await db.ambilAntreanMenunggu();
    expect(antrean.map((a) => (a.entitas, a.operasi, a.idLokal)), [
      (EntitasSinkron.checklist, OperasiSinkron.buat, id),
      (EntitasSinkron.checklist, OperasiSinkron.ubah, id),
      (EntitasSinkron.checklist, OperasiSinkron.hapus, id),
    ]);
    expect(jsonDecode(antrean[0].data!), {
      'id_lokal_pelayaran': 'p1',
      'nama_item': 'Kotak P3K',
      'kategori': 'Obat',
      'status': 'Belum siap',
      'alasan_pengecualian': null,
    });
    expect(jsonDecode(antrean[1].data!)['status'], 'Siap');
    expect(antrean[2].data, isNull);
    await expectLater(layanan.hapus(id), ditolak('Data tidak ditemukan.'));
  });

  test('hapus setelah "buat" ditolak tidak menyisakan antrean', () async {
    await layanan.tambah('p1', isian());
    final buat = (await db.ambilAntreanMenunggu()).single;
    await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(buat.idOperasi)]);

    await layanan.hapus(buat.idLokal);

    expect(await db.select(db.antreanSinkron).get(), isEmpty);
    expect(await daftar(), isEmpty);
  });

  test('nama kosong dan pengecualian tanpa alasan ditolak', () async {
    await expectLater(
      layanan.tambah('p1', isian(nama: '  ')),
      ditolak('Nama item wajib diisi.'),
    );
    await expectLater(
      layanan.tambah('p1', isian(status: 'Dikecualikan', alasan: ' ')),
      ditolak('Isi alasan pengecualian untuk item Kotak P3K.'),
    );
    expect(await daftar(), isEmpty);
    expect(await db.ambilAntreanMenunggu(), isEmpty);
  });

  test('di luar Persiapan checklist tidak bisa diubah', () async {
    await layanan.tambah('p1', isian(status: 'Siap'));
    final id = (await daftar()).single.idLokal;
    expect(await berlayar(), isNull);
    final sebelum = await daftar();

    final pesan = ditolak('Checklist hanya dapat diubah saat Persiapan.');
    await expectLater(layanan.tambah('p1', isian()), pesan);
    await expectLater(layanan.ubah(id, isian()), pesan);
    await expectLater(layanan.hapus(id), pesan);
    expect(await daftar(), sebelum);
  });

  test('checklist kapal lain tidak terbaca dan tidak bisa diubah', () async {
    await layanan.tambah('p1', isian());
    final id = (await daftar()).single.idLokal;
    final lain = LayananChecklistLokal(db, 'k2');
    final sebelum = await db.ambilAntreanMenunggu();

    expect(await lain.pantau('p1').first, isEmpty);
    final pesan = ditolak('Data tidak ditemukan.');
    await expectLater(lain.tambah('p1', isian()), pesan);
    await expectLater(lain.ubah(id, isian()), pesan);
    await expectLater(lain.hapus(id), pesan);
    expect(await db.ambilAntreanMenunggu(), sebelum);
    expect(await daftar(), hasLength(1));
  });

  test('mulai berlayar ditolak, lalu diterima dengan pengecualian', () async {
    await layanan.tambah('p1', isian());
    await layanan.tambah('p1', isian(nama: 'Pelampung'));
    await layanan.tambah('p1', isian(nama: 'Terhapus'));
    final item = await daftar();
    await layanan.hapus(item[2].idLokal);
    // Data dari luar bisa saja dikecualikan tanpa alasan.
    await (db.update(db.checklist)
          ..where((t) => t.idLokal.equals(item[1].idLokal)))
        .write(const ChecklistCompanion(status: Value('Dikecualikan')));

    expect(
      (await berlayar())?.pesan,
      '2 item belum siap. Tandai siap atau kecualikan dengan alasan.',
    );

    await layanan.ubah(item[0].idLokal, isian(status: 'Siap'));
    await layanan.ubah(
      item[1].idLokal,
      isian(nama: 'Pelampung', status: 'Dikecualikan', alasan: 'Dipinjam'),
    );
    expect(await berlayar(), isNull);
    final p = await db.select(db.pelayaran).getSingle();
    expect((p.status, p.denganPengecualian), ('Berlayar', true));
  });

  test('checklist kosong menolak berlayar, item siap menerima', () async {
    await layanan.tambah('p1', isian(status: 'Siap'));
    final id = (await daftar()).single.idLokal;
    await layanan.hapus(id);
    final riwayatAwal = await db.select(db.riwayat).get();
    final antreanAwal = await db.select(db.antreanSinkron).get();
    expect(
      (await berlayar())?.pesan,
      'Checklist masih kosong. Tambahkan minimal 1 item.',
    );
    expect((await db.select(db.pelayaran).getSingle()).status, 'Persiapan');
    // Ditolak: riwayat dan antrean tidak berubah.
    expect(await db.select(db.riwayat).get(), riwayatAwal);
    expect(await db.select(db.antreanSinkron).get(), antreanAwal);

    await layanan.tambah('p1', isian(status: 'Siap'));
    expect(await berlayar(), isNull);
    expect((await db.select(db.pelayaran).getSingle()).status, 'Berlayar');
  });

  test('naik dari versi 1 hanya menambah tabel checklist', () async {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final berkas = File('${folder.path}/v1.sqlite');
    final lama = DatabaseLokal(NativeDatabase(berkas));
    await lama.into(lama.pelayaran).insert(pelayaran());
    await lama.customStatement('DROP TABLE checklist');
    await lama.customStatement('PRAGMA user_version = 1');
    await lama.close();

    final baru = DatabaseLokal(NativeDatabase(berkas));
    addTearDown(baru.close);
    expect(await baru.select(baru.checklist).get(), isEmpty);
    expect(await baru.select(baru.pelayaran).get(), hasLength(1));
  });
}
