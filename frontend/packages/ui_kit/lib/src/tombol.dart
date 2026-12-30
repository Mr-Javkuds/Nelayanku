import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'ukuran.dart';
import 'warna.dart';

enum GayaTombol { utama, kedua, teks, bahaya }

enum UkuranTombol {
  besar(Sentuh.tombolUtama),
  sedang(Sentuh.minimal);

  const UkuranTombol(this.tinggi);

  final double tinggi;
}

/// Tombol dengan empat gaya.
///
/// Tombol mati bila [onTekan] kosong atau [memuat] bernilai benar, sehingga
/// data tidak terkirim dua kali saat ditekan berulang.
class Tombol extends StatelessWidget {
  const Tombol({
    super.key,
    required this.label,
    required this.onTekan,
    this.gaya = GayaTombol.utama,
    this.ukuran = UkuranTombol.besar,
    this.ikon,
    this.memuat = false,
  });

  final String label;
  final VoidCallback? onTekan;
  final GayaTombol gaya;
  final UkuranTombol ukuran;
  final IconData? ikon;
  final bool memuat;

  @override
  Widget build(BuildContext context) {
    final aktif = onTekan != null && !memuat;
    final (latar, tulisan) = switch (gaya) {
      GayaTombol.utama => (Warna.primary, Warna.onPrimary),
      GayaTombol.kedua => (Warna.surfaceContainerLowest, Warna.primary),
      GayaTombol.teks => (Colors.transparent, Warna.primary),
      GayaTombol.bahaya => (Warna.error, Warna.onError),
    };

    return TextButton(
      onPressed: aktif ? onTekan : null,
      style: TextButton.styleFrom(
        backgroundColor: latar,
        foregroundColor: tulisan,
        disabledBackgroundColor: gaya == GayaTombol.teks
            ? Colors.transparent
            : Warna.surfaceContainerHigh,
        disabledForegroundColor: Warna.outline,
        textStyle: Huruf.labelLg,
        minimumSize: Size(Sentuh.minimal, ukuran.tinggi),
        padding: const EdgeInsets.symmetric(
          horizontal: Jarak.xl,
          vertical: Jarak.sm,
        ),
        // Tanpa ini tombol menyusut di browser komputer.
        visualDensity: VisualDensity.standard,
        side: gaya == GayaTombol.kedua && aktif
            ? const BorderSide(color: Warna.outlineVariant)
            : BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sudut.md),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Jarak.sm,
        children: [
          if (memuat)
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Warna.outline,
                semanticsLabel: 'Sedang memuat',
              ),
            )
          else if (ikon != null)
            Icon(ikon, size: 20),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
