import 'package:flutter/widgets.dart';

/// Warna mode terang. Nama dan nilainya mengikuti Variables di Figma.
abstract final class Warna {
  // Aksi dan penanda aktif.
  static const primary = Color(0xFF00429D);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF0A58CA);
  static const onPrimaryContainer = Color(0xFFDCE7F5);

  // Lencana status, ikon latar, dan wadah pendukung.
  static const secondary = Color(0xFF3E5570);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFCFDDEE);
  static const onSecondaryContainer = Color(0xFF13283F);

  // Biaya keluar dan perawatan mendesak.
  static const tertiary = Color(0xFF7F2B00);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFFFFDBCE);
  static const onTertiaryContainer = Color(0xFF370E00);

  // Galat validasi, rugi, dan gagal sinkron.
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  // Laba, selesai, siap, dan tersinkron.
  static const success = Color(0xFF0B6E4F);
  static const onSuccess = Color(0xFFFFFFFF);
  static const successContainer = Color(0xFFD5F0E5);

  // Stok rendah, menunggu sinkron, dan terlambat. Terlambat hanya tanda
  // administratif (D05), jadi tidak memakai warna error.
  static const warning = Color(0xFFA64B06);
  static const onWarning = Color(0xFFFFFFFF);
  static const warningContainer = Color(0xFFFDEBD3);

  static const infoContainer = Color(0xFFEFF2F5);

  // Latar layar, kartu, dan permukaan bertingkat.
  static const background = Color(0xFFF6F7F9);
  static const surface = Color(0xFFF6F7F9);
  static const surfaceDim = Color(0xFFDCE2E8);
  static const surfaceBright = Color(0xFFFFFFFF);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFEFF2F5);
  static const surfaceContainer = Color(0xFFE9EDF1);
  static const surfaceContainerHigh = Color(0xFFE3E8ED);
  static const surfaceContainerHighest = Color(0xFFDCE2E8);
  static const surfaceVariant = Color(0xFFD6DDE4);

  // Teks dan garis.
  static const onSurface = Color(0xFF151A20);
  static const onSurfaceVariant = Color(0xFF3D4651);
  static const outline = Color(0xFF68727E);
  static const outlineVariant = Color(0xFFC2CAD3);

  // Snackbar dan permukaan gelap lain.
  static const inverseSurface = Color(0xFF262C33);
  static const inverseOnSurface = Color(0xFFE9EDF1);
  static const inversePrimary = Color(0xFFA8C3E8);
}

/// Warna ikon untuk satu jenis ikan. Nama ikannya harus tetap tertulis, karena
/// warna saja tidak cukup untuk membedakan.
Color warnaJenisIkan(String namaIkan) =>
    switch (namaIkan.trim().toLowerCase()) {
      'cakalang' => Warna.primary,
      'tongkol' => Warna.tertiary,
      _ => Warna.secondary,
    };
