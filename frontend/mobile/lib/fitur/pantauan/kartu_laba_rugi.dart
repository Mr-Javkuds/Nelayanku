import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import 'pantauan.dart';

/// Laba atau rugi satu pelayaran beserta rinciannya (SRS-F11).
class RincianLabaRugi extends StatelessWidget {
  const RincianLabaRugi(this.keuangan, {super.key, this.dibatalkan = false});

  final Keuangan keuangan;

  /// Pelayarannya batal berangkat, jadi angkanya tidak akan menjadi final.
  final bool dibatalkan;

  @override
  Widget build(BuildContext context) {
    final rugi = keuangan.labaRugi < 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        if (keuangan.perluDicek)
          const BannerPesan(
            'Data perlu dicek: ada penjualan yang totalnya tidak cocok. Angka '
            'di bawah sudah dihitung ulang.',
            nada: NadaBanner.peringatan,
          ),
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
                _ when dibatalkan => 'pelayaran dibatalkan',
                true => 'final (pelayaran sudah ditutup)',
                false => 'sementara (pelayaran belum ditutup)',
              }),
            ],
          ),
        ),
        KartuRekap(
          judul: 'Rincian',
          baris: [
            (
              label: 'Pendapatan penjualan',
              nilai: formatRupiah(keuangan.pendapatan),
            ),
            (
              label: 'Biaya operasional',
              nilai: formatRupiah(-keuangan.biayaOperasional),
            ),
            (
              label: 'Biaya perawatan',
              nilai: formatRupiah(-keuangan.biayaPerawatan),
            ),
          ],
        ),
        Keterangan(
          'Biaya umum belum dialokasikan: ${formatRupiah(keuangan.biayaUmum)} '
          '(tidak masuk perhitungan ini).',
        ),
      ],
    );
  }
}
