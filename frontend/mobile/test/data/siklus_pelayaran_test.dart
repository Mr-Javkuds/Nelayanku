import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';

const berlayar = StatusPelayaran.berlayar;
const selesai = StatusPelayaran.selesai;
const dibatalkan = StatusPelayaran.dibatalkan;

void main() {
  late DatabaseLokal db;
  final waktuUbah = DateTime.utc(2027, 1, 5, 6, 0, 12, 345);
  final berangkat = DateTime.utc(2027, 1, 5, 22, 10);
  final pulang = DateTime.utc(2027, 6, 29, 3, 30);
  final sesi = Sesi(
    token: 'token',
    peran: Peran.nelayan,
    idPengguna: 'pengguna-1',
    namaLengkap: 'Sutrisno',
    idKapal: 'kapal-1',
    kedaluwarsa: DateTime.utc(2028),
  );

  Future<Penolakan?> buka(
    String id, {
    DateTime? rencana,
    DateTime? estimasi,
    String? catatan,
  }) => db.bukaPelayaran(
    idLokal: id,
    idOperasi: 'buka-$id',
    rencanaBerangkat: rencana ?? DateTime(2027, 1, 5),
    estimasiPulang: estimasi ?? DateTime.utc(2027, 6, 30, 5),
    waktuPerubahan: waktuUbah,
    sesi: sesi,
    catatan: catatan,
  );

  Future<Penolakan?> ubah(
    String id,
    StatusPelayaran ke, {
    DateTime? waktu,
    String? alasan,
    int belumSiap = 0,
  }) => db.ubahStatusPelayaran(
    idLokalPelayaran: id,
    idOperasi: '${ke.name}-$id',
    statusBaru: ke,
    itemBelumSiap: belumSiap,
    waktuPerubahan: waktuUbah,
    sesi: sesi,
    waktu: waktu,
    alasan: alasan,
  );

  /// Isi ketiga tabel, untuk memastikan penolakan tidak mengubah apa pun.
  Future<List<Object>> isiTabel() async => [
    ...await db.select(db.pelayaran).get(),
    ...await db.select(db.riwayat).get(),
    ...await db.select(db.antreanSinkron).get(),
  ];

  Future<void> pastikanDitolak(
    Future<Penolakan?> Function() aksi,
    String pesan,
  ) async {
    final sebelum = await isiTabel();
    expect((await aksi())?.pesan, pesan);
    expect(await isiTabel(), sebelum);
  }

  setUp(() => db = DatabaseLokal.memori());
  tearDown(() => db.close());

  test('uji 1 dan 6: buka saat ada pelayaran aktif ditolak', () async {
    expect(await buka('a'), isNull);
    await pastikanDitolak(
      () => buka('b'),
      'Masih ada pelayaran aktif. Tutup atau batalkan dulu.',
    );
  });

  test('buka dengan estimasi sebelum rencana berangkat ditolak', () async {
    await pastikanDitolak(
      () => buka('a', estimasi: DateTime.utc(2027, 1, 1)),
      'Estimasi pulang tidak boleh sebelum rencana berangkat.',
    );
  });

  test('uji 2 dan 6: batal setelah Berlayar ditolak', () async {
    await buka('a');
    await ubah('a', berlayar, waktu: berangkat);
    await pastikanDitolak(
      () => ubah('a', dibatalkan, alasan: 'Cuaca buruk'),
      'Perubahan status tidak diperbolehkan.',
    );
  });

  test('uji 3 dan 6: tutup tanpa waktu pulang atau terlalu awal', () async {
    await buka('a');
    await ubah('a', berlayar, waktu: berangkat);
    await pastikanDitolak(
      () => ubah('a', selesai),
      'Waktu pulang aktual wajib diisi.',
    );
    // Waktu berangkat pembandingnya dibaca dari database.
    final awal = berangkat.subtract(const Duration(minutes: 1));
    final hasil = await ubah('a', selesai, waktu: awal);
    expect(hasil?.pesan, startsWith('Waktu tidak boleh lebih awal dari'));
  });

  test('berlayar ditolak bila checklist belum siap (D04)', () async {
    await buka('a');
    await pastikanDitolak(
      () => ubah('a', berlayar, waktu: berangkat, belumSiap: 3),
      '3 item belum siap. Tandai siap atau kecualikan dengan alasan.',
    );
  });

  test('uji 5: siklus penuh mencatat riwayat dan antrean', () async {
    await buka('a', catatan: 'Bawa es');
    expect(await ubah('a', berlayar, waktu: berangkat), isNull);
    expect(await ubah('a', selesai, waktu: pulang), isNull);

    final riwayat = await db.select(db.riwayat).get();
    expect(riwayat.map((r) => (r.nilaiLama, r.nilaiBaru)), [
      (null, 'Persiapan'),
      ('Persiapan', 'Berlayar'),
      ('Berlayar', 'Selesai'),
    ]);
    for (final r in riwayat) {
      expect((r.namaPelaku, r.peranPelaku), ('Sutrisno', 'NELAYAN'));
      expect((r.waktuPerubahan, r.sumber), (waktuUbah, 'offline'));
    }

    final antrean = await db.ambilAntreanMenunggu();
    expect(antrean.map((a) => a.idOperasi), riwayat.map((r) => r.idLokal));
    expect(antrean.map((a) => a.operasi), [
      OperasiSinkron.buat,
      OperasiSinkron.ubahStatus,
      OperasiSinkron.ubahStatus,
    ]);
    for (final a in antrean) {
      expect((a.entitas, a.idLokal), (EntitasSinkron.pelayaran, 'a'));
      expect(a.waktuPerubahan, waktuUbah);
    }
    expect(antrean.map((a) => jsonDecode(a.data!)), [
      {
        'tgl_rencana_berangkat': '2027-01-05',
        'estimasi_pulang': '2027-06-30T05:00:00.000Z',
        'catatan': 'Bawa es',
      },
      {'status_baru': 'Berlayar', 'waktu': '2027-01-05T22:10:00.000Z'},
      {'status_baru': 'Selesai', 'waktu': '2027-06-29T03:30:00.000Z'},
    ]);
  });

  test('batal menyimpan alasan tanpa waktu di antrean', () async {
    await buka('a');
    await pastikanDitolak(
      () => ubah('a', dibatalkan, alasan: '  '),
      'Alasan pembatalan wajib diisi.',
    );
    expect(await ubah('a', dibatalkan, alasan: ' Cuaca buruk '), isNull);

    final p = await db.select(db.pelayaran).getSingle();
    expect((p.status, p.alasanBatal), ('Dibatalkan', 'Cuaca buruk'));
    final antrean = await db.ambilAntreanMenunggu();
    expect(jsonDecode(antrean.last.data!), {
      'status_baru': 'Dibatalkan',
      'alasan': 'Cuaca buruk',
    });
  });

  test('waktu berangkat dan pulang disimpan tanpa detik', () async {
    const detik = Duration(seconds: 45, milliseconds: 678);
    await buka('a');
    await ubah('a', berlayar, waktu: berangkat.add(detik));
    // Menit yang sama dengan berangkat tetap diterima.
    expect(await ubah('a', selesai, waktu: berangkat), isNull);

    final p = await db.select(db.pelayaran).getSingle();
    expect((p.waktuBerangkat, p.waktuPulangAktual), (berangkat, berangkat));
    final antrean = await db.ambilAntreanMenunggu();
    for (final a in antrean.skip(1)) {
      expect(jsonDecode(a.data!)['waktu'], '2027-01-05T22:10:00.000Z');
      expect(a.waktuPerubahan, waktuUbah);
    }
  });

  test('galat database membatalkan semua dan tidak memuat isian', () async {
    await db.tambahAntreanSinkron(
      idOperasi: 'buka-a',
      entitas: EntitasSinkron.biaya,
      operasi: OperasiSinkron.hapus,
      idLokal: 'biaya-1',
      waktuPerubahan: waktuUbah,
    );
    final sebelum = await isiTabel();
    await expectLater(
      buka('a', catatan: 'rahasia'),
      throwsA(
        isA<GalatDatabase>().having(
          (g) => '$g',
          'teks',
          'Terjadi gangguan. Coba lagi nanti.',
        ),
      ),
    );
    expect(await isiTabel(), sebelum);
  });

  test('daftar: aktif di atas, lalu yang terbaru', () async {
    Future<void> bukaLaluBatal(String id, DateTime rencana) async {
      await buka(id, rencana: rencana);
      await ubah(id, dibatalkan, alasan: 'Cuaca');
    }

    await bukaLaluBatal('lama', DateTime(2027, 1, 1));
    await bukaLaluBatal('baru', DateTime(2027, 3, 1));
    await buka('aktif', rencana: DateTime(2027, 2, 1));

    final daftar = await db.pantauDaftarPelayaran('kapal-1').first;
    expect(daftar.map((p) => p.idLokal), ['aktif', 'baru', 'lama']);
    expect(await db.pantauDaftarPelayaran('kapal-2').first, isEmpty);
  });

  test('pantau satu pelayaran ikut berubah beserta riwayatnya', () async {
    expect(await db.pantauPelayaran('a').first, isNull);
    await buka('a');
    final pantauan = expectLater(
      db.pantauPelayaran('a').map((d) {
        final riwayat = d!.riwayat.map((r) => r.nilaiBaru).join(', ');
        return '${d.pelayaran.status}: $riwayat';
      }),
      emitsInOrder(['Persiapan: Persiapan', 'Berlayar: Persiapan, Berlayar']),
    );
    await db.pantauPelayaran('a').first;
    await ubah('a', berlayar, waktu: berangkat);
    await pantauan;
  });
}
