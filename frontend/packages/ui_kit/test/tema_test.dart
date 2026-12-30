import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  test('jarak kelipatan 4 dan tombol cukup besar untuk ditekan', () {
    const semua = [
      Jarak.xs,
      Jarak.sm,
      Jarak.md,
      Jarak.lg,
      Jarak.xl,
      Jarak.xxl,
      Jarak.bagian,
      Jarak.tepiLayar,
    ];
    for (final jarak in semua) {
      expect(jarak % 4, 0);
    }
    expect(Sentuh.minimal, greaterThanOrEqualTo(48));
    expect(Sentuh.tombolUtama, 56);
  });

  testWidgets('tema memasang warna dan huruf ke layar', (tester) async {
    late ThemeData tema;
    late TextStyle teksBawaan;

    await tester.pumpWidget(
      MaterialApp(
        theme: temaTerang(),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              tema = Theme.of(context);
              teksBawaan = DefaultTextStyle.of(context).style;
              return const Text('Beranda');
            },
          ),
        ),
      ),
    );

    expect(tema.brightness, Brightness.light);
    expect(tema.scaffoldBackgroundColor, Warna.background);
    expect(tema.colorScheme.primary, Warna.primary);
    expect(tema.colorScheme.error, Warna.error);
    expect(tema.textTheme.titleLarge!.fontFamily, 'packages/ui_kit/Mulish');
    expect(tema.textTheme.bodyLarge!.fontSize, 16);
    expect(teksBawaan.fontFamily, 'packages/ui_kit/InstrumentSans');
    expect(teksBawaan.color, Warna.onSurface);
  });

  testWidgets('teks membesar bila huruf di HP dibesarkan', (tester) async {
    Future<double> tinggiTeks(double skala) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(skala)),
          child: MaterialApp(
            theme: temaTerang(),
            home: const Scaffold(body: Text('Beranda', style: Huruf.bodyMd)),
          ),
        ),
      );
      return tester.getSize(find.text('Beranda')).height;
    }

    final biasa = await tinggiTeks(1);
    final besar = await tinggiTeks(1.5);
    expect(besar, closeTo(biasa * 1.5, 1));
  });

  testWidgets('tetap terang walau HP memakai mode gelap', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    late ThemeData tema;

    await tester.pumpWidget(
      MaterialApp(
        theme: temaTerang(),
        home: Builder(
          builder: (context) {
            tema = Theme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(tema.scaffoldBackgroundColor, Warna.background);
  });
}
