import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

/// Rasio kontras WCAG, dari 1 (sama) sampai 21 (hitam di atas putih).
double kontras(Color a, Color b) {
  final terangA = a.computeLuminance();
  final terangB = b.computeLuminance();
  return (max(terangA, terangB) + 0.05) / (min(terangA, terangB) + 0.05);
}

void main() {
  test('warna pokok sama dengan Figma', () {
    expect(Warna.primary, const Color(0xFF00429D));
    expect(Warna.background, const Color(0xFFF6F7F9));
    expect(Warna.onSurface, const Color(0xFF151A20));
    expect(Warna.outlineVariant, const Color(0xFFC2CAD3));
  });

  group('teks terbaca, kontras minimal 4,5', () {
    const pasangan = <String, (Color, Color)>{
      'teks utama di latar': (Warna.onSurface, Warna.background),
      'teks sekunder di latar': (Warna.onSurfaceVariant, Warna.background),
      'tombol utama': (Warna.onPrimary, Warna.primary),
      'primary container': (Warna.onPrimaryContainer, Warna.primaryContainer),
      'chip Persiapan': (Warna.onSurfaceVariant, Warna.surfaceContainerHigh),
      'chip Berlayar': (Warna.onSecondaryContainer, Warna.secondaryContainer),
      'chip Selesai': (Warna.success, Warna.successContainer),
      'chip Dibatalkan': (Warna.onSurfaceVariant, Warna.surfaceContainer),
      'tanda Terlambat': (Warna.warning, Warna.warningContainer),
      'galat di kartu': (Warna.error, Warna.surfaceContainerLowest),
      'galat di wadah': (Warna.onErrorContainer, Warna.errorContainer),
      'ikon Cakalang': (Warna.primary, Warna.surfaceContainerHigh),
      'ikon Tongkol': (Warna.tertiary, Warna.surfaceContainerHigh),
      'ikon ikan lain': (Warna.secondary, Warna.surfaceContainerHigh),
      'snackbar': (Warna.inverseOnSurface, Warna.inverseSurface),
    };

    pasangan.forEach((nama, warna) {
      test(nama, () {
        expect(kontras(warna.$1, warna.$2), greaterThanOrEqualTo(4.5));
      });
    });
  });

  test('tiap jenis ikan punya warna tetap', () {
    expect(warnaJenisIkan('Cakalang'), Warna.primary);
    expect(warnaJenisIkan('Tongkol'), Warna.tertiary);
    expect(warnaJenisIkan('Tuna sirip kuning'), Warna.secondary);
  });

  test('warna ikan tidak terpengaruh huruf besar dan spasi di tepi', () {
    expect(warnaJenisIkan(' cakalang '), Warna.primary);
    expect(warnaJenisIkan('TONGKOL'), Warna.tertiary);
  });

  test('nama ikan kosong memakai warna ikan lain', () {
    expect(warnaJenisIkan(''), Warna.secondary);
  });

  test('tanda Terlambat tidak memakai warna error (D05)', () {
    expect(Warna.warning, isNot(Warna.error));
    expect(Warna.warningContainer, isNot(Warna.errorContainer));
  });
}
