import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/aplikasi.dart';

void main() {
  testWidgets('aplikasi terbuka dan menampilkan nama', (tester) async {
    await tester.pumpWidget(const Aplikasi());

    expect(find.text('NelayanKU'), findsOneWidget);
  });
}
