import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/koneksi_provider.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/beranda_pengelola/halaman_beranda_pengelola.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../fitur/kapal/bantuan_kapal.dart' show LayananKapalPalsu;
import '../fitur/pantauan/bantuan_pantauan.dart'
    show LayananPantauanPalsu, LayananUsulanPalsu, sekarang;

class _SesiPengelola extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 'token',
    peran: Peran.pengelola,
    idPengguna: 'pgl-1',
    namaLengkap: 'Budi Hartono',
    kedaluwarsa: DateTime.utc(2028),
  );
}

void main() {
  Future<ProviderContainer> buka(
    WidgetTester tester, {
    LayananKapalPalsu? kapal,
    Future<bool> Function()? cekKoneksi,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiPengelola.new),
        cekKoneksiProvider.overrideWithValue(cekKoneksi ?? () async => true),
        layananKapalProvider.overrideWithValue(kapal ?? LayananKapalPalsu()),
        layananPantauanProvider.overrideWithValue(LayananPantauanPalsu()),
        layananPantauanUsulanProvider.overrideWithValue(LayananUsulanPalsu()),
        sekarangProvider.overrideWithValue(() => sekarang),
      ],
    );
    addTearDown(wadah.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.pengelola);
    await tester.pumpAndSettle();
    return wadah;
  }

  String alamat(ProviderContainer wadah) =>
      wadah.read(ruterProvider).state.uri.path;

  testWidgets('rute beranda pengelola dan isi profil kapal', (tester) async {
    final wadah = await buka(tester, kapal: LayananKapalPalsu(kapal: []));
    expect(alamat(wadah), '/pengelola/beranda');
    expect(find.byType(HalamanBerandaPengelola), findsOneWidget);
    expect(find.byType(BannerBatasFungsi), findsOneWidget);

    await tester.tap(find.text('Isi profil kapal'));
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/pengelola/kapal/tambah');
  });

  testWidgets('menu Akun saya tampilkan profil sesi lalu kembali', (
    tester,
  ) async {
    final wadah = await buka(tester);
    await tester.tap(find.byIcon(Ikon.moreVert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Akun saya'));
    await tester.pumpAndSettle();

    expect(alamat(wadah), '/pengelola/akun');
    expect(find.widgetWithText(BarAtas, 'Akun saya'), findsOneWidget);
    expect(find.text('Budi Hartono'), findsOneWidget);
    expect(find.text('Pengelola'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/pengelola/beranda');

    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    await tester.pumpAndSettle();
    wadah.read(ruterProvider).go('/pengelola/akun');
    await tester.pumpAndSettle();
    expect(alamat(wadah), '/nelayan/beranda');
  });

  testWidgets('adaKoneksiProvider tampilkan banner offline saat server mati', (
    tester,
  ) async {
    final wadah = await buka(tester, cekKoneksi: () async => false);
    expect(wadah.read(adaKoneksiProvider), isFalse);
    expect(
      find.text('Tidak ada koneksi. Menampilkan data terakhir yang tersimpan.'),
      findsOneWidget,
    );
  });

  test(
    'pilihPemeriksaKoneksi dan galat cek server pada adaKoneksiProvider',
    () async {
      var dipanggil = 0;
      Future<bool> server() async {
        dipanggil++;
        return false;
      }

      expect(await pilihPemeriksaKoneksi('dev', true, '', server)(), isTrue);
      expect(dipanggil, 0);
      expect(await pilihPemeriksaKoneksi('prod', true, '', server)(), isFalse);
      expect(await pilihPemeriksaKoneksi('dev', false, '', server)(), isFalse);
      expect(
        await pilihPemeriksaKoneksi(
          'dev',
          true,
          'https://api.example',
          server,
        )(),
        isFalse,
      );
      expect(dipanggil, 3);

      final wadah = ProviderContainer(
        overrides: [
          cekKoneksiProvider.overrideWithValue(
            () async => throw StateError('x'),
          ),
        ],
      );
      addTearDown(wadah.dispose);
      await expectLater(
        wadah.read(statusKoneksiProvider.future),
        throwsStateError,
      );
      expect(wadah.read(adaKoneksiProvider), isFalse);
    },
  );
}
