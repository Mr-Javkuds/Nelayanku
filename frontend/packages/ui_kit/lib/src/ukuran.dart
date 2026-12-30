/// Jarak antar-elemen, kelipatan 4.
abstract final class Jarak {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Jarak antar-bagian di satu layar.
  static const double bagian = 24;

  /// Jarak isi ke tepi layar.
  static const double tepiLayar = 16;
}

/// Kelengkungan sudut.
abstract final class Sudut {
  /// Chip label.
  static const double sm = 6;

  /// Kolom input, snackbar, dan banner D05. Di Figma bernama `DEFAULT`.
  static const double dasar = 10;

  /// Tombol, kartu, aksi cepat, dan banner.
  static const double md = 12;

  /// FAB.
  static const double lg = 16;

  /// Dialog dan sudut atas bottom sheet.
  static const double xl = 20;

  /// Tab, segmented, switch, chip status, dan badge sinkron.
  static const double penuh = 9999;
}

/// Ukuran minimal supaya mudah ditekan di atas kapal.
abstract final class Sentuh {
  static const double minimal = 48;
  static const double tombolUtama = 56;
}
