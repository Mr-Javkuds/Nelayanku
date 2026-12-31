import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/fitur/akun/halaman_masuk.dart';

void main() {
  testWidgets('kalender tampil dalam bahasa Indonesia', (tester) async {
    // Bahasa HP di tes adalah Inggris, jadi hasilnya bukan ikut bahasa HP.
    expect(tester.platformDispatcher.locale.languageCode, 'en');
    await tester.pumpWidget(const ProviderScope(child: Aplikasi()));
    await tester.pumpAndSettle();

    showDatePicker(
      context: tester.element(find.byType(HalamanMasuk)),
      initialDate: DateTime(2027, 8, 17),
      firstDate: DateTime(2027),
      lastDate: DateTime(2027, 12, 31),
    );
    await tester.pumpAndSettle();

    expect(find.text('Agustus 2027'), findsOneWidget);
    expect(find.text('Sel, 17 Agu'), findsOneWidget);
    expect(find.text('Pilih tanggal'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('August 2027'), findsNothing);
  });
}
