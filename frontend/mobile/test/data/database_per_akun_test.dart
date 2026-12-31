import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';

class _SesiTes extends SesiNotifier {
  @override
  Sesi? build() => null;
  void atur(Sesi? sesi) => state = sesi;
}

Sesi _sesi(String id, [String token = 't']) => Sesi(
  token: token,
  peran: Peran.nelayan,
  idPengguna: id,
  namaLengkap: 'Sutrisno',
  kedaluwarsa: DateTime.utc(2027, 1, 30),
);

void main() {
  late Directory dir;
  late ProviderContainer wadah;
  File berkas(String id) =>
      File('${dir.path}/${namaBerkasDatabase(id)}.sqlite');
  void masuk(Sesi? s) =>
      (wadah.read(sesiProvider.notifier) as _SesiTes).atur(s);
  DatabaseLokal db() => wadah.read(databaseLokalProvider);
  Matcher ditolak<T>() => throwsA(
    isA<ProviderException>().having((e) => e.exception, 'galat', isA<T>()),
  );

  setUp(() {
    dir = Directory.systemTemp.createTempSync();
    wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiTes.new),
        pembukaDatabaseProvider.overrideWithValue(
          (id) => NativeDatabase(berkas(id)),
        ),
      ],
    );
  });
  tearDown(() async {
    wadah.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    dir.deleteSync(recursive: true);
  });

  test('data tiap akun terpisah dan tetap ada setelah keluar', () async {
    masuk(_sesi('akun-a'));
    final dbA = db();
    await dbA
        .into(dbA.jenisIkan)
        .insert(
          JenisIkanCompanion.insert(idLokal: 'ikn-1', namaIkan: 'Tongkol'),
        );
    await dbA.tambahAntreanSinkron(
      idOperasi: 'op-1',
      entitas: EntitasSinkron.jenisIkan,
      operasi: OperasiSinkron.buat,
      idLokal: 'ikn-1',
      waktuPerubahan: DateTime.utc(2027),
    );
    masuk(_sesi('akun-a', 'token-baru'));
    expect(db(), same(dbA));

    masuk(_sesi('akun-b'));
    expect(await db().select(db().jenisIkan).get(), isEmpty);
    expect(await db().ambilAntreanMenunggu(), isEmpty);
    expect(berkas('akun-a').existsSync(), isTrue);
    expect(berkas('akun-b').existsSync(), isTrue);

    masuk(null);
    expect(db, ditolak<StateError>());
    masuk(_sesi('akun-a'));
    expect(await db().select(db().jenisIkan).get(), hasLength(1));
    expect(await db().ambilAntreanMenunggu(), hasLength(1));
  });

  test('belum login ditolak', () {
    expect(db, ditolak<StateError>());
  });

  test('ID pengguna tidak sah ditolak', () {
    for (final id in ['../jahat', 'a/b', '']) {
      expect(() => namaBerkasDatabase(id), throwsArgumentError);
      masuk(_sesi(id));
      expect(db, ditolak<ArgumentError>());
    }
  });
}
