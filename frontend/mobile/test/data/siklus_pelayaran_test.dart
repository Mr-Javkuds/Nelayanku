import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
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
  final waktuUbah = DateTime.utc(2027, 6, 30, 6, 0, 12, 345);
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

  Future<Penolakan?> buka({
    DateTime? rencana,
    DateTime? estimasi,
    String? catatan,
  }) => db.bukaPelayaran(
    rencanaBerangkat: rencana ?? DateTime(2027, 1, 5),
    estimasiPulang: estimasi ?? DateTime.utc(2027, 6, 30, 5),
    waktuPerubahan: waktuUbah,
    sesi: sesi,
    catatan: catatan,
  );

  /// Mengubah pelayaran yang terakhir dibuka.
  Future<Penolakan?> ubah(
    StatusPelayaran ke, {
    DateTime? waktu,
    String? alasan,
  }) async {
    // Item bawaan ditandai siap; D04 diuji di layanan_checklist_lokal_test.
    await db
        .update(db.checklist)
        .write(const ChecklistCompanion(status: Value('Siap')));
    return db.ubahStatusPelayaran(
      idLokalPelayaran: (await db.select(db.pelayaran).get()).last.idLokal,
      statusBaru: ke,
      waktuPerubahan: waktuUbah,
      sesi: sesi,
      waktu: waktu,
      alasan: alasan,
    );
  }

  /// Antrean tanpa item checklist.
  Future<List<ItemAntreanSinkron>> antreanPelayaran() async => [
    for (final a in await db.ambilAntreanMenunggu())
      if (a.entitas == EntitasSinkron.pelayaran) a,
  ];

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
    expect(await buka(), isNull);
    await pastikanDitolak(
      () => buka(),
      'Masih ada pelayaran aktif. Tutup atau batalkan dulu.',
    );
  });

  test('buka dengan estimasi sebelum rencana berangkat ditolak', () async {
    await pastikanDitolak(
      () => buka(estimasi: DateTime.utc(2027, 1, 1)),
      'Estimasi pulang tidak boleh sebelum rencana berangkat.',
    );
  });

  test('uji 2 dan 6: batal setelah Berlayar ditolak', () async {
    await buka();
    await ubah(berlayar, waktu: berangkat);
    await pastikanDitolak(
      () => ubah(dibatalkan, alasan: 'Cuaca buruk'),
      'Perubahan status tidak diperbolehkan.',
    );
  });

  test('uji 3 dan 6: tutup tanpa waktu pulang atau terlalu awal', () async {
    await buka();
    await ubah(berlayar, waktu: berangkat);
    await pastikanDitolak(
      () => ubah(selesai),
      'Waktu pulang aktual wajib diisi.',
    );
    // Waktu berangkat pembandingnya dibaca dari database.
    final awal = berangkat.subtract(const Duration(minutes: 1));
    final hasil = await ubah(selesai, waktu: awal);
    expect(hasil?.pesan, startsWith('Waktu tidak boleh lebih awal dari'));
  });

  test('tutup dengan waktu pulang besok ditolak', () async {
    await buka();
    await ubah(berlayar, waktu: berangkat);
    // waktuUbah berperan sebagai waktu sekarang.
    final besok = waktuUbah.add(const Duration(days: 1));
    await pastikanDitolak(
      () => ubah(selesai, waktu: besok),
      'Waktu tidak boleh lebih dari waktu sekarang.',
    );
  });

  test('uji 4 dan 6: tutup ulang setelah Selesai ditolak', () async {
    await buka();
    await ubah(berlayar, waktu: berangkat);
    expect(await ubah(selesai, waktu: pulang), isNull);
    // Waktunya berbeda, supaya terlihat bila data lama tertimpa.
    final lain = pulang.add(const Duration(hours: 1));
    await pastikanDitolak(
      () => ubah(selesai, waktu: lain),
      'Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.',
    );
  });

  test('uji 5: siklus penuh mencatat riwayat dan antrean', () async {
    await buka(catatan: 'Bawa es');
    expect(await ubah(berlayar, waktu: berangkat), isNull);
    expect(await ubah(selesai, waktu: pulang), isNull);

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

    final antrean = await antreanPelayaran();
    final pelayaran = await db.select(db.pelayaran).getSingle();
    final id = {pelayaran.idLokal, ...antrean.map((a) => a.idOperasi)};
    expect(id, hasLength(4));
    expect(id, isNot(contains('')));
    expect(antrean.map((a) => a.idOperasi), riwayat.map((r) => r.idLokal));
    expect(antrean.map((a) => a.operasi), [
      OperasiSinkron.buat,
      OperasiSinkron.ubahStatus,
      OperasiSinkron.ubahStatus,
    ]);
    for (final a in antrean) {
      expect(
        (a.entitas, a.idLokal),
        (EntitasSinkron.pelayaran, pelayaran.idLokal),
      );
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
    await buka();
    await pastikanDitolak(
      () => ubah(dibatalkan, alasan: '  '),
      'Alasan pembatalan wajib diisi.',
    );
    expect(await ubah(dibatalkan, alasan: ' Cuaca buruk '), isNull);

    final p = await db.select(db.pelayaran).getSingle();
    expect((p.status, p.alasanBatal), ('Dibatalkan', 'Cuaca buruk'));
    final antrean = await antreanPelayaran();
    expect(jsonDecode(antrean.last.data!), {
      'status_baru': 'Dibatalkan',
      'alasan': 'Cuaca buruk',
    });
  });

  test('waktu berangkat dan pulang disimpan tanpa detik', () async {
    const detik = Duration(seconds: 45, milliseconds: 678);
    await buka();
    await ubah(berlayar, waktu: berangkat.add(detik));
    // Menit yang sama dengan berangkat tetap diterima.
    expect(await ubah(selesai, waktu: berangkat), isNull);

    final p = await db.select(db.pelayaran).getSingle();
    expect((p.waktuBerangkat, p.waktuPulangAktual), (berangkat, berangkat));
    final antrean = await antreanPelayaran();
    for (final a in antrean.skip(1)) {
      expect(jsonDecode(a.data!)['waktu'], '2027-01-05T22:10:00.000Z');
      expect(a.waktuPerubahan, waktuUbah);
    }
  });

  test('galat database membatalkan semua dan tidak memuat isian', () async {
    await db.customStatement(
      'CREATE TRIGGER gagal BEFORE INSERT ON antrean_sinkron '
      "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
    );
    final sebelum = await isiTabel();
    await expectLater(
      buka(catatan: 'rahasia'),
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

  test('pelayaran kapal lain tidak bisa diubah atau dibaca', () async {
    await buka();
    final id = (await db.select(db.pelayaran).getSingle()).idLokal;
    final sebelum = await isiTabel();
    final sesiLain = Sesi(
      token: 'token',
      peran: Peran.nelayan,
      idPengguna: 'pengguna-2',
      namaLengkap: 'Slamet',
      idKapal: 'kapal-2',
      kedaluwarsa: DateTime.utc(2028),
    );
    await expectLater(
      db.ubahStatusPelayaran(
        idLokalPelayaran: id,
        statusBaru: berlayar,
        waktu: berangkat,
        waktuPerubahan: waktuUbah,
        sesi: sesiLain,
      ),
      throwsA(isA<StateError>()),
    );
    final terbaca = db.pantauPelayaran(idLokal: id, idKapal: 'kapal-2');
    expect(await terbaca.first, isNull);
    expect(await isiTabel(), sebelum);
  });

  test('daftar: aktif di atas, lalu yang terbaru', () async {
    Future<void> bukaLaluBatal(DateTime rencana) async {
      await buka(rencana: rencana);
      await ubah(dibatalkan, alasan: 'Cuaca');
    }

    await bukaLaluBatal(DateTime(2027, 1, 1));
    await bukaLaluBatal(DateTime(2027, 3, 1));
    await buka(rencana: DateTime(2027, 2, 1));

    final daftar = await db.pantauDaftarPelayaran('kapal-1').first;
    expect(daftar.map((p) => p.tglRencanaBerangkat), [
      '2027-02-01',
      '2027-03-01',
      '2027-01-01',
    ]);
    expect(await db.pantauDaftarPelayaran('kapal-2').first, isEmpty);
  });

  test('pelayaran baru berisi 8 item Belum siap yang ikut diantre', () async {
    await buka();

    final item = await db.select(db.checklist).get();
    expect(item.map((i) => i.namaItem), [
      'Solar',
      'Es balok',
      'Beras',
      'Jaring',
      'Pelampung',
      'Radio',
      'Kotak P3K',
      'Filter oli',
    ]);
    expect(item.map((i) => i.status).toSet(), {'Belum siap'});
    final antrean = await db.ambilAntreanMenunggu();
    expect(antrean.map((a) => a.entitas), [
      EntitasSinkron.pelayaran,
      for (var i = 0; i < 8; i++) EntitasSinkron.checklist,
    ]);
    expect(antrean.skip(1).map((a) => a.idLokal), item.map((i) => i.idLokal));
    expect(jsonDecode(antrean[1].data!)['nama_item'], 'Solar');
  });

  test(
    'id riwayat ikut berganti saat induk dan turunan dikirim ulang',
    () async {
      await buka();
      await ubah(berlayar, waktu: berangkat);
      final lama = await antreanPelayaran();
      await db.terapkanHasilSync([
        HasilSinkronOperasi.ditolak(
          lama.first.idOperasi,
          kodePenolakan: 'PELAYARAN_AKTIF_ADA',
        ),
        HasilSinkronOperasi.ditolak(
          lama.last.idOperasi,
          kodePenolakan: 'INDUK_DITOLAK',
        ),
      ]);

      await db.perbaikiOperasiDitolak(
        idOperasiLama: lama.first.idOperasi,
        idOperasiBaru: 'buka-baru',
        waktuPerubahan: waktuUbah,
      );

      final baru = await antreanPelayaran();
      final riwayat = await db.select(db.riwayat).get();
      expect(baru.first.idOperasi, 'buka-baru');
      expect(baru.last.idOperasi, isNot(lama.last.idOperasi));
      expect(riwayat.map((r) => (r.idLokal, r.nilaiBaru)), [
        (baru.first.idOperasi, 'Persiapan'),
        (baru.last.idOperasi, 'Berlayar'),
      ]);
    },
  );

  test('pantau satu pelayaran ikut berubah beserta riwayatnya', () async {
    expect(
      await db.pantauPelayaran(idLokal: 'tidak-ada', idKapal: 'kapal-1').first,
      isNull,
    );
    await buka();
    final id = (await db.select(db.pelayaran).getSingle()).idLokal;
    final pantauan = expectLater(
      db.pantauPelayaran(idLokal: id, idKapal: 'kapal-1').map((d) {
        final riwayat = d!.riwayat.map((r) => r.nilaiBaru).join(', ');
        return '${d.pelayaran.status}: $riwayat';
      }),
      emitsInOrder(['Persiapan: Persiapan', 'Berlayar: Persiapan, Berlayar']),
    );
    await db.pantauPelayaran(idLokal: id, idKapal: 'kapal-1').first;
    await ubah(berlayar, waktu: berangkat);
    await pantauan;
  });
}
