import 'package:flutter/widgets.dart';

/// Gaya teks. Nama dan ukurannya mengikuti Text Styles di Figma.
///
/// Warna sengaja tidak diisi supaya teks mengikuti tempatnya, misalnya putih
/// di tombol utama. Semua angka selebar sama agar rupiah dan berat sejajar.
/// Ukurannya ikut membesar bila pengguna membesarkan huruf di HP.
abstract final class Huruf {
  static const _paket = 'ui_kit';
  static const _judul = 'Mulish';
  static const _isi = 'InstrumentSans';
  static const _kode = 'SplineSansMono';
  static const _angkaRata = [FontFeature.tabularFigures()];

  /// Angka besar di web.
  static const displayLg = TextStyle(
    fontFamily: _judul,
    package: _paket,
    fontSize: 36,
    height: 42 / 36,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    fontFeatures: _angkaRata,
  );

  /// Angka besar di Android, misalnya laba atau rugi.
  static const displayLgMobile = TextStyle(
    fontFamily: _judul,
    package: _paket,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    fontFeatures: _angkaRata,
  );

  /// Judul halaman web.
  static const headlineLg = TextStyle(
    fontFamily: _judul,
    package: _paket,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    fontFeatures: _angkaRata,
  );

  /// Judul app bar dan kartu.
  static const headlineMd = TextStyle(
    fontFamily: _judul,
    package: _paket,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.15,
    fontFeatures: _angkaRata,
  );

  /// Judul bagian dan nilai penting.
  static const titleMd = TextStyle(
    fontFamily: _isi,
    package: _paket,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    fontFeatures: _angkaRata,
  );

  /// Isi kolom input dan teks yang perlu lebih besar.
  static const bodyLg = TextStyle(
    fontFamily: _isi,
    package: _paket,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontFeatures: _angkaRata,
  );

  /// Isi biasa dan nilai field.
  static const bodyMd = TextStyle(
    fontFamily: _isi,
    package: _paket,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontFeatures: _angkaRata,
  );

  /// Keterangan kecil, misalnya waktu sinkron dan teks bantuan.
  static const bodySm = TextStyle(
    fontFamily: _isi,
    package: _paket,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    fontFeatures: _angkaRata,
  );

  /// Tombol, label kolom, dan tab.
  static const labelLg = TextStyle(
    fontFamily: _isi,
    package: _paket,
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    fontFeatures: _angkaRata,
  );

  /// Chip dan badge.
  static const labelSm = TextStyle(
    fontFamily: _isi,
    package: _paket,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    fontFeatures: _angkaRata,
  );

  /// Kode pelayaran dan nomor registrasi kapal.
  static const monoSm = TextStyle(
    fontFamily: _kode,
    package: _paket,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    fontFeatures: _angkaRata,
  );
}
