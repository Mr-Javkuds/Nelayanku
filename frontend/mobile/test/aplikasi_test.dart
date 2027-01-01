import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/koneksi_provider.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/akun/halaman_masuk.dart';
import 'package:nelayanku/fitur/beranda_pengelola/halaman_beranda_pengelola.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart';
import 'package:nelayanku/fitur/kapal/layanan_kapal_tiruan.dart';
import 'package:nelayanku/fitur/nelayan/halaman_nelayan.dart';
import 'package:nelayanku/fitur/pantauan/layanan_pantauan_tiruan.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:nelayanku/fitur/pengelola/halaman_pengelola.dart';
import 'package:ui_kit/ui_kit.dart';

class _SesiAplikasi extends SesiNotifier {
  @override
  Sesi? build() => null;

  void atur(Peran? peran) {
    state = peran == null
        ? null
        : Sesi(
            token: 'token',
            peran: peran,
            idPengguna: 'u-${peran.name}',
            namaLengkap: 'Budi Hartono',
            kedaluwarsa: DateTime.utc(2028),
          );
    ref.read(peranProvider.notifier).ubah(peran);
  }
}

void main() {
  /// Membuka aplikasi dengan [peran], lalu membuka [alamat] bila diisi.
  Future<ProviderContainer> buka(
    WidgetTester tester, {
    Peran? peran,
    String? alamat,
  }) async {
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiAplikasi.new),
        isiSinkronProvider.overrideWith(
          (_) => Stream.value((
            belumTerkirim: const {},
            perluDiperbaiki: const [],
            bisaDibuang: const {},
          )),
        ),
        cekKoneksiProvider.overrideWithValue(() async => true),
        layananKapalProvider.overrideWithValue(
          LayananKapalTiruan(jeda: Duration.zero),
        ),
        layananPantauanProvider.overrideWithValue(
          LayananPantauanTiruan(jeda: Duration.zero),
        ),
        layananPantauanUsulanProvider.overrideWithValue(
          LayananPantauanUsulanTiruan(jeda: Duration.zero),
        ),
      ],
    );
    addTearDown(wadah.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    (wadah.read(sesiProvider.notifier) as _SesiAplikasi).atur(peran);
    await tester.pumpAndSettle();
    // Tanpa animasi transisi tab, beri satu putaran lagi agar Future berantai
    // (daftar kapal lalu beranda pengelola) dengan jeda 0 selesai.
    await tester.pump();
    await tester.pumpAndSettle();
    if (alamat != null) {
      wadah.read(ruterProvider).go(alamat);
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pumpAndSettle();
    }
    return wadah;
  }

  String alamatSekarang(ProviderContainer wadah) =>
      wadah.read(ruterProvider).state.uri.path;

  testWidgets('belum masuk: aplikasi terbuka di halaman masuk', (tester) async {
    await buka(tester);

    expect(find.byType(HalamanMasuk), findsOneWidget);
    expect(find.byType(MenuBawah), findsNothing);
  });

  for (final alamat in ['/nelayan/beranda', '/pengelola/beranda']) {
    testWidgets('belum masuk: $alamat dialihkan ke halaman masuk', (
      tester,
    ) async {
      await buka(tester, alamat: alamat);

      expect(find.byType(HalamanMasuk), findsOneWidget);
    });
  }

  testWidgets('Nelayan masuk ke beranda Nelayan', (tester) async {
    final wadah = await buka(tester, peran: Peran.nelayan);

    expect(alamatSekarang(wadah), '/nelayan/beranda');
    expect(find.byType(HalamanNelayan), findsOneWidget);
  });

  testWidgets('Pengelola masuk ke beranda Pengelola', (tester) async {
    final wadah = await buka(tester, peran: Peran.pengelola);

    expect(alamatSekarang(wadah), '/pengelola/beranda');
    expect(find.byType(HalamanBerandaPengelola), findsOneWidget);
  });

  testWidgets('Nelayan membuka alamat Pengelola: kembali ke berandanya', (
    tester,
  ) async {
    final wadah = await buka(
      tester,
      peran: Peran.nelayan,
      alamat: '/pengelola/laporan',
    );

    expect(alamatSekarang(wadah), '/nelayan/beranda');
    expect(find.byType(HalamanPengelola), findsNothing);
  });

  testWidgets('Pengelola membuka alamat Nelayan: kembali ke berandanya', (
    tester,
  ) async {
    final wadah = await buka(
      tester,
      peran: Peran.pengelola,
      alamat: '/nelayan/tangkapan',
    );

    expect(alamatSekarang(wadah), '/pengelola/beranda');
    expect(find.byType(HalamanNelayan), findsNothing);
  });

  testWidgets('peran dikosongkan: kembali ke halaman masuk', (tester) async {
    final wadah = await buka(tester, peran: Peran.nelayan);

    wadah.read(peranProvider.notifier).ubah(null);
    await tester.pumpAndSettle();

    expect(find.byType(HalamanMasuk), findsOneWidget);
  });

  const judulTab = {
    Peran.nelayan: {
      'beranda': 'Beranda',
      'pelayaran': 'Pelayaran',
      'tangkapan': 'Tangkapan & Penjualan',
      'catatan': 'Catatan',
      'sinkron': 'Sinkron',
    },
    Peran.pengelola: {
      'beranda': 'KM Sinar Laut Jaya',
      'pelayaran': 'Pelayaran',
      'terlambat': 'Keterlambatan',
      'laporan': 'Laporan',
      'kapal': 'Kapal Saya',
    },
  };
  for (final MapEntry(key: peran, value: daftarTab) in judulTab.entries) {
    testWidgets('semua tab ${peran.name} terbuka dengan judulnya', (
      tester,
    ) async {
      final wadah = await buka(tester, peran: peran);

      for (final MapEntry(key: tab, value: judul) in daftarTab.entries) {
        wadah.read(ruterProvider).go('/${peran.name}/$tab');
        await tester.pumpAndSettle();

        expect(alamatSekarang(wadah), '/${peran.name}/$tab');
        expect(find.widgetWithText(BarAtas, judul), findsOneWidget);
      }
    });
  }

  const labelTab = {
    Peran.nelayan: ['Beranda', 'Pelayaran', 'Tangkapan', 'Catatan', 'Sinkron'],
    Peran.pengelola: ['Beranda', 'Pelayaran', 'Terlambat', 'Laporan', 'Kapal'],
  };
  for (final MapEntry(key: peran, value: daftarLabel) in labelTab.entries) {
    testWidgets('menekan tab ${peran.name} membuka halamannya', (tester) async {
      final wadah = await buka(tester, peran: peran);
      final alamatTab = judulTab[peran]!.keys.toList();
      final judul = judulTab[peran]!.values.toList();

      MenuBawah menu() => tester.widget(find.byType(MenuBawah));
      expect(menu().tujuan.map((t) => t.label), daftarLabel);
      expect(menu().aktif, 0);

      // Dari tab terakhir ke pertama, supaya Beranda juga benar-benar dibuka.
      for (var i = daftarLabel.length - 1; i >= 0; i--) {
        await tester.tap(
          find.descendant(
            of: find.byType(MenuBawah),
            matching: find.text(daftarLabel[i]),
          ),
        );
        await tester.pumpAndSettle();
        await tester.pump();
        await tester.pumpAndSettle();

        expect(alamatSekarang(wadah), '/${peran.name}/${alamatTab[i]}');
        expect(menu().aktif, i);
        expect(find.widgetWithText(BarAtas, judul[i]), findsOneWidget);
      }
    });
  }

  testWidgets('pindah tab menu bawah tidak memakai animasi geser', (
    tester,
  ) async {
    await buka(tester, peran: Peran.nelayan);

    for (final label in ['Pelayaran', 'Tangkapan', 'Catatan', 'Sinkron']) {
      await tester.tap(
        find.descendant(of: find.byType(MenuBawah), matching: find.text(label)),
      );
      await tester.pump();

      final halaman = ModalRoute.of(
        tester.element(find.byType(MenuBawah)),
      )?.settings;
      expect(halaman, isA<NoTransitionPage<void>>());
    }
  });

  for (final peran in [null, ...Peran.values]) {
    testWidgets('alamat tidak dikenal (peran: ${peran?.name}) tidak crash', (
      tester,
    ) async {
      await buka(tester, peran: peran, alamat: '/rute-tidak-dikenal');

      expect(tester.takeException(), isNull);
      expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
    });
  }
}
