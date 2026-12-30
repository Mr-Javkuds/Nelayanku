import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/rute.dart';

void main() {
  testWidgets('aplikasi terbuka di rute awal dan menampilkan halaman awal', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: Aplikasi()));

    expect(find.text('NelayanKU'), findsOneWidget);
  });

  testWidgets('rute tidak dikenal menampilkan halaman fallback tanpa crash', (
    tester,
  ) async {
    final router = buatRouter(initialLocation: '/rute-tidak-dikenal');
    addTearDown(router.dispose);

    await tester.pumpWidget(ProviderScope(child: Aplikasi(router: router)));

    expect(tester.takeException(), isNull);
    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
  });
}
