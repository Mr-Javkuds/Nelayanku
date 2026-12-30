import 'package:flutter/widgets.dart';

import 'huruf.dart';
import 'ikon.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Tanda di [ChipStatus].
///
/// [terlambat] bukan status pelayaran, hanya tanda administratif (D09), jadi
/// ditampilkan di samping status dan memakai warna peringatan (D05).
enum TandaStatus {
  persiapan(
    'Persiapan',
    latar: Warna.surfaceContainerHigh,
    tulisan: Warna.onSurfaceVariant,
  ),
  berlayar(
    'Berlayar',
    latar: Warna.secondaryContainer,
    tulisan: Warna.onSecondaryContainer,
  ),
  selesai('Selesai', latar: Warna.successContainer, tulisan: Warna.success),
  dibatalkan(
    'Dibatalkan',
    latar: Warna.surfaceContainer,
    tulisan: Warna.onSurfaceVariant,
  ),
  terlambat(
    'Terlambat',
    latar: Warna.warningContainer,
    tulisan: Warna.warning,
    ikon: Ikon.schedule,
  );

  const TandaStatus(
    this.label, {
    required this.latar,
    required this.tulisan,
    this.ikon,
  });

  final String label;
  final Color latar;
  final Color tulisan;
  final IconData? ikon;
}

/// Chip kapsul untuk status pelayaran.
class ChipStatus extends StatelessWidget {
  const ChipStatus(this.tanda, {super.key});

  final TandaStatus tanda;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tanda.latar,
        borderRadius: BorderRadius.circular(Sudut.penuh),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Jarak.md,
          vertical: Jarak.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Jarak.xs,
          children: [
            if (tanda.ikon != null)
              Icon(tanda.ikon, size: 14, color: tanda.tulisan),
            Text(
              tanda.label,
              style: Huruf.labelSm.copyWith(color: tanda.tulisan),
            ),
          ],
        ),
      ),
    );
  }
}
