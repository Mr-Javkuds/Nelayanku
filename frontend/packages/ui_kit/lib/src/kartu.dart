import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Kartu putih datar bergaris tepi. Bisa ditekan bila [onTekan] diisi.
class Kartu extends StatelessWidget {
  const Kartu({
    super.key,
    required this.child,
    this.onTekan,
    this.jarakDalam = const EdgeInsets.all(Jarak.lg),
  });

  final Widget child;
  final VoidCallback? onTekan;
  final EdgeInsetsGeometry jarakDalam;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Warna.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sudut.md),
        side: const BorderSide(color: Warna.outlineVariant),
      ),
      child: InkWell(
        onTap: onTekan,
        child: Padding(padding: jarakDalam, child: child),
      ),
    );
  }
}

enum NadaAngka {
  netral(Warna.surfaceContainerLow, Warna.onSurface),
  sukses(Warna.successContainer, Warna.success),
  peringatan(Warna.warningContainer, Warna.warning),
  galat(Warna.errorContainer, Warna.error);

  const NadaAngka(this.latar, this.tulisan);

  final Color latar;
  final Color tulisan;
}

/// Angka ringkas dengan ikon dan keterangan, misalnya jumlah akun aktif.
class KartuAngka extends StatelessWidget {
  const KartuAngka({
    super.key,
    required this.ikon,
    required this.nilai,
    required this.label,
    this.nada = NadaAngka.netral,
  });

  final IconData ikon;
  final String nilai;
  final String label;
  final NadaAngka nada;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(Jarak.lg),
        decoration: BoxDecoration(
          color: nada.latar,
          borderRadius: BorderRadius.circular(Sudut.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Jarak.xs,
          children: [
            Icon(ikon, size: 20, color: nada.tulisan),
            Text(nilai, style: Huruf.headlineMd.copyWith(color: nada.tulisan)),
            Text(
              label,
              style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
