import 'package:api_client/api_client.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/klien_login_dummy.dart';

void main() {
  const klien = KlienLoginDummy();
  const token = '${awalanTokenDummy}dummy-pengelola';

  test('ubahAkunSaya mengembalikan nama yang dirapikan', () async {
    final hasil = await klien.ubahAkunSaya(
      namaLengkap: '  Budi Baru  ',
      token: token,
    );
    expect(hasil.namaLengkap, 'Budi Baru');
    expect(hasil.namaPengguna, 'pengelola.dummy');
    expect(hasil.peran, api.Peran.pengelola);
    expect(hasil.kapal, isNull);
  });

  test('ubahAkunSaya menjaga kapal tertaut untuk nelayan', () async {
    final hasil = await klien.ubahAkunSaya(
      namaLengkap: 'Sutrisno Baru',
      token: '${awalanTokenDummy}dummy-nelayan',
    );
    expect(hasil.kapal?.idKapal, 'dummy-kapal');
    expect(hasil.kapal?.namaKapal, 'Kapal Dummy');
  });

  test(
    'ubahAkunSaya menolak nama kosong dan lebih dari 100 karakter',
    () async {
      await expectLater(
        klien.ubahAkunSaya(namaLengkap: '   ', token: token),
        throwsA(
          isA<api.GalatServer>()
              .having((e) => e.status, 'status', 422)
              .having(
                (e) => e.kolom['nama_lengkap'],
                'kolom',
                'Nama lengkap wajib diisi.',
              ),
        ),
      );
      await expectLater(
        klien.ubahAkunSaya(namaLengkap: 'a' * 101, token: token),
        throwsA(
          isA<api.GalatServer>()
              .having((e) => e.status, 'status', 422)
              .having(
                (e) => e.kolom['nama_lengkap'],
                'kolom',
                'Nama lengkap maksimal 100 karakter.',
              ),
        ),
      );
    },
  );

  test('ubahAkunSaya dan gantiSandi menolak token tidak valid', () async {
    await expectLater(
      klien.ubahAkunSaya(namaLengkap: 'Baru', token: 'asing'),
      throwsA(
        isA<api.GalatServer>()
            .having((e) => e.status, 'status', 401)
            .having((e) => e.kode, 'kode', 'SESI_HABIS'),
      ),
    );
    await expectLater(
      klien.gantiSandi(
        sandiLama: 'Dummy12345',
        sandiBaru: 'Baru12345',
        token: 'asing',
      ),
      throwsA(
        isA<api.GalatServer>()
            .having((e) => e.status, 'status', 401)
            .having((e) => e.kode, 'kode', 'SESI_HABIS'),
      ),
    );
  });

  test('gantiSandi menerima sandi lama benar dan baru valid', () async {
    await expectLater(
      klien.gantiSandi(
        sandiLama: 'Dummy12345',
        sandiBaru: 'Baru12345',
        token: token,
      ),
      completes,
    );
  });

  test('gantiSandi menolak sandi lama salah', () async {
    await expectLater(
      klien.gantiSandi(
        sandiLama: 'Salah123',
        sandiBaru: 'Baru12345',
        token: token,
      ),
      throwsA(
        isA<api.GalatServer>()
            .having((e) => e.status, 'status', 422)
            .having((e) => e.kode, 'kode', 'SANDI_LAMA_SALAH')
            .having(
              (e) => e.kolom['sandi_lama'],
              'kolom',
              'Kata sandi lama salah.',
            ),
      ),
    );
  });

  test('gantiSandi menolak sandi baru pendek dan lebih dari 72 byte', () async {
    await expectLater(
      klien.gantiSandi(
        sandiLama: 'Dummy12345',
        sandiBaru: '1234567',
        token: token,
      ),
      throwsA(
        isA<api.GalatServer>()
            .having((e) => e.status, 'status', 422)
            .having(
              (e) => e.kolom['sandi_baru'],
              'kolom',
              'Kata sandi minimal 8 karakter.',
            ),
      ),
    );
    await expectLater(
      klien.gantiSandi(
        sandiLama: 'Dummy12345',
        sandiBaru: 'a' * 73,
        token: token,
      ),
      throwsA(
        isA<api.GalatServer>()
            .having((e) => e.status, 'status', 422)
            .having(
              (e) => e.kolom['sandi_baru'],
              'kolom',
              'Kata sandi maksimal 72 byte.',
            ),
      ),
    );
  });
}
