import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/koneksi_provider.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:nelayanku/fitur/tentang/halaman_tentang.dart';

import '../fitur/kapal/bantuan_kapal.dart' show LayananKapalPalsu;
import '../fitur/pantauan/bantuan_pantauan.dart'
    show LayananPantauanPalsu, LayananUsulanPalsu, sekarang;
import '../fitur/pelayaran/bantuan_pelayaran.dart';

class _SesiPengelola extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 'tkn',
    peran: Peran.pengelola,
    idPengguna: 'pgl-1',
    namaLengkap: 'Budi Hartono',
    kedaluwarsa: DateTime.utc(2028),
  );
}

void main() {
  testWidgets('Nelayan buka Tentang dari menu lalu kembali', (tester) async {
    final wadah = buatWadah();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tentang'));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanTentang), findsOneWidget);
    expect(wadah.read(ruterProvider).state.uri.path, '/nelayan/tentang');

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanTentang), findsNothing);
    expect(wadah.read(ruterProvider).state.uri.path, '/nelayan/beranda');
    await tutupLayar(tester, wadah);
  });

  testWidgets('Pengelola buka Tentang dari menu lalu kembali', (tester) async {
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiPengelola.new),
        cekKoneksiProvider.overrideWithValue(() async => true),
        layananKapalProvider.overrideWithValue(LayananKapalPalsu()),
        layananPantauanProvider.overrideWithValue(LayananPantauanPalsu()),
        layananPantauanUsulanProvider.overrideWithValue(LayananUsulanPalsu()),
        sekarangProvider.overrideWithValue(() => sekarang),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.pengelola);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tentang'));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanTentang), findsOneWidget);
    expect(wadah.read(ruterProvider).state.uri.path, '/pengelola/tentang');

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(HalamanTentang), findsNothing);
    expect(wadah.read(ruterProvider).state.uri.path, '/pengelola/beranda');
    await tutupLayar(tester, wadah);
  });

  test('rute Tentang sesuai peran dan ditolak tanpa sesi', () {
    expect(alihkan(Peran.pengelola, '/nelayan/tentang'), '/pengelola/beranda');
    expect(alihkan(Peran.nelayan, '/pengelola/tentang'), '/nelayan/beranda');
    expect(alihkan(null, '/nelayan/tentang'), ruteMasuk);
    expect(alihkan(null, '/pengelola/tentang'), ruteMasuk);
  });
}
