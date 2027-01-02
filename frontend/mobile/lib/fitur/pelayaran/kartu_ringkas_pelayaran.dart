import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// Kartu ringkasan pelayaran bergaya Figma (`Card/Pelayaran`) yang disusun
/// sementara secara lokal memakai token `ui_kit` saja (usulan komponen
/// `ui_kit`).
class KartuRingkasPelayaran extends StatelessWidget {
  const KartuRingkasPelayaran({
    super.key,
    required this.judul,
    required this.status,
    required this.barisInfo,
    this.chipTambahan = const [],
    this.progres,
    this.terlambat = false,
    this.aksi,
    this.onTekan,
  });

  final String judul;
  final TandaStatus status;
  final List<({IconData ikon, String teks, bool kecil})> barisInfo;
  final List<Widget> chipTambahan;

  /// Rasio 0..1 antara waktu berangkat dan estimasi pulang. Bila `null`,
  /// bilah progres tidak ditampilkan.
  final double? progres;

  /// Bila `true`, bilah progres memakai warna peringatan (D05).
  final bool terlambat;

  final Widget? aksi;
  final VoidCallback? onTekan;

  @override
  Widget build(BuildContext context) {
    final progres = this.progres;
    final aksi = this.aksi;

    return Kartu(
      onTekan: onTekan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.md,
        children: [
          Wrap(
            spacing: Jarak.sm,
            runSpacing: Jarak.xs,
            children: [ChipStatus(status), ...chipTambahan],
          ),
          Text(judul, style: Huruf.titleMd.copyWith(color: Warna.onSurface)),
          for (final baris in barisInfo)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Jarak.xs + 2,
              children: [
                Icon(baris.ikon, size: 18, color: Warna.onSurfaceVariant),
                Expanded(
                  child: Text(
                    baris.teks,
                    style: (baris.kecil ? Huruf.bodySm : Huruf.bodyMd).copyWith(
                      color: Warna.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          if (progres != null)
            BilahProgresPelayaran(progres: progres, terlambat: terlambat),
          ?aksi,
        ],
      ),
    );
  }
}

/// Bilah progres perjalanan antara waktu berangkat dan estimasi pulang.
/// Widget lokal sementara memakai token `ui_kit` saja (usulan komponen
/// `ui_kit`).
class BilahProgresPelayaran extends StatelessWidget {
  const BilahProgresPelayaran({
    super.key,
    required this.progres,
    this.terlambat = false,
  });

  final double progres;
  final bool terlambat;

  @override
  Widget build(BuildContext context) {
    final nilai = progres.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.xs + 2,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Sudut.penuh),
          child: Container(
            height: 8,
            color: Warna.surfaceContainerHigh,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: nilai,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: terlambat ? Warna.warning : Warna.primary,
                  borderRadius: BorderRadius.circular(Sudut.penuh),
                ),
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Berangkat',
              style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
            ),
            Text(
              'Estimasi pulang',
              style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}

/// Menghitung rasio progres perjalanan dari [waktuBerangkat] menuju
/// [estimasiPulang]. Mengembalikan `null` bila rentangnya tidak valid.
double? hitungProgresPelayaran({
  required DateTime? waktuBerangkat,
  required DateTime estimasiPulang,
  DateTime? sekarang,
}) {
  if (waktuBerangkat == null) return null;
  final mulai = waktuBerangkat.toUtc();
  final target = estimasiPulang.toUtc();
  final total = target.difference(mulai).inSeconds;
  if (total <= 0) return null;
  final lewat = (sekarang ?? DateTime.now())
      .toUtc()
      .difference(mulai)
      .inSeconds;
  return (lewat / total).clamp(0.0, 1.0);
}
