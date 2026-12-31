import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/hasil/hasil.dart';
import 'package:nelayanku/fitur/hasil/lembar_jenis_ikan.dart';

import '../biaya/bantuan_biaya.dart' show kolom, tekan;
import 'layanan_hasil_tiruan.dart';

void main() {
  testWidgets('nama kosong atau kembar ditolak, lembar tetap terbuka', (
    tester,
  ) async {
    final layanan = LayananHasilTiruan();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [layananHasilProvider.overrideWithValue(layanan)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => tampilkanJenisIkanBaru(context),
              child: const Text('buka'),
            ),
          ),
        ),
      ),
    );
    await tekan(tester, find.text('buka'));
    final tambah = find.text('Tambah jenis ikan');

    await tester.enterText(kolom('Nama ikan'), '  ');
    await tekan(tester, tambah);
    expect(
      find.text('Nama jenis ikan wajib diisi (maks. 80 karakter).'),
      findsOneWidget,
    );

    // Tongkol sudah ada di isi contoh, huruf besarnya tidak dibedakan.
    await tester.enterText(kolom('Nama ikan'), 'tongkol');
    await tekan(tester, tambah);
    expect(find.text('Jenis ikan sudah ada.'), findsOneWidget);
    expect(tambah, findsOneWidget);
    expect((await layanan.muat()).jenis, hasLength(2));
  });
}
