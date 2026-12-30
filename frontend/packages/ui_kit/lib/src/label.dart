import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'ikon.dart';
import 'ukuran.dart';
import 'warna.dart';

enum NadaLabel {
  netral(Warna.surfaceContainerHigh, Warna.onSurfaceVariant),
  sukses(Warna.successContainer, Warna.success),
  peringatan(Warna.warningContainer, Warna.warning),
  info(Warna.infoContainer, Warna.onSurfaceVariant),
  utama(Warna.secondaryContainer, Warna.onSecondaryContainer);

  const NadaLabel(this.latar, this.tulisan);

  final Color latar;
  final Color tulisan;
}

/// Label kecil bersudut, misalnya `sementara`, `final`, atau `stok rendah`.
class ChipLabel extends StatelessWidget {
  const ChipLabel(this.label, {super.key, this.nada = NadaLabel.netral});

  final String label;
  final NadaLabel nada;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Jarak.sm,
        vertical: Jarak.xs,
      ),
      decoration: BoxDecoration(
        color: nada.latar,
        borderRadius: BorderRadius.circular(Sudut.sm),
        border: nada == NadaLabel.info
            ? Border.all(color: Warna.outlineVariant)
            : null,
      ),
      child: Text(label, style: Huruf.labelSm.copyWith(color: nada.tulisan)),
    );
  }
}

enum KeadaanSinkron {
  tersinkron(Ikon.cloudDone, Warna.successContainer, Warna.success),
  menunggu(Ikon.sync, Warna.warningContainer, Warna.warning),
  gagal(Ikon.syncProblem, Warna.errorContainer, Warna.error),
  offline(Ikon.cloudOff, Warna.surfaceContainerHigh, Warna.onSurfaceVariant);

  const KeadaanSinkron(this.ikon, this.latar, this.tulisan);

  final IconData ikon;
  final Color latar;
  final Color tulisan;
}

/// Lencana sinkron di bar atas aplikasi Nelayan.
class LencanaSinkron extends StatelessWidget {
  const LencanaSinkron(
    this.keadaan, {
    super.key,
    this.menunggu = 0,
    this.onTekan,
  });

  final KeadaanSinkron keadaan;

  /// Banyaknya catatan yang belum terkirim, dipakai saat keadaannya menunggu.
  final int menunggu;
  final VoidCallback? onTekan;

  @override
  Widget build(BuildContext context) {
    final label = switch (keadaan) {
      KeadaanSinkron.tersinkron => 'Tersinkron',
      KeadaanSinkron.menunggu => '$menunggu menunggu',
      KeadaanSinkron.gagal => 'Gagal sinkron',
      KeadaanSinkron.offline => 'Offline',
    };
    final lencana = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Jarak.sm,
        vertical: Jarak.xs,
      ),
      decoration: BoxDecoration(
        color: keadaan.latar,
        borderRadius: BorderRadius.circular(Sudut.penuh),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Jarak.xs,
        children: [
          Icon(keadaan.ikon, size: 16, color: keadaan.tulisan),
          Text(label, style: Huruf.labelSm.copyWith(color: keadaan.tulisan)),
        ],
      ),
    );
    if (onTekan == null) return lencana;

    // Lencananya kecil, tetapi area tekannya tetap 48.
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTekan,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: Sentuh.minimal,
            minHeight: Sentuh.minimal,
          ),
          child: Center(widthFactor: 1, heightFactor: 1, child: lencana),
        ),
      ),
    );
  }
}
