import 'package:flutter/widgets.dart';

import 'huruf.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Satu kejadian di [GarisWaktu].
typedef ButirWaktu = ({String judul, String? isi, String? keterangan});

/// Beberapa kejadian berurutan yang dihubungkan garis, misalnya persinggahan
/// atau perubahan estimasi pulang.
class GarisWaktu extends StatelessWidget {
  const GarisWaktu({super.key, required this.butir});

  final List<ButirWaktu> butir;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (urutan, satu) in butir.indexed)
          _Butir(satu, terakhir: urutan == butir.length - 1),
      ],
    );
  }
}

class _Butir extends StatelessWidget {
  const _Butir(this.butir, {required this.terakhir});

  final ButirWaktu butir;
  final bool terakhir;

  @override
  Widget build(BuildContext context) {
    final (:judul, :isi, :keterangan) = butir;

    return MergeSemantics(
      // Garisnya setinggi tulisan di sebelahnya.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.md,
          children: [
            Column(
              children: [
                const SizedBox(height: Jarak.xs),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Warna.primary,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(dimension: 12),
                ),
                if (!terakhir)
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: Jarak.xs),
                      child: ColoredBox(
                        color: Warna.outlineVariant,
                        child: SizedBox(width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: terakhir ? 0 : Jarak.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      judul,
                      style: Huruf.labelLg.copyWith(color: Warna.onSurface),
                    ),
                    if (isi != null)
                      Text(
                        isi,
                        style: Huruf.bodyMd.copyWith(
                          color: Warna.onSurfaceVariant,
                        ),
                      ),
                    if (keterangan != null)
                      Text(
                        keterangan,
                        style: Huruf.bodySm.copyWith(
                          color: Warna.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
