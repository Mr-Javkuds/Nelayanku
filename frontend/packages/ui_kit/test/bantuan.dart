import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// Menampilkan [anak] di layar selebar HP dengan tema NelayanKU.
Future<void> pasang(
  WidgetTester tester,
  Widget anak, {
  double skalaHuruf = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        textScaler: TextScaler.linear(skalaHuruf),
      ),
      child: MaterialApp(
        theme: temaTerang(),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(Jarak.tepiLayar),
            child: anak,
          ),
        ),
      ),
    ),
  );
}
