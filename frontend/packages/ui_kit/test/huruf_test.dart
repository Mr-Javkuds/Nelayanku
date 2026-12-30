import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  const semua = <String, TextStyle>{
    'displayLg': Huruf.displayLg,
    'displayLgMobile': Huruf.displayLgMobile,
    'headlineLg': Huruf.headlineLg,
    'headlineMd': Huruf.headlineMd,
    'titleMd': Huruf.titleMd,
    'bodyLg': Huruf.bodyLg,
    'bodyMd': Huruf.bodyMd,
    'bodySm': Huruf.bodySm,
    'labelLg': Huruf.labelLg,
    'labelSm': Huruf.labelSm,
    'monoSm': Huruf.monoSm,
  };

  test('ukuran teks isi sama dengan Figma', () {
    expect(Huruf.bodyLg.fontSize, 16);
    expect(Huruf.bodyLg.fontSize! * Huruf.bodyLg.height!, 24);
    expect(Huruf.bodyMd.fontSize, 14);
    expect(Huruf.bodySm.fontSize, 12);
  });

  test('semua gaya memakai angka selebar sama', () {
    semua.forEach((nama, gaya) {
      expect(
        gaya.fontFeatures,
        contains(const FontFeature.tabularFigures()),
        reason: nama,
      );
    });
  });

  // Nama font yang salah tidak menimbulkan galat, hurufnya hanya diam-diam
  // berganti ke bawaan HP. Tes ini menangkapnya.
  test('font dan ketebalan tiap gaya terdaftar di pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    semua.forEach((nama, gaya) {
      final keluarga = gaya.fontFamily!.replaceFirst('packages/ui_kit/', '');
      final bagian = pubspec.split('- family: ').where((b) {
        return b.startsWith('$keluarga\n') || b.startsWith('$keluarga\r\n');
      });
      expect(bagian, hasLength(1), reason: nama);
      expect(
        bagian.single,
        contains('weight: ${gaya.fontWeight!.value}'),
        reason: nama,
      );
    });
  });

  test('semua berkas font di pubspec ada', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final berkas = RegExp(r'asset: (\S+)')
        .allMatches(pubspec)
        .map((cocok) => cocok.group(1)!);
    expect(berkas, isNotEmpty);
    for (final jalur in berkas) {
      expect(File(jalur).existsSync(), isTrue, reason: jalur);
    }
  });
}
