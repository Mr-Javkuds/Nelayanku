import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku_web/app/alamat.dart';
import 'package:nelayanku_web/fitur/tentang/halaman_tentang.dart';

import 'bantuan.dart';

void main() {
  testWidgets('memuat empat batas fungsi D05 dan versi', (tester) async {
    await bukaAlamat(tester, LayananAkunPalsu(), ruteTentang);

    for (final batas in [
      'bukan pelacak GPS',
      'tidak mendeteksi keadaan darurat',
      'tidak menjamin keselamatan',
      'bukan pengganti logbook atau pelaporan resmi',
    ]) {
      expect(find.textContaining(batas), findsOneWidget, reason: batas);
    }
    expect(find.text('Web Admin 1.0.0'), findsOneWidget);
  });

  test('versi yang tampil sama dengan pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(pubspec, contains('version: ${HalamanTentang.versi}+'));
  });
}
