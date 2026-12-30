import 'package:flutter/widgets.dart';

import 'warna.dart';

/// Gambar garis untuk keadaan kosong, sama dengan ilustrasi di Figma.
///
/// Bentuknya ditulis seperti path SVG di bidang 120 x 120, hanya dengan
/// perintah M, L, C, dan Z.
enum Ilustrasi {
  /// Pelayaran.
  perahu(
    'M28 72 L92 72 L82 85 L38 85 L28 72 Z M60 72 L60 24 M60 26 L86 64 L60 64 '
    'M54 36 L36 64 L54 64 M18 92 C25 86.67 32 86.67 39 92 C46 97.33 53 97.33 '
    '60 92 C67 86.67 74 86.67 81 92 C88 97.33 95 97.33 102 92',
  ),

  /// Tangkapan dan penjualan.
  jaring(
    'M28 34 L92 34 M30 34 C32.67 67.33 42.67 86.67 60 92 C77.33 86.67 87.33 '
    '67.33 90 34 M44 34 C45.33 58 53.33 75.33 68 86 M80 72 C70.67 65.33 64 '
    '52.67 60 34 C56 52.67 49.33 65.33 40 72 M76 34 C74.67 58 66.67 75.33 52 '
    '86 M34 56 C51.33 62.67 68.67 62.67 86 56',
  ),

  /// Persinggahan.
  jangkar(
    'M68 30 C68 34.42 64.42 38 60 38 C55.58 38 52 34.42 52 30 C52 25.58 55.58 '
    '22 60 22 C64.42 22 68 25.58 68 30 Z M60 38 L60 92 M60 92 C42.67 90.67 '
    '32.67 82.67 30 68 M60 92 C77.33 90.67 87.33 82.67 90 68 M44 50 L76 50 M30 '
    '68 L24 76 M30 68 L39 73 M90 68 L96 76 M90 68 L81 73',
  ),

  /// Perawatan dan perbaikan.
  perawatan(
    'M74 30 C70.79 28.85 67.32 28.64 64 29.39 C60.68 30.14 57.64 31.81 55.23 '
    '34.22 C52.82 36.63 51.14 39.67 50.39 43 C49.65 46.32 49.86 49.79 51 53 '
    'L30 74 C28.59 75.48 27.81 77.45 27.81 79.5 C27.81 81.54 28.59 83.51 30 85 '
    'L35 90 C36.49 91.4 38.45 92.19 40.5 92.19 C42.55 92.19 44.51 91.4 46 90 '
    'L67 69 C70.21 70.14 73.68 70.35 77 69.6 C80.32 68.85 83.37 67.18 85.77 '
    '64.77 C88.18 62.36 89.86 59.32 90.61 55.99 C91.35 52.67 91.14 49.2 90 46 '
    'L78 58 L66 54 L62 42 L74 30 Z',
  ),

  /// Semua beres, misalnya tersinkron atau tidak ada keterlambatan.
  selesai(
    'M90 60 C90 76.57 76.57 90 60 90 C43.43 90 30 76.57 30 60 C30 43.43 43.43 '
    '30 60 30 C76.57 30 90 43.43 90 60 Z M46 61 L56 71 L75 50',
  );

  const Ilustrasi(this.bentuk);

  final String bentuk;
}

/// Menggambar [Ilustrasi] dengan garis tipis.
class GambarIlustrasi extends StatelessWidget {
  const GambarIlustrasi(this.gambar, {super.key, this.ukuran = 48});

  final Ilustrasi gambar;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(ukuran),
      painter: _PelukisIlustrasi(gambar),
    );
  }
}

class _PelukisIlustrasi extends CustomPainter {
  const _PelukisIlustrasi(this.gambar);

  final Ilustrasi gambar;

  @override
  void paint(Canvas canvas, Size size) {
    final skala = size.width / 120;
    canvas.scale(skala);
    canvas.drawPath(
      _bacaBentuk(gambar.bentuk),
      Paint()
        ..color = Warna.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PelukisIlustrasi oldDelegate) {
    return oldDelegate.gambar != gambar;
  }
}

Path _bacaBentuk(String bentuk) {
  final path = Path();
  for (final cocok in RegExp('([MLCZ])([^MLCZ]*)').allMatches(bentuk)) {
    final n = [
      for (final angka in cocok.group(2)!.trim().split(' '))
        if (angka.isNotEmpty) double.parse(angka),
    ];
    switch (cocok.group(1)) {
      case 'M':
        path.moveTo(n[0], n[1]);
      case 'L':
        path.lineTo(n[0], n[1]);
      case 'C':
        path.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
      case 'Z':
        path.close();
    }
  }
  return path;
}
