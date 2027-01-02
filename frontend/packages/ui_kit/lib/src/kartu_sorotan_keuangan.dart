import 'package:material_ui/material_ui.dart';

import 'format.dart';
import 'huruf.dart';
import 'ikon.dart';
import 'kartu.dart';
import 'label.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Kartu sorotan keuangan ringkas (`Card/Sorotan`).
class KartuSorotanKeuangan extends StatelessWidget {
  const KartuSorotanKeuangan({
    super.key,
    required this.nilai,
    required this.onLihatRincian,
  });

  final int nilai;
  final VoidCallback onLihatRincian;

  @override
  Widget build(BuildContext context) {
    final rugi = nilai < 0;

    return Kartu(
      onTekan: onLihatRincian,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Jarak.sm,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  rugi ? 'Rugi sementara' : 'Laba sementara',
                  style: Huruf.labelLg.copyWith(color: Warna.onSurfaceVariant),
                ),
              ),
              const ChipLabel('sementara', nada: NadaLabel.netral),
            ],
          ),
          Text(
            formatRupiah(nilai),
            style: Huruf.displayLgMobile.copyWith(
              color: rugi ? Warna.error : Warna.onSurface,
            ),
          ),
          Text(
            'Dihitung otomatis dari catatan pelayaran ini',
            style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Jarak.xs,
            children: [
              Text(
                'Lihat rincian',
                style: Huruf.labelLg.copyWith(color: Warna.primary),
              ),
              const Icon(Ikon.chevronRight, size: 18, color: Warna.primary),
            ],
          ),
        ],
      ),
    );
  }
}
