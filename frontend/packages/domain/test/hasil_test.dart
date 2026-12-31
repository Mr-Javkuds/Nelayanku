import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('validasi penjualan dan total pembulatan rupiah', () {
    expect(
      periksaPenjualan(
        jumlahX100: 101,
        hargaPerKg: 101,
        stokX100: 200,
        jenis: 'Tongkol',
      ),
      isNull,
    );
    expect(hitungTotalPenjualan(jumlahX100: 150, hargaPerKg: 101), 152);
    expect(
      periksaPenjualan(
        jumlahX100: 0,
        hargaPerKg: 1,
        stokX100: 1,
        jenis: 'Ikan',
      )?.kode,
      'ISIAN_TIDAK_SAH',
    );
    expect(
      periksaPenjualan(
        jumlahX100: batasBeratKgX100 + 1,
        hargaPerKg: 1,
        stokX100: batasBeratKgX100 * 2,
        jenis: 'Ikan',
      )?.kode,
      'ISIAN_TIDAK_SAH',
    );
    expect(
      periksaPenjualan(
        jumlahX100: 1,
        hargaPerKg: batasHargaPerKg + 1,
        stokX100: 1,
        jenis: 'Ikan',
      )?.kode,
      'ISIAN_TIDAK_SAH',
    );
  });

  test('berat tangkapan dibatasi', () {
    expect(periksaBerat(0)?.kode, 'ISIAN_TIDAK_SAH');
    expect(periksaBerat(batasBeratKgX100 + 1)?.kode, 'ISIAN_TIDAK_SAH');
  });

  test('stok kurang memberi pesan kontrak', () {
    final e = periksaPenjualan(
      jumlahX100: 150,
      hargaPerKg: 10,
      stokX100: 100,
      jenis: 'Tongkol',
    );
    expect(
      (e?.kode, e?.pesan),
      ('STOK_TIDAK_CUKUP', 'Stok Tongkol tersedia 1 kg; jumlah dijual 1,5 kg.'),
    );
  });

  test('tangkapan tidak turun di bawah jumlah terjual', () {
    expect(
      periksaUbahTangkapan(
        totalTangkapanBaruX100: 99,
        sudahTerjualX100: 100,
        jenis: 'Tongkol',
      )?.kode,
      'TANGKAPAN_SUDAH_TERJUAL',
    );
    expect(
      periksaUbahTangkapan(
        totalTangkapanBaruX100: 100,
        sudahTerjualX100: 100,
        jenis: 'Tongkol',
      ),
      isNull,
    );
  });

  test('total tangkapan setelah ubah masih mencukupi yang terjual', () {
    expect(
      periksaUbahTangkapan(
        totalTangkapanBaruX100: 50000,
        sudahTerjualX100: 35000,
        jenis: 'Tongkol',
      ),
      isNull,
    );
  });

  test('tanggal di luar pelayaran perlu konfirmasi', () {
    final mulai = DateTime.utc(2027);
    final kini = DateTime.utc(2027, 1, 2);
    final e = periksaTanggalHasil(
      tanggal: mulai.subtract(const Duration(days: 1)),
      waktuBerangkat: mulai,
      sekarang: kini,
      dikonfirmasi: false,
    );
    expect(e?.kode, 'TANGGAL_PERLU_KONFIRMASI');
    expect(
      periksaTanggalHasil(
        tanggal: mulai.subtract(const Duration(days: 1)),
        waktuBerangkat: mulai,
        sekarang: kini,
        dikonfirmasi: true,
      ),
      isNull,
    );
  });

  test('tanggal hari berangkat tidak perlu konfirmasi', () {
    expect(
      periksaTanggalHasil(
        tanggal: DateTime(2027, 6, 3),
        waktuBerangkat: DateTime(2027, 6, 3, 5, 10),
        sekarang: DateTime(2027, 6, 4),
        dikonfirmasi: false,
      ),
      isNull,
    );
  });

  test('hari berangkat dari waktu UTC dibaca menurut waktu setempat', () {
    // Dua jam di hari yang sama: di zona selain UTC, salah satunya jatuh di
    // hari lain bila dibaca sebagai UTC.
    for (final jam in [0, 23]) {
      final berangkat = DateTime(2027, 6, 3, jam, 10).toUtc();
      Penolakan? periksa(int hari) => periksaTanggalHasil(
        tanggal: DateTime(2027, 6, hari),
        waktuBerangkat: berangkat,
        sekarang: DateTime(2027, 6, 10),
        dikonfirmasi: false,
      );
      expect(periksa(2)?.kode, 'TANGGAL_PERLU_KONFIRMASI');
      expect(periksa(3), isNull);
    }
  });

  test('nama ikan wajib, dibatasi, dan unik tanpa beda kapital', () {
    expect(periksaNamaJenisIkan(' ', [])?.kode, 'ISIAN_TIDAK_SAH');
    expect(
      periksaNamaJenisIkan(List.filled(81, 'x').join(), [])?.kode,
      'ISIAN_TIDAK_SAH',
    );
    expect(
      periksaNamaJenisIkan('tongkol', ['Tongkol'])?.kode,
      'NAMA_IKAN_DIPAKAI',
    );
    expect(
      periksaNamaJenisIkan('Tongkol ', ['Tongkol'])?.kode,
      'NAMA_IKAN_DIPAKAI',
    );
    expect(periksaNamaJenisIkan('Teri', ['Tongkol']), isNull);
  });
}
