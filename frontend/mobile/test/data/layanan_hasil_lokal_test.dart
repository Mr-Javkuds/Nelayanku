import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/layanan_hasil_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/hasil/hasil.dart';

Sesi sesi({Peran peran = Peran.nelayan, String? idKapal = 'k1'}) => Sesi(
  token: 't',
  peran: peran,
  idPengguna: 'u1',
  namaLengkap: 'Sutrisno',
  idKapal: idKapal,
  kedaluwarsa: DateTime.utc(2100),
);

class _SesiTes extends SesiNotifier {
  @override
  Sesi? build() => sesi();
}

final berangkat = DateTime.now().subtract(const Duration(days: 5));
final kemarin = DateTime.now().subtract(const Duration(days: 1));

IsianTangkapan tangkap(String idJenis, int kg) => (
  idJenis: idJenis,
  tanggal: kemarin,
  lokasiPerairan: ' Laut Banda ',
  beratX100: kg * 100,
);

IsianPenjualan jual(
  String idJenis,
  int kg, {
  String? idPersinggahan,
  DateTime? tanggal,
  String lokasi = ' Ambon ',
  int harga = 25000,
}) => (
  idJenis: idJenis,
  idPersinggahan: idPersinggahan,
  tanggal: tanggal ?? kemarin,
  lokasi: lokasi,
  jumlahX100: kg * 100,
  hargaPerKg: harga,
  pembeli: ' ',
);

const tidakAda = 'Data tidak ditemukan.';

