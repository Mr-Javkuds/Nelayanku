import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/data/sesi.dart';

void main() {
  const penyimpanan = PenyimpananSesi();

  setUp(() => FlutterSecureStorage.setMockInitialValues(<String, String>{}));

  test('simpan lalu baca menghasilkan isi yang sama', () async {
    for (final (peran, idKapal) in [
      (Peran.nelayan, 'kpl-1'),
      (Peran.pengelola, null),
    ]) {
      final sesi = Sesi(
        token: 'token-rahasia-123',
        peran: peran,
        idPengguna: 'usr-1',
        namaLengkap: 'Sutrisno',
        idKapal: idKapal,
        kedaluwarsa: DateTime.utc(2027, 1, 30, 9),
      );
      await penyimpanan.simpan(sesi);
      final s = (await penyimpanan.baca())!;
      expect(
        [s.token, s.peran, s.idPengguna, s.namaLengkap, s.idKapal],
        ['token-rahasia-123', peran, 'usr-1', 'Sutrisno', idKapal],
      );
      expect(s.kedaluwarsa, sesi.kedaluwarsa);
      expect(s.kedaluwarsa.isUtc, isTrue);
      expect(sesi.toString(), isNot(contains(sesi.token)));
    }

    await penyimpanan.hapus();
    expect(await penyimpanan.baca(), isNull);
  });

  test('isi rusak dibaca null lalu dihapus', () async {
    const mentah = FlutterSecureStorage();
    await penyimpanan.simpan(
      Sesi(
        token: 't',
        peran: Peran.pengelola,
        idPengguna: 'u',
        namaLengkap: 'n',
        kedaluwarsa: DateTime.utc(2027, 1, 30),
      ),
    );
    final sah = (await mentah.read(key: PenyimpananSesi.kunciSesi))!;
    final peranAsing = sah.replaceFirst(
      RegExp('pengelola', caseSensitive: false),
      'admin',
    );
    expect(peranAsing, isNot(sah));

    for (final rusak in ['bukan-json', '{"token":"t"}', peranAsing]) {
      FlutterSecureStorage.setMockInitialValues({
        PenyimpananSesi.kunciSesi: rusak,
      });
      expect(await penyimpanan.baca(), isNull);
      expect(await mentah.read(key: PenyimpananSesi.kunciSesi), isNull);
    }
  });

  test('gagal baca mengembalikan null tanpa menghapus sesi', () async {
    final tiruan = _PenyimpananGagalBaca();
    expect(await PenyimpananSesi(tiruan).baca(), isNull);
    expect(tiruan.terhapus, isFalse);
    expect(tiruan.opsiAndroidBaca?.toMap()['resetOnError'], 'false');
  });
}

class _PenyimpananGagalBaca extends FlutterSecureStorage {
  bool terhapus = false;
  AndroidOptions? opsiAndroidBaca;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) {
    opsiAndroidBaca = aOptions;
    return Future.error(Exception('gagal baca'));
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    terhapus = true;
  }
}
