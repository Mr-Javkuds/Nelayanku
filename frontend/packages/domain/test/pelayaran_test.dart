import 'package:domain/domain.dart';
import 'package:test/test.dart';

const persiapan = StatusPelayaran.persiapan;
const berlayar = StatusPelayaran.berlayar;
const selesai = StatusPelayaran.selesai;
const dibatalkan = StatusPelayaran.dibatalkan;

final berangkat = DateTime(2026, 6, 3, 5, 10).toUtc();
final sekarang = DateTime(2026, 6, 10, 8, 30, 15).toUtc();

Penolakan? buka(DateTime estimasi, {bool aktif = false}) =>
    periksaBukaPelayaran(
      adaPelayaranAktif: aktif,
      rencanaBerangkat: DateTime(2027, 1, 5),
      estimasiPulang: estimasi,
    );

Penolakan? mulai(DateTime? waktu, int belumSiap, {int total = 1}) =>
    periksaUbahStatus(
      dari: persiapan,
      ke: berlayar,
      totalItem: total,
      itemBelumSiap: belumSiap,
      sekarang: sekarang,
      waktuBerangkat: waktu,
    );

Penolakan? tutup(DateTime? pulang) => periksaUbahStatus(
  dari: berlayar,
  ke: selesai,
  totalItem: 1,
  itemBelumSiap: 0,
  sekarang: sekarang,
  waktuBerangkat: berangkat,
  waktuPulang: pulang,
);

void main() {
  test('teks status sama dengan kontrak', () {
    expect(StatusPelayaran.values.map((s) => s.teks), [
      'Persiapan',
      'Berlayar',
      'Selesai',
      'Dibatalkan',
    ]);
  });

  test('buka ditolak saat masih ada pelayaran aktif (D01)', () {
    final hasil = buka(DateTime(2027, 6, 30), aktif: true);
    expect(hasil?.kode, 'PELAYARAN_AKTIF_ADA');
  });

  test('estimasi pulang tidak boleh sebelum rencana berangkat', () {
    // 5 Jan 2027 pukul 00.00 di Jakarta.
    final awalHari = DateTime.utc(2027, 1, 4, 17);
    expect(buka(awalHari), isNull);
    expect(
      buka(awalHari.subtract(const Duration(seconds: 1)))?.kode,
      'ISIAN_TIDAK_SAH',
    );
    // Tanpa batas atas (D08).
    expect(buka(DateTime(2028, 3, 1)), isNull);
  });

  test('hanya tiga perpindahan status yang sah', () {
    final sah = <String>[];
    for (final dari in StatusPelayaran.values) {
      for (final ke in StatusPelayaran.values) {
        final hasil = periksaUbahStatus(
          dari: dari,
          ke: ke,
          totalItem: 1,
          itemBelumSiap: 0,
          sekarang: sekarang,
          alasan: 'cuaca buruk',
          waktuBerangkat: berangkat,
          waktuPulang: berangkat,
        );
        if (hasil == null) {
          sah.add('${dari.teks}>${ke.teks}');
        } else {
          expect(hasil.kode, 'TRANSISI_TIDAK_SAH');
        }
      }
    }
    expect(sah, [
      'Persiapan>Berlayar',
      'Persiapan>Dibatalkan',
      'Berlayar>Selesai',
    ]);
  });

  test('batal wajib beralasan, spasi saja dianggap kosong', () {
    for (final alasan in [null, '', '   ']) {
      final hasil = periksaUbahStatus(
        dari: persiapan,
        ke: dibatalkan,
        totalItem: 3,
        itemBelumSiap: 3,
        sekarang: sekarang,
        alasan: alasan,
      );
      expect(hasil?.pesan, 'Alasan pembatalan wajib diisi.');
    }
  });

  test('berlayar wajib ada waktu dan checklist siap (D04)', () {
    expect(mulai(null, 0)?.pesan, 'Waktu berangkat wajib diisi.');
    final hasil = mulai(berangkat, 3);
    expect(hasil?.kode, 'CHECKLIST_BELUM_SIAP');
    expect(
      hasil?.pesan,
      '3 item belum siap. Tandai siap atau kecualikan dengan alasan.',
    );
    expect(mulai(berangkat, 0), isNull);
  });

  test('berlayar ditolak bila checklist kosong, 1 item siap diterima', () {
    final kosong = mulai(berangkat, 0, total: 0);
    expect(kosong?.kode, 'CHECKLIST_BELUM_SIAP');
    expect(kosong?.pesan, 'Checklist masih kosong. Tambahkan minimal 1 item.');
    expect(mulai(berangkat, 0), isNull);
  });

  test('tutup wajib ada waktu pulang aktual', () {
    expect(tutup(null)?.pesan, 'Waktu pulang aktual wajib diisi.');
  });

  test('waktu pulang tidak boleh sebelum berangkat (D02)', () {
    expect(tutup(berangkat), isNull);
    expect(
      tutup(berangkat.subtract(const Duration(seconds: 1)))?.pesan,
      'Waktu tidak boleh lebih awal dari 3 Jun 2026, 05.10.',
    );
  });

  test('waktu berangkat tidak boleh lebih dari menit sekarang (D02)', () {
    expect(mulai(DateTime(2026, 6, 10, 8, 30, 59), 0), isNull);
    final hasil = mulai(DateTime(2026, 6, 10, 8, 31), 0);
    expect(hasil?.kode, 'ISIAN_TIDAK_SAH');
    expect(hasil?.pesan, 'Waktu tidak boleh lebih dari waktu sekarang.');
  });

  test('waktu pulang tidak boleh lebih dari menit sekarang (D02)', () {
    expect(tutup(DateTime(2026, 6, 10, 8, 30, 59)), isNull);
    final hasil = tutup(DateTime(2026, 6, 10, 8, 31));
    expect(hasil?.kode, 'ISIAN_TIDAK_SAH');
    expect(hasil?.pesan, 'Waktu tidak boleh lebih dari waktu sekarang.');
  });

  test('waktu pulang dibandingkan sampai menit, bukan detik', () {
    final hasil = periksaUbahStatus(
      dari: berlayar,
      ke: selesai,
      totalItem: 1,
      itemBelumSiap: 0,
      sekarang: sekarang,
      waktuBerangkat: DateTime(2026, 6, 3, 5, 10, 45),
      waktuPulang: DateTime(2026, 6, 3, 5, 10),
    );
    expect(hasil, isNull);
  });
}