void main() {
  late DatabaseLokal db;
  late LayananHasilLokal layanan;
  late String tongkol;

  Future<void> tambahPelayaran(String id, String idKapal) => db
      .into(db.pelayaran)
      .insert(
        PelayaranCompanion.insert(
          idLokal: id,
          idKapal: idKapal,
          status: 'Berlayar',
          tglRencanaBerangkat: '2026-12-20',
          waktuBerangkat: Value(berangkat),
          estimasiPulang: DateTime.utc(2100),
        ),
      );

  setUp(() async {
    db = DatabaseLokal.memori();
    layanan = LayananHasilLokal(db, sesi());
    await tambahPelayaran('p1', 'k1');
    tongkol = await layanan.tambahJenis(nama: ' Tongkol ');
  });
  tearDown(() => db.close());

  Matcher ditolak(String pesan) =>
      throwsA(isA<GalatCatatan>().having((g) => g.pesan, 'pesan', pesan));

  Future<String> catatTangkapan(int kg) async {
    await layanan.catatTangkapan(tangkap(tongkol, kg));
    return (await layanan.muat()).tangkapan.last.idLokal;
  }

  Future<String> catatPenjualan(int kg) async {
    await layanan.catatPenjualan(jual(tongkol, kg), tanggalDikonfirmasi: false);
    return (await layanan.muat()).penjualan.last.idLokal;
  }

  Future<int> stokKg() async => stokX100(await layanan.muat(), tongkol) ~/ 100;

  Future<void> ubahStatus(String status) =>
      db.update(db.pelayaran).write(PelayaranCompanion(status: Value(status)));

  /// Memastikan penolakan tidak mengubah data maupun antrean.
  Future<void> pastikanDitolak(
    Future<void> Function() aksi,
    String pesan,
  ) async {
    Future<List<Object>> potret() async => [
      ...await db.select(db.jenisIkan).get(),
      ...await db.select(db.tangkapan).get(),
      ...await db.select(db.penjualan).get(),
      ...await db.select(db.antreanSinkron).get(),
    ];
    final sebelum = await potret();
    await expectLater(aksi(), ditolak(pesan));
    expect(await potret(), sebelum);
  }

  test('SRS-F08 uji 1 dan 2: berat 0 dan nama ganda ditolak', () async {
    await pastikanDitolak(
      () => layanan.catatTangkapan(tangkap(tongkol, 0)),
      'Berat harus lebih dari 0 dan maksimal 100.000 kg.',
    );
    await pastikanDitolak(
      () => layanan.tambahJenis(nama: 'TONGKOL'),
      'Jenis ikan sudah ada.',
    );
  });

  test(
    'SRS-F08 uji 3: tangkapan 400 kg menaikkan stok dan mengantre',
    () async {
      final id = await catatTangkapan(400);

      expect(await stokKg(), 400);
      final [jenis, tangkapan] = await db.ambilAntreanMenunggu();
      expect(
        (jenis.entitas, jenis.idLokal),
        (EntitasSinkron.jenisIkan, tongkol),
      );
      expect(jsonDecode(jenis.data!), {
        'nama_ikan': 'Tongkol',
        'keterangan': null,
      });
      expect(
        (tangkapan.entitas, tangkapan.operasi, tangkapan.idLokal),
        (EntitasSinkron.tangkapan, OperasiSinkron.buat, id),
      );
      expect(jsonDecode(tangkapan.data!), {
        'id_lokal_pelayaran': 'p1',
        'id_lokal_jenis': tongkol,
        'tanggal': kemarin.toIso8601String().substring(0, 10),
        'lokasi_perairan': 'Laut Banda',
        'berat_x100': 40000,
      });
    },
  );

  test('antrean ubah dan hapus tangkapan, dan jenis berketerangan', () async {
    final id = await catatTangkapan(400);
    final cakalang = await layanan.tambahJenis(
      nama: 'Cakalang',
      keterangan: ' Ikan kecil ',
    );
    await layanan.ubahTangkapan(id, tangkap(cakalang, 250));
    await layanan.hapusTangkapan(id);

    final antrean = await db.ambilAntreanMenunggu();
    final [jenis, ubah, hapus] = antrean.skip(2).toList();
    expect(
      (jenis.entitas, jenis.operasi, jenis.idLokal),
      (EntitasSinkron.jenisIkan, OperasiSinkron.buat, cakalang),
    );
    expect(jsonDecode(jenis.data!), {
      'nama_ikan': 'Cakalang',
      'keterangan': 'Ikan kecil',
    });
    expect(
      (ubah.entitas, ubah.operasi, ubah.idLokal),
      (EntitasSinkron.tangkapan, OperasiSinkron.ubah, id),
    );
    expect(jsonDecode(ubah.data!), {
      'id_lokal_pelayaran': 'p1',
      'id_lokal_jenis': cakalang,
      'tanggal': kemarin.toIso8601String().substring(0, 10),
      'lokasi_perairan': 'Laut Banda',
      'berat_x100': 25000,
    });
    expect(
      (hapus.entitas, hapus.operasi, hapus.idLokal, hapus.data),
      (EntitasSinkron.tangkapan, OperasiSinkron.hapus, id, null),
    );
  });

  test(
    'SRS-F08 uji 4: tangkapan yang sudah terjual tidak bisa dikurangi',
    () async {
      final id = await catatTangkapan(400);
      await catatPenjualan(300);
      final cakalang = await layanan.tambahJenis(nama: 'Cakalang');
      const pesan =
          'Tidak bisa diubah. 300 kg Tongkol dari pelayaran ini sudah terjual.';

      await pastikanDitolak(() => layanan.hapusTangkapan(id), pesan);
      await pastikanDitolak(
        () => layanan.ubahTangkapan(id, tangkap(tongkol, 200)),
        pesan,
      );
      // Mengganti jenis sama dengan menghilangkan seluruh Tongkol.
      await pastikanDitolak(
        () => layanan.ubahTangkapan(id, tangkap(cakalang, 400)),
        pesan,
      );
      expect(await stokKg(), 100);

      await layanan.ubahTangkapan(id, tangkap(tongkol, 300));
      expect(await stokKg(), 0);
    },
  );

  test('tangkapan lain ikut menutup jumlah yang terjual', () async {
    final id = await catatTangkapan(400);
    await catatTangkapan(300);
    await catatPenjualan(300);

    await layanan.hapusTangkapan(id);
    expect(await stokKg(), 0);
  });

  test('SRS-F09 uji 1: jual melebihi stok ditolak dengan stoknya', () async {
    await catatTangkapan(1200);
    await pastikanDitolak(
      () => layanan.catatPenjualan(
        jual(tongkol, 1500),
        tanggalDikonfirmasi: false,
      ),
      'Stok Tongkol tersedia 1.200 kg; jumlah dijual 1.500 kg.',
    );
  });

  test('SRS-F09 uji 2: total dihitung sistem, juga saat diubah', () async {
    await catatTangkapan(400);
    final id = await catatPenjualan(300);
    Future<int?> total() async =>
        (await db.select(db.penjualan).getSingle()).totalHarga;
    expect(await total(), 7500000);

    // Jumlah lama tidak ikut mengurangi stok, jadi 400 kg masih boleh.
    await layanan.ubahPenjualan(
      id,
      jual(tongkol, 400),
      tanggalDikonfirmasi: false,
    );
    expect((await total(), await stokKg()), (10000000, 0));
    await pastikanDitolak(
      () => layanan.ubahPenjualan(
        id,
        jual(tongkol, 401),
        tanggalDikonfirmasi: false,
      ),
      'Stok Tongkol tersedia 400 kg; jumlah dijual 401 kg.',
    );
    final ubah = (await db.ambilAntreanMenunggu()).last;
    expect((ubah.operasi, ubah.idLokal), (OperasiSinkron.ubah, id));
    expect(jsonDecode(ubah.data!), {
      'id_lokal_pelayaran': 'p1',
      'id_lokal_jenis': tongkol,
      'id_lokal_persinggahan': null,
      'tanggal': kemarin.toIso8601String().substring(0, 10),
      'lokasi': 'Ambon',
      'jumlah_x100': 40000,
      'harga_per_kg': 25000,
      'pembeli': null,
      'konfirmasi_tanggal': false,
    });
  });

  test('SRS-F09 uji 3: selain Berlayar semua perubahan ditolak', () async {
    final idTangkapan = await catatTangkapan(400);
    final idPenjualan = await catatPenjualan(100);
    for (final status in ['Selesai', 'Persiapan']) {
      await ubahStatus(status);
      const pesan = 'hanya dapat dicatat saat pelayaran Berlayar.';
      for (final aksi in [
        () => layanan.catatTangkapan(tangkap(tongkol, 1)),
        () => layanan.ubahTangkapan(idTangkapan, tangkap(tongkol, 500)),
        () => layanan.hapusTangkapan(idTangkapan),
      ]) {
        await pastikanDitolak(aksi, 'Tangkapan $pesan');
      }
      for (final aksi in [
        () =>
            layanan.catatPenjualan(jual(tongkol, 1), tanggalDikonfirmasi: true),
        () => layanan.ubahPenjualan(
          idPenjualan,
          jual(tongkol, 1),
          tanggalDikonfirmasi: true,
        ),
        () => layanan.hapusPenjualan(idPenjualan),
      ]) {
        await pastikanDitolak(aksi, 'Penjualan $pesan');
      }
      final isi = await layanan.muat();
      expect(isi.waktuBerangkat, isNull);
      expect([...isi.tangkapan, ...isi.penjualan], isEmpty);
    }
  });

  test('D02: tanggal di luar pelayaran perlu konfirmasi', () async {
    await catatTangkapan(400);
    const pesan =
        'Tanggal di luar rentang pelayaran. Konfirmasi bila sudah benar.';
    final besok = DateTime.now().add(const Duration(days: 1));
    final sebelum = berangkat.subtract(const Duration(days: 1));
    for (final tanggal in [besok, sebelum]) {
      final isian = jual(tongkol, 10, tanggal: tanggal);
      await pastikanDitolak(
        () => layanan.catatPenjualan(isian, tanggalDikonfirmasi: false),
        pesan,
      );
      await layanan.catatPenjualan(isian, tanggalDikonfirmasi: true);
    }
    // Hari berangkat masih termasuk, walau jamnya lebih awal.
    final hariBerangkat = DateTime(
      berangkat.year,
      berangkat.month,
      berangkat.day,
    );
    await layanan.catatPenjualan(
      jual(tongkol, 10, tanggal: hariBerangkat),
      tanggalDikonfirmasi: false,
    );
    expect(await stokKg(), 370);
  });

  test('lokasi kosong dan harga 0 ditolak', () async {
    await catatTangkapan(400);
    for (final (isian, pesan) in [
      (jual(tongkol, 1, lokasi: ' '), 'Lokasi wajib diisi.'),
      (jual(tongkol, 1, harga: 0), 'Jumlah atau harga tidak sah.'),
      (jual('tidak-ada', 1), tidakAda),
    ]) {
      await pastikanDitolak(
        () => layanan.catatPenjualan(isian, tanggalDikonfirmasi: false),
        pesan,
      );
    }
  });

  test('catatan kapal atau pelayaran lain tidak bisa diubah', () async {
    final idTangkapan = await catatTangkapan(400);
    final idPenjualan = await catatPenjualan(100);
    await tambahPelayaran('p2', 'k2');
    final lain = LayananHasilLokal(db, sesi(idKapal: 'k2'));

    // Kapal yang sama sudah berganti ke pelayaran p3.
    await (db.update(db.pelayaran)..where((t) => t.idLokal.equals('p1'))).write(
      const PelayaranCompanion(status: Value('Selesai')),
    );
    await tambahPelayaran('p3', 'k1');

    for (final satu in [lain, layanan]) {
      expect((await satu.muat()).tangkapan, isEmpty);
      for (final aksi in [
        () => satu.ubahTangkapan(idTangkapan, tangkap(tongkol, 500)),
        () => satu.hapusTangkapan(idTangkapan),
        () => satu.ubahPenjualan(
          idPenjualan,
          jual(tongkol, 1),
          tanggalDikonfirmasi: false,
        ),
        () => satu.hapusPenjualan(idPenjualan),
      ]) {
        await pastikanDitolak(aksi, tidakAda);
      }
    }
  });

  test('selain Nelayan yang punya kapal ditolak', () async {
    final id = await catatTangkapan(400);
    for (final s in [sesi(peran: Peran.pengelola), sesi(idKapal: null)]) {
      final lain = LayananHasilLokal(db, s);
      for (final aksi in [
        () => lain.muat(),
        () => lain.tambahJenis(nama: 'Cakalang'),
        () => lain.ubahJenis(tongkol, nama: 'Tuna'),
        () => lain.hapusJenis(tongkol),
        () => lain.catatTangkapan(tangkap(tongkol, 1)),
        () => lain.hapusTangkapan(id),
        () => lain.catatPenjualan(jual(tongkol, 1), tanggalDikonfirmasi: true),
      ]) {
        await pastikanDitolak(aksi, 'Hak akses tidak mencukupi.');
      }
    }
  });

  test('hapus penjualan mengembalikan stok dan mengantre hapus', () async {
    await catatTangkapan(400);
    final id = await catatPenjualan(300);
    await layanan.hapusPenjualan(id);

    expect(await stokKg(), 400);
    final hapus = (await db.ambilAntreanMenunggu()).last;
    expect(
      (hapus.entitas, hapus.operasi, hapus.idLokal, hapus.data),
      (EntitasSinkron.penjualan, OperasiSinkron.hapus, id, null),
    );
  });

  test('hapus tidak dikirim bila "buat"-nya ditolak server', () async {
    final id = await catatTangkapan(400);
    final buat = (await db.ambilAntreanMenunggu()).last;
    await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(buat.idOperasi)]);
    await layanan.hapusTangkapan(id);

    final sisa = await db.select(db.antreanSinkron).get();
    expect(sisa.where((o) => o.idLokal == id), isEmpty);
  });

  test(
    'tangkapan yang ditolak server lalu diubah langsung siap kirim',
    () async {
      final id = await catatTangkapan(400);
      final buat = (await db.ambilAntreanMenunggu()).last;
      await db.terapkanHasilSync([HasilSinkronOperasi.ditolak(buat.idOperasi)]);
      await layanan.ubahTangkapan(id, tangkap(tongkol, 250));

      expect(await db.ambilAntreanDitolak(sesi: sesi()), isEmpty);
      final siap = (await db.ambilAntreanSiapKirim()).where(
        (o) => o.idLokal == id,
      );
      expect(siap.map((o) => o.operasi), [
        OperasiSinkron.buat,
        OperasiSinkron.ubah,
      ]);
      // Server menganggap id_operasi lama sudah dijawab, jadi harus baru.
      expect(siap.first.idOperasi, isNot(buat.idOperasi));
      for (final operasi in siap) {
        expect(jsonDecode(operasi.data!), containsPair('berat_x100', 25000));
      }
    },
  );

  test('provider memakai database dan sesi yang sedang masuk', () async {
    final wadah = ProviderContainer(
      overrides: [
        databaseLokalProvider.overrideWithValue(db),
        sesiProvider.overrideWith(_SesiTes.new),
      ],
    );
    addTearDown(wadah.dispose);
    final isi = await wadah.read(isiHasilProvider.future);
    expect(isi.jenis, [
      (idLokal: tongkol, namaIkan: 'Tongkol', keterangan: null),
    ]);
    expect(isi.waktuBerangkat, berangkat.toUtc());
  });

  group('ubah dan hapus jenis ikan (SRS-F08, SYS-DATA-2)', () {
    test('ubah nama dan keterangan masuk antrean dan perbarui hasil', () async {
      await catatTangkapan(400);
      await layanan.ubahJenis(
        tongkol,
        nama: ' Tongkol Putih ',
        keterangan: ' Ukuran sedang ',
      );

      final isi = await layanan.muat();
      expect(isi.jenis, [
        (
          idLokal: tongkol,
          namaIkan: 'Tongkol Putih',
          keterangan: 'Ukuran sedang',
        ),
      ]);
      expect(isi.tangkapan.single.namaIkan, 'Tongkol Putih');
      expect(await stokKg(), 400);
      final ubah = (await db.ambilAntreanMenunggu()).last;
      expect(
        (ubah.entitas, ubah.operasi, ubah.idLokal),
        (EntitasSinkron.jenisIkan, OperasiSinkron.ubah, tongkol),
      );
      expect(jsonDecode(ubah.data!), {
        'nama_ikan': 'Tongkol Putih',
        'keterangan': 'Ukuran sedang',
      });
    });

    test('ubah ke nama duplikat ditolak tanpa beda huruf besar', () async {
      final cakalang = await layanan.tambahJenis(nama: 'Cakalang');
      await pastikanDitolak(
        () => layanan.ubahJenis(cakalang, nama: 'TONGKOL'),
        'Jenis ikan sudah ada.',
      );
      // Nama sendiri tetap boleh saat memperbarui keterangan atau kapitalisasi.
      await layanan.ubahJenis(cakalang, nama: 'cakalang', keterangan: 'Segar');
      expect((await layanan.muat()).jenis.first.keterangan, 'Segar');
    });

    test(
      'hapus yang belum dipakai masuk antrean dan hilang dari pilihan',
      () async {
        final cakalang = await layanan.tambahJenis(nama: 'Cakalang');
        await layanan.hapusJenis(cakalang);

        expect((await layanan.muat()).jenis.map((j) => j.idLokal), [tongkol]);
        final hapus = (await db.ambilAntreanMenunggu()).last;
        expect(
          (hapus.entitas, hapus.operasi, hapus.idLokal, hapus.data),
          (EntitasSinkron.jenisIkan, OperasiSinkron.hapus, cakalang, null),
        );
      },
    );

    test(
      'hapus yang dipakai ditolak; catatan terhapus tidak dihitung',
      () async {
        final idTangkapan = await catatTangkapan(400);
        final idPenjualan = await catatPenjualan(200);
        const pesan = 'Tongkol sudah dipakai dan tidak bisa dihapus.';

        await pastikanDitolak(() => layanan.hapusJenis(tongkol), pesan);

        await layanan.hapusPenjualan(idPenjualan);
        // Masih dipakai tangkapan aktif.
        await pastikanDitolak(() => layanan.hapusJenis(tongkol), pesan);

        await layanan.hapusTangkapan(idTangkapan);
        await layanan.hapusJenis(tongkol);
        expect((await layanan.muat()).jenis, isEmpty);
      },
    );
  });

  group('isi lama tidak tertinggal di antrean', () {
    Future<List<ItemAntreanSinkron>> belumTerkirim(String id) =>
        (db.select(db.antreanSinkron)
              ..where(
                (t) =>
                    t.idLokal.equals(id) &
                    t.status.equalsValue(StatusSinkron.diterima).not(),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.nomorUrut)]))
            .get();
    List<Object?> isi(List<ItemAntreanSinkron> antrean, String kolom) => [
      for (final o in antrean) (jsonDecode(o.data!) as Map)[kolom],
    ];
    Future<void> tolak(String idOperasi, String kode) => db.terapkanHasilSync([
      HasilSinkronOperasi.ditolak(idOperasi, kodePenolakan: kode),
    ]);

    // "Ubah" yang kedua bisa belum dijawab server, atau ikut ditolak.
    for (final kodeUbah in [null, 'INDUK_DITOLAK']) {
      test('penjualan ditolak dua kali, "ubah" lama: $kodeUbah', () async {
        await catatTangkapan(1000);
        final id = await catatPenjualan(900);
        await tolak((await belumTerkirim(id)).single.idOperasi, 'STOK');

        Future<void> ubah(int kg) => layanan.ubahPenjualan(
          id,
          jual(tongkol, kg),
          tanggalDikonfirmasi: false,
        );
        await ubah(800);
        final sebelum = await belumTerkirim(id);
        await tolak(sebelum.first.idOperasi, 'STOK');
        if (kodeUbah != null) await tolak(sebelum.last.idOperasi, kodeUbah);
        await ubah(500);

        final sesudah = await belumTerkirim(id);
        expect(isi(sesudah, 'jumlah_x100'), [50000, 50000, 50000]);
        expect(sesudah.map((o) => o.operasi.nilai), ['buat', 'ubah', 'ubah']);
        // Isi berubah berarti `id_operasi` juga berubah.
        final idLama = sebelum.map((o) => o.idOperasi);
        expect(sesudah.where((o) => idLama.contains(o.idOperasi)), isEmpty);
        final siapKirim = await db.ambilAntreanSiapKirim();
        expect(siapKirim.where((o) => o.idLokal == id), sesudah);
      });
    }

    test(
      'turunan yang diubah tetap tertahan, lalu terkirim isi baru',
      () async {
        final id = await catatTangkapan(1000);
        final lama = (await belumTerkirim(id)).single.idOperasi;
        await tolak(lama, 'INDUK_DITOLAK');

        await layanan.ubahTangkapan(id, tangkap(tongkol, 700));
        expect(isi(await belumTerkirim(id), 'berat_x100'), [70000, 70000]);
        final tertahan = await db.ambilAntreanSiapKirim();
        expect(tertahan.where((o) => o.idLokal == id), isEmpty);

        await db.antreUlangTurunanTertahan();
        final siapKirim = await db.ambilAntreanSiapKirim();
        expect(siapKirim.where((o) => o.idLokal == id), hasLength(2));
        expect(siapKirim.map((o) => o.idOperasi), isNot(contains(lama)));
      },
    );
  });
}
