import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'ikon.dart';
import 'ilustrasi.dart';
import 'kartu.dart';
import 'tombol.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Tampilan saat belum ada data.
class KeadaanKosong extends StatelessWidget {
  const KeadaanKosong({
    super.key,
    required this.judul,
    this.isi,
    this.gambar = Ilustrasi.perahu,
    this.labelAksi,
    this.onAksi,
  }) : assert((labelAksi == null) == (onAksi == null));

  final String judul;
  final String? isi;
  final Ilustrasi gambar;
  final String? labelAksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: const _GarisPutus(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Warna.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(Sudut.md),
        ),
        child: _IsiKeadaan(
          gambar: GambarIlustrasi(gambar),
          judul: judul,
          isi: isi,
          labelAksi: labelAksi,
          onAksi: onAksi,
        ),
      ),
    );
  }
}

/// Tampilan saat data gagal dimuat, dengan tombol untuk mencoba lagi.
class KeadaanGalat extends StatelessWidget {
  const KeadaanGalat({
    super.key,
    this.judul = 'Data gagal dimuat',
    required this.isi,
    required this.onCobaLagi,
  });

  final String judul;
  final String isi;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return Kartu(
      jarakDalam: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: _IsiKeadaan(
          gambar: const Icon(Ikon.error, size: 40, color: Warna.error),
          judul: judul,
          isi: isi,
          labelAksi: 'Coba lagi',
          onAksi: onCobaLagi,
        ),
      ),
    );
  }
}

/// Balok abu pengganti isi yang sedang dimuat.
class Kerangka extends StatelessWidget {
  const Kerangka({super.key, required this.tinggi, this.lebar});

  final double tinggi;

  /// Bila kosong, selebar tempatnya.
  final double? lebar;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: lebar ?? double.infinity,
      height: tinggi,
      decoration: BoxDecoration(
        color: Warna.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(Sudut.md),
      ),
    );
  }
}

/// Beberapa [Kerangka] untuk daftar yang sedang dimuat.
class KeadaanMemuat extends StatelessWidget {
  const KeadaanMemuat({super.key, this.jumlah = 3, this.tinggi = 96});

  final int jumlah;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Sedang memuat',
      child: Column(
        spacing: Jarak.lg,
        children: [for (var i = 0; i < jumlah; i++) Kerangka(tinggi: tinggi)],
      ),
    );
  }
}

class _IsiKeadaan extends StatelessWidget {
  const _IsiKeadaan({
    required this.gambar,
    required this.judul,
    required this.isi,
    required this.labelAksi,
    required this.onAksi,
  });

  final Widget gambar;
  final String judul;
  final String? isi;
  final String? labelAksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    final isi = this.isi;
    final labelAksi = this.labelAksi;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Jarak.sm,
      children: [
        gambar,
        Text(judul, style: Huruf.titleMd),
        if (isi != null)
          Text(
            isi,
            style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
          ),
        if (labelAksi != null) Tombol(label: labelAksi, onTekan: onAksi),
      ],
    );
  }
}

class _GarisPutus extends CustomPainter {
  const _GarisPutus();

  static const _panjang = 6.0;
  static const _sela = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final kotak = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      const Radius.circular(Sudut.md),
    );
    final kuas = Paint()
      ..color = Warna.outlineVariant
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final tepi = Path()..addRRect(kotak);
    for (final garis in tepi.computeMetrics()) {
      for (var awal = 0.0; awal < garis.length; awal += _panjang + _sela) {
        canvas.drawPath(garis.extractPath(awal, awal + _panjang), kuas);
      }
    }
  }

  @override
  bool shouldRepaint(_GarisPutus oldDelegate) => false;
}
