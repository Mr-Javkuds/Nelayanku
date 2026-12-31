import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import '../laba_rugi/rekap_keuangan.dart';
import 'pantauan.dart';

/// Laba atau rugi satu pelayaran beserta rinciannya (SRS-F11).
class RincianLabaRugi extends StatelessWidget {
  const RincianLabaRugi(this.keuangan, {super.key, this.dibatalkan = false});

  final Keuangan keuangan;

  /// Pelayarannya batal berangkat. Angkanya final, sama seperti Selesai.
  final bool dibatalkan;

  @override
  Widget build(BuildContext context) {
    final rugi = keuangan.labaRugi < 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        if (keuangan.perluDicek) const PeringatanDicek(),
        Kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Jarak.xs,
            children: [
              Text(
                rugi ? 'Rugi' : 'Laba',
                style: Huruf.labelLg.copyWith(color: Warna.onSurfaceVariant),
              ),
              Text(
                // Kata "Rugi" sudah menggantikan tanda minus.
                formatRupiah(keuangan.labaRugi.abs()),
                style: Huruf.displayLgMobile.copyWith(
                  color: rugi ? Warna.error : Warna.onSurface,
                ),
              ),
              Keterangan(switch (keuangan.isFinal) {
                _ when dibatalkan => 'final (pelayaran dibatalkan)',
                true => 'final (pelayaran sudah ditutup)',
                false => 'sementara (pelayaran belum ditutup)',
              }),
            ],
          ),
        ),
        RekapKeuangan(keuangan),
      ],
    );
  }
}
