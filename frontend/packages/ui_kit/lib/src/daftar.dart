import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'ikon.dart';
import 'kartu.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Satu baris daftar. Panah tampil bila [onTekan] diisi.
class BarisDaftar extends StatelessWidget {
  const BarisDaftar({
    super.key,
    required this.judul,
    this.barisJudul,
    this.keterangan,
    this.ikon,
    this.warnaIkon = Warna.onSurfaceVariant,
    this.nilai,
    this.kanan,
    this.onTekan,
  });

  final String judul;

  /// Batas baris judul. Sisanya dipotong. Kosong berarti tampil semua.
  final int? barisJudul;
  final String? keterangan;
  final IconData? ikon;

  /// Warna gambar ikonnya saja. Lingkaran di belakangnya tetap abu-abu.
  final Color warnaIkon;

  /// Tulisan di kanan, misalnya jumlah rupiah.
  final String? nilai;

  /// Isi lain di kanan, misalnya chip atau sakelar.
  final Widget? kanan;
  final VoidCallback? onTekan;

  @override
  Widget build(BuildContext context) {
    final keterangan = this.keterangan;
    final nilai = this.nilai;
    // Bila huruf di HP dibesarkan, nilai turun ke bawah judul supaya
    // keduanya tidak berebut tempat.
    final hurufBesar = MediaQuery.textScalerOf(context).scale(10) > 13;

    return InkWell(
      onTap: onTekan,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Jarak.lg,
            vertical: Jarak.md,
          ),
          child: Row(
            spacing: Jarak.lg,
            children: [
              if (ikon != null)
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Warna.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(ikon, size: 20, color: warnaIkon),
                ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      judul,
                      maxLines: barisJudul,
                      overflow: barisJudul == null
                          ? null
                          : TextOverflow.ellipsis,
                      style: Huruf.titleMd,
                    ),
                    if (keterangan != null)
                      Text(
                        keterangan,
                        style: Huruf.bodySm.copyWith(
                          color: Warna.onSurfaceVariant,
                        ),
                      ),
                    if (nilai != null && hurufBesar)
                      Text(nilai, style: Huruf.labelLg),
                  ],
                ),
              ),
              if (nilai != null && !hurufBesar)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    nilai,
                    textAlign: TextAlign.end,
                    style: Huruf.labelLg,
                  ),
                ),
              ?kanan,
              if (onTekan != null)
                const Icon(
                  Ikon.chevronRight,
                  size: 20,
                  color: Warna.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu berisi beberapa baris dengan garis pemisah di antaranya.
class KartuDaftar extends StatelessWidget {
  const KartuDaftar({super.key, required this.baris});

  final List<Widget> baris;

  @override
  Widget build(BuildContext context) {
    return Kartu(
      jarakDalam: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (urutan, isi) in baris.indexed) ...[
            if (urutan > 0)
              const Divider(height: 1, color: Warna.outlineVariant),
            isi,
          ],
        ],
      ),
    );
  }
}

/// Label dan nilai di [KartuRekap].
typedef BarisRekap = ({String label, String nilai});

/// Kartu rekap: beberapa baris label dan nilai, lalu garis dan total.
class KartuRekap extends StatelessWidget {
  const KartuRekap({
    super.key,
    this.judul,
    required this.baris,
    this.total,
    this.warnaTotal = Warna.onSurface,
  });

  final String? judul;
  final List<BarisRekap> baris;
  final BarisRekap? total;

  /// Misalnya [Warna.success] untuk laba dan [Warna.error] untuk rugi.
  final Color warnaTotal;

  @override
  Widget build(BuildContext context) {
    final judul = this.judul;
    final total = this.total;

    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.sm,
        children: [
          if (judul != null) Text(judul, style: Huruf.titleMd),
          for (final isi in baris)
            _barisRekap(isi, Huruf.bodyMd, Huruf.labelLg),
          if (total != null) ...[
            const Divider(height: 1, color: Warna.outlineVariant),
            _barisRekap(
              total,
              Huruf.labelLg,
              Huruf.titleMd.copyWith(color: warnaTotal),
            ),
          ],
        ],
      ),
    );
  }

  Widget _barisRekap(BarisRekap isi, TextStyle gayaLabel, TextStyle gayaNilai) {
    // Nilai turun ke baris baru bila tidak muat di samping labelnya.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Jarak.sm,
      children: [
        Text(
          isi.label,
          style: gayaLabel.copyWith(color: Warna.onSurfaceVariant),
        ),
        Text(isi.nilai, style: gayaNilai),
      ],
    );
  }
}
