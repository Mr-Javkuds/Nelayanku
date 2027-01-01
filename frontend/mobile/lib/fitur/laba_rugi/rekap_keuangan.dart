import 'package:domain/domain.dart' show Keuangan;
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';

/// Rincian laba/rugi satu pelayaran beserta biaya umumnya (SRS-F11).
class RekapKeuangan extends StatelessWidget {
  const RekapKeuangan(this.keuangan, {super.key, this.denganHasil = false});

  final Keuangan keuangan;

  /// Tampilkan laba atau ruginya di baris paling bawah.
  final bool denganHasil;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        KartuKeuangan(keuangan, judul: 'Rincian', denganHasil: denganHasil),
        Keterangan(
          'Biaya umum belum dialokasikan: ${formatRupiah(keuangan.biayaUmum)} '
          '(tidak masuk perhitungan ini).',
        ),
      ],
    );
  }
}

/// Pendapatan dan biaya satu pelayaran, beserta laba atau ruginya.
class KartuKeuangan extends StatelessWidget {
  const KartuKeuangan(
    this.keuangan, {
    super.key,
    required this.judul,
    this.denganHasil = true,
  });

  final Keuangan keuangan;
  final String judul;

  /// Tampilkan laba atau ruginya di baris paling bawah.
  final bool denganHasil;

  @override
  Widget build(BuildContext context) {
    final hasil = keuangan.labaRugi;
    final rugi = hasil < 0;

    return KartuRekap(
      judul: judul,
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
      total: denganHasil
          ? (label: rugi ? 'Rugi' : 'Laba', nilai: formatRupiah(hasil))
          : null,
      warnaTotal: rugi ? Warna.error : Warna.success,
    );
  }
}

/// Tampil bila `Keuangan.perluDicek` (SRD 5.2).
class PeringatanDicek extends StatelessWidget {
  const PeringatanDicek({super.key});

  @override
  Widget build(BuildContext context) {
    return const BannerPesan(
      'Data perlu dicek: ada penjualan yang totalnya tidak cocok. Angka '
      'di bawah sudah dihitung ulang.',
      nada: NadaBanner.peringatan,
    );
  }
}
