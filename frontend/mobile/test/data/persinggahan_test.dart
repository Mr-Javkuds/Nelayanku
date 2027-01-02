import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/catatan/catatan.dart' show GalatCatatan;

final _berangkat = DateTime.utc(2027, 1, 5, 1);
final _kini = DateTime.utc(2027, 1, 10, 4);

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

  setUp(() => db = DatabaseLokal.memori());
  tearDown(() => db.close());

  Future<void> isiPelayaran({
    String id = 'p-1',
    String idKapal = 'k-1',
    String status = 'Berlayar',
  }) => db
      .into(db.pelayaran)
      .insert(
        PelayaranCompanion.insert(
          idLokal: id,
          idKapal: idKapal,
          status: status,
          tglRencanaBerangkat: '2027-01-05',
          waktuBerangkat: status == 'Persiapan'
              ? const Value.absent()
              : Value(_berangkat),
          estimasiPulang: DateTime.utc(2027, 1, 20),
        ),
      );

  Future<void> isiPenjualan({
    String id = 'pj-1',
    String idPelayaran = 'p-1',
    String? idPersinggahan = 's-1',
    DateTime? dihapusPada,
  }) => db
      .into(db.penjualan)
      .insert(
        PenjualanCompanion.insert(
          idLokal: id,
          idLokalPelayaran: idPelayaran,
          idLokalJenis: 'j-1',
          idLokalPersinggahan: Value(idPersinggahan),
          tanggal: '2027-01-08',
          lokasi: 'TPI Juwana',
          jumlahX100: 1000,
          hargaPerKg: 25000,
          namaIkan: 'Tongkol',
          dihapusPada: Value(dihapusPada),
        ),
      );

  Future<Object?> catat({
    String id = 's-1',
    String idPelayaran = 'p-1',
    String lokasi = '  Pelabuhan Juwana  ',
    DateTime? tiba,
    DateTime? berangkat,
    String? catatan = '   ',
    bool konfirmasi = false,
    Sesi? sesi,
  }) => db.catatPersinggahan(
    idLokal: id,
    idLokalPelayaran: idPelayaran,
    lokasi: lokasi,
    tglTiba: tiba ?? DateTime(2027, 1, 8),
    tglBerangkat: berangkat,
    catatan: catatan,
    konfirmasiTanggal: konfirmasi,
    waktuPerubahan: _kini,
    sesi: sesi ?? _sesi(),
  );

  test(
    'catat, ubah, dan hapus menyimpan data serta antrean sesuai kontrak',
    () async {
      await isiPelayaran();
      expect(await catat(), isNull);

      final tersimpan = await db.select(db.persinggahan).getSingle();
      expect(tersimpan.lokasi, 'Pelabuhan Juwana');
      expect(tersimpan.tglTiba, '2027-01-08');
      expect(tersimpan.tglBerangkat, isNull);
      expect(tersimpan.catatan, isNull);

      final buat = (await db.ambilAntreanMenunggu()).single;
      expect(buat.entitas, EntitasSinkron.persinggahan);
      expect(buat.operasi, OperasiSinkron.buat);
      expect(buat.idLokal, 's-1');
      expect(jsonDecode(buat.data!), {
        'id_lokal_pelayaran': 'p-1',
        'lokasi': 'Pelabuhan Juwana',
        'tgl_tiba': '2027-01-08',
        'tgl_berangkat': null,
        'catatan': null,
        'konfirmasi_tanggal': false,
      });

      final ubah = await db.ubahPersinggahan(
        idLokal: 's-1',
        lokasi: 'TPI Rembang',
        tglTiba: DateTime(2027, 1, 8),
        tglBerangkat: DateTime(2027, 1, 8),
        catatan: 'Isi es',
        waktuPerubahan: _kini,
        sesi: _sesi(),
      );
      expect(ubah, isNull);
      final sesudahUbah = await db.select(db.persinggahan).getSingle();
      expect(sesudahUbah.lokasi, 'TPI Rembang');
      expect(sesudahUbah.tglBerangkat, '2027-01-08');
      expect(sesudahUbah.catatan, 'Isi es');

      final hapus = await db.hapusPersinggahan(
        idLokal: 's-1',
        dihapusPada: _kini,
        sesi: _sesi(),
      );
      expect(hapus, isNull);
      expect((await db.select(db.persinggahan).getSingle()).dihapusPada, _kini);

      final antrean = await db.ambilAntreanMenunggu();
      expect(antrean.map((a) => a.operasi), [
        OperasiSinkron.buat,
        OperasiSinkron.ubah,
        OperasiSinkron.hapus,
      ]);
      expect(antrean.last.data, isNull);
    },
  );

  test('menolak peran selain Nelayan, tanpa kapal, dan kapal lain', () async {
    await isiPelayaran();
    await isiPelayaran(id: 'p-lain', idKapal: 'k-2');

    for (final s in [_sesi(peran: Peran.pengelola), _sesi(idKapal: null)]) {
      final gagal = await db.catatPersinggahan(
        idLokalPelayaran: 'p-1',
        lokasi: 'Juwana',
        tglTiba: DateTime(2027, 1, 8),
        waktuPerubahan: _kini,
        sesi: s,
      );
      expect(gagal, isNotNull);
      final p = gagal!;
      expect(p.kode, 'AKSES_DITOLAK');
      expect(p.pesan, 'Hak akses tidak mencukupi.');
    }

    final kapalLain = await db.catatPersinggahan(
      idLokalPelayaran: 'p-lain',
      lokasi: 'Juwana',
      tglTiba: DateTime(2027, 1, 8),
      waktuPerubahan: _kini,
      sesi: _sesi(),
    );
    expect(kapalLain?.kode, 'TIDAK_DITEMUKAN');
    expect(kapalLain?.pesan, 'Data tidak ditemukan.');
    expect(await db.select(db.persinggahan).get(), isEmpty);
    expect(await db.ambilAntreanMenunggu(), isEmpty);
  });

  test('menolak pelayaran yang tidak berstatus Berlayar', () async {
    await isiPelayaran(id: 'p-siap', status: 'Persiapan');
    await isiPelayaran(id: 'p-selesai', status: 'Selesai');
    await isiPelayaran(id: 'p-batal', status: 'Dibatalkan');

    final siap = await db.catatPersinggahan(
      idLokalPelayaran: 'p-siap',
      lokasi: 'Juwana',
      tglTiba: DateTime(2027, 1, 8),
      waktuPerubahan: _kini,
      sesi: _sesi(),
    );
    expect(siap?.kode, 'PELAYARAN_TIDAK_BERLAYAR');
    expect(
      siap?.pesan,
      'Persinggahan hanya dapat dicatat saat pelayaran Berlayar.',
    );

    for (final id in ['p-selesai', 'p-batal']) {
      final tutup = await db.catatPersinggahan(
        idLokalPelayaran: id,
        lokasi: 'Juwana',
        tglTiba: DateTime(2027, 1, 8),
        waktuPerubahan: _kini,
        sesi: _sesi(),
      );
      expect(tutup?.kode, 'PELAYARAN_SUDAH_DITUTUP');
      expect(
        tutup?.pesan,
        'Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.',
      );
    }
  });

  test('memvalidasi lokasi, urutan tanggal, dan konfirmasi D02', () async {
    await isiPelayaran();

    final kosong = await db.catatPersinggahan(
      idLokalPelayaran: 'p-1',
      lokasi: '   ',
      tglTiba: DateTime(2027, 1, 8),
      waktuPerubahan: _kini,
      sesi: _sesi(),
    );
    expect(kosong?.kode, 'ISIAN_TIDAK_SAH');
    expect(kosong?.pesan, 'Lokasi pelabuhan wajib diisi.');

    final panjang = await db.catatPersinggahan(
      idLokalPelayaran: 'p-1',
      lokasi: 'A' * 101,
      tglTiba: DateTime(2027, 1, 8),
      waktuPerubahan: _kini,
      sesi: _sesi(),
    );
    expect(panjang?.kode, 'ISIAN_TIDAK_SAH');
    expect(panjang?.pesan, 'Lokasi pelabuhan maksimal 100 karakter.');

    final tepat = await db.catatPersinggahan(
      idLokal: 's-100',
      idLokalPelayaran: 'p-1',
      lokasi: 'A' * 100,
      tglTiba: DateTime(2027, 1, 8),
      waktuPerubahan: _kini,
      sesi: _sesi(),
    );
    expect(tepat, isNull);

    final terbalik = await db.catatPersinggahan(
      idLokalPelayaran: 'p-1',
      lokasi: 'Juwana',
      tglTiba: DateTime(2027, 1, 8),
      tglBerangkat: DateTime(2027, 1, 7),
      waktuPerubahan: _kini,
      sesi: _sesi(),
    );
    expect(terbalik?.kode, 'ISIAN_TIDAK_SAH');
    expect(
      terbalik?.pesan,
      'Tanggal berangkat tidak boleh sebelum tanggal tiba.',
    );

    final luar = await db.catatPersinggahan(
      idLokalPelayaran: 'p-1',
      lokasi: 'Juwana',
      tglTiba: DateTime(2027, 1, 4),
      waktuPerubahan: _kini,
      sesi: _sesi(),
    );
    expect(luar?.kode, 'TANGGAL_PERLU_KONFIRMASI');
    expect(
      luar?.pesan,
      'Tanggal di luar rentang pelayaran. Konfirmasi bila sudah benar.',
    );

    final dikonfirmasi = await db.catatPersinggahan(
      idLokal: 's-luar',
      idLokalPelayaran: 'p-1',
      lokasi: 'Juwana',
      tglTiba: DateTime(2027, 1, 4),
      konfirmasiTanggal: true,
      waktuPerubahan: _kini,
      sesi: _sesi(),
    );
    expect(dikonfirmasi, isNull);
  });

  test('ubah dan hapus menolak data kapal lain serta data tidak ada', () async {
    await isiPelayaran();
    await catat();

    final ubahLain = await db.ubahPersinggahan(
      idLokal: 's-1',
      lokasi: 'Rembang',
      tglTiba: DateTime(2027, 1, 8),
      waktuPerubahan: _kini,
      sesi: _sesi(idKapal: 'k-2'),
    );
    final hapusLain = await db.hapusPersinggahan(
      idLokal: 's-1',
      dihapusPada: _kini,
      sesi: _sesi(idKapal: 'k-2'),
    );
    expect(ubahLain?.kode, 'TIDAK_DITEMUKAN');
    expect(hapusLain?.kode, 'TIDAK_DITEMUKAN');
    expect((await db.select(db.persinggahan).getSingle()).dihapusPada, isNull);
  });

  test(
    'hapus menolak persinggahan yang masih dipakai penjualan aktif',
    () async {
      await isiPelayaran();
      await catat();
      await isiPenjualan();

      final ditolak = await db.hapusPersinggahan(
        idLokal: 's-1',
        dihapusPada: _kini,
        sesi: _sesi(),
      );
      expect(ditolak?.kode, 'MASIH_DIPAKAI');
      expect(
        ditolak?.pesan,
        'Pelabuhan Juwana sudah dipakai dan tidak bisa dihapus.',
      );
      expect(
        (await db.select(db.persinggahan).getSingle()).dihapusPada,
        isNull,
      );

      await (db.update(db.penjualan)..where((t) => t.idLokal.equals('pj-1')))
          .write(PenjualanCompanion(dihapusPada: Value(_kini)));
      final boleh = await db.hapusPersinggahan(
        idLokal: 's-1',
        dihapusPada: _kini,
        sesi: _sesi(),
      );
      expect(boleh, isNull);
    },
  );

  test('hapus membersihkan antrean bila operasi buatnya ditolak', () async {
    await isiPelayaran();
    await catat();
    final op = (await db.ambilAntreanMenunggu()).single.idOperasi;
    await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(op)]);

    final hapus = await db.hapusPersinggahan(
      idLokal: 's-1',
      dihapusPada: _kini,
      sesi: _sesi(),
    );
    expect(hapus, isNull);
    expect(await db.select(db.antreanSinkron).get(), isEmpty);
  });

  test('buangDataDitolak menolak membuang persinggahan yang dipakai penjualan lain', () async {
    await isiPelayaran(status: 'Berlayar');
    await catat();
    final opSinggah = (await db.ambilAntreanMenunggu()).single.idOperasi;
    await isiPenjualan();
    await db.tambahAntreanSinkron(
      idOperasi: 'op-jual',
      entitas: EntitasSinkron.penjualan,
      operasi: OperasiSinkron.buat,
      idLokal: 'pj-1',
      waktuPerubahan: _kini,
      data: '{"id_lokal_persinggahan":"s-1"}',
    );
    await db.terapkanHasilSync([
      HasilSinkronOperasi.ditolak(opSinggah),
      const HasilSinkronOperasi.diterima('op-jual'),
    ]);
    await (db.update(db.pelayaran)..where((t) => t.idLokal.equals('p-1')))
        .write(const PelayaranCompanion(status: Value('Selesai')));

    await expectLater(
      db.buangDataDitolak(opSinggah, sesi: _sesi()),
      throwsA(
        isA<GalatCatatan>().having(
          (e) => e.pesan,
          'pesan',
          'Pelabuhan Juwana sudah dipakai dan tidak bisa dihapus.',
        ),
      ),
    );
    expect(await db.select(db.persinggahan).get(), hasLength(1));
    expect(await db.select(db.penjualan).get(), hasLength(1));
  });

  test('buangDataDitolak hanya cocokkan id_lokal_persinggahan JSON', () async {
    await isiPelayaran(status: 'Berlayar');
    await catat(id: 's-1');
    final opSinggah = (await db.ambilAntreanMenunggu()).single.idOperasi;
    await isiPenjualan(id: 'pj-catatan', idPersinggahan: null);
    await db.tambahAntreanSinkron(
      idOperasi: 'op-lain',
      entitas: EntitasSinkron.penjualan,
      operasi: OperasiSinkron.buat,
      idLokal: 'pj-catatan',
      waktuPerubahan: _kini,
      data: '{"id_lokal_persinggahan":null,"pembeli":"dari s-1"}',
    );
    await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(opSinggah)]);
    await (db.update(db.pelayaran)..where((t) => t.idLokal.equals('p-1')))
        .write(const PelayaranCompanion(status: Value('Selesai')));

    expect(await db.buangDataDitolak(opSinggah, sesi: _sesi()), isTrue);
    expect(await db.select(db.persinggahan).get(), isEmpty);
    expect(await db.select(db.penjualan).get(), hasLength(1));
  });

  test('buangDataDitolak tidak membuang penjualan yang sudah dilepas dari persinggahan', () async {
    await isiPelayaran(status: 'Berlayar');
    await catat(id: 's-1');
    final opSinggah = (await db.ambilAntreanMenunggu()).single.idOperasi;
    await isiPenjualan(id: 'pj-1', idPersinggahan: null);
    await db.tambahAntreanSinkron(
      idOperasi: 'op-jual',
      entitas: EntitasSinkron.penjualan,
      operasi: OperasiSinkron.buat,
      idLokal: 'pj-1',
      waktuPerubahan: _kini,
      data: '{"id_lokal_persinggahan":"s-1"}',
    );
    await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(opSinggah)]);
    await (db.update(db.pelayaran)..where((t) => t.idLokal.equals('p-1')))
        .write(const PelayaranCompanion(status: Value('Selesai')));

    expect(await db.buangDataDitolak(opSinggah, sesi: _sesi()), isTrue);
    expect(await db.select(db.persinggahan).get(), isEmpty);
    expect((await db.select(db.penjualan).getSingle()).idLokal, 'pj-1');
    expect((await db.ambilAntreanMenunggu()).single.idOperasi, 'op-jual');
  });

  test('buangDataDitolak menolak persinggahan yang masih dipakai penjualan menunggu', () async {
    await isiPelayaran(status: 'Berlayar');
    await catat(id: 's-1');
    final opSinggah = (await db.ambilAntreanMenunggu()).single.idOperasi;
    await isiPenjualan(id: 'pj-1', idPersinggahan: 's-1');
    await db.tambahAntreanSinkron(
      idOperasi: 'op-jual',
      entitas: EntitasSinkron.penjualan,
      operasi: OperasiSinkron.buat,
      idLokal: 'pj-1',
      waktuPerubahan: _kini,
      data: '{"id_lokal_persinggahan":"s-1"}',
    );
    await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(opSinggah)]);
    await (db.update(db.pelayaran)..where((t) => t.idLokal.equals('p-1')))
        .write(const PelayaranCompanion(status: Value('Selesai')));

    await expectLater(
      db.buangDataDitolak(opSinggah, sesi: _sesi()),
      throwsA(
        isA<GalatCatatan>().having(
          (e) => e.pesan,
          'pesan',
          'Pelabuhan Juwana sudah dipakai dan tidak bisa dihapus.',
        ),
      ),
    );
    expect(await db.select(db.persinggahan).get(), hasLength(1));
    expect(await db.select(db.penjualan).get(), hasLength(1));
    expect((await db.ambilAntreanMenunggu()).single.idOperasi, 'op-jual');
  });

  test('buangDataDitolak tidak membuang penjualan yang pindah ke persinggahan lain', () async {
    await isiPelayaran(status: 'Berlayar');
    await catat(id: 's-1');
    final opSinggah = (await db.ambilAntreanMenunggu()).single.idOperasi;
    await catat(id: 's-2', lokasi: 'Pelabuhan Rembang');
    await isiPenjualan(id: 'pj-1', idPersinggahan: 's-2');
    await db.tambahAntreanSinkron(
      idOperasi: 'op-jual',
      entitas: EntitasSinkron.penjualan,
      operasi: OperasiSinkron.buat,
      idLokal: 'pj-1',
      waktuPerubahan: _kini,
      data: '{"id_lokal_persinggahan":"s-1"}',
    );
    await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(opSinggah)]);
    await (db.update(db.pelayaran)..where((t) => t.idLokal.equals('p-1')))
        .write(const PelayaranCompanion(status: Value('Selesai')));

    expect(await db.buangDataDitolak(opSinggah, sesi: _sesi()), isTrue);
    expect((await db.select(db.persinggahan).get()).map((s) => s.idLokal), [
      's-2',
    ]);
    expect((await db.select(db.penjualan).getSingle()).idLokal, 'pj-1');
    expect(
      (await db.ambilAntreanMenunggu()).map((o) => o.idOperasi),
      contains('op-jual'),
    );
  });

  test(
    'batalkanHapus penjualan ditolak bila persinggahan sudah dihapus',
    () async {
      await isiPelayaran();
      await db
          .into(db.jenisIkan)
          .insert(
            JenisIkanCompanion.insert(idLokal: 'j-1', namaIkan: 'Tongkol'),
          );
      await catat(id: 's-1');
      await (db.update(db.persinggahan)..where((t) => t.idLokal.equals('s-1')))
          .write(PersinggahanCompanion(dihapusPada: Value(_kini)));
      await isiPenjualan(id: 'pj-1', idPersinggahan: 's-1', dihapusPada: _kini);
      await db.tambahAntreanSinkron(
        idOperasi: 'op-hapus-jual',
        entitas: EntitasSinkron.penjualan,
        operasi: OperasiSinkron.hapus,
        idLokal: 'pj-1',
        waktuPerubahan: _kini,
      );
      await db.terapkanHasilSync(const [
        HasilSinkronOperasi.ditolak('op-hapus-jual'),
      ]);

      await expectLater(
        db.batalkanHapus('op-hapus-jual', sesi: _sesi()),
        throwsA(
          isA<GalatCatatan>().having(
            (e) => e.pesan,
            'pesan',
            'Pelabuhan Juwana sudah dihapus. '
                'Batalkan hapus persinggahan itu lebih dulu.',
          ),
        ),
      );
      expect((await db.select(db.penjualan).getSingle()).dihapusPada, _kini);
    },
  );
}
