import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'tombol.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Kotak dialog konfirmasi.
///
/// Untuk pertanyaan biasa cukup panggil [tanyaKonfirmasi]. Pakai kelas ini
/// langsung bila dialognya punya isian sendiri di [tambahan].
class DialogKonfirmasi extends StatelessWidget {
  const DialogKonfirmasi({
    super.key,
    required this.judul,
    required this.isi,
    required this.labelSetuju,
    required this.onSetuju,
    this.labelBatal = 'Kembali',
    this.onBatal,
    this.bahaya = false,
    this.tambahan,
  });

  final String judul;
  final String isi;
  final String labelSetuju;
  final VoidCallback? onSetuju;
  final String labelBatal;

  /// Bila kosong, tombol batal tidak tampil.
  final VoidCallback? onBatal;

  /// Tombol setuju menjadi merah, untuk aksi yang tidak bisa dibatalkan.
  final bool bahaya;
  final Widget? tambahan;

  @override
  Widget build(BuildContext context) {
    final tambahan = this.tambahan;

    return Dialog(
      backgroundColor: Warna.surfaceContainerLowest,
      insetPadding: const EdgeInsets.all(Jarak.xl),
      constraints: const BoxConstraints(maxWidth: 312),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sudut.xl),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Jarak.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.lg,
          children: [
            Text(judul, style: Huruf.headlineMd),
            Text(
              isi,
              style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
            ),
            ?tambahan,
            // Tombol turun ke baris baru bila tidak muat berdampingan.
            Wrap(
              alignment: WrapAlignment.end,
              spacing: Jarak.xs,
              runSpacing: Jarak.sm,
              children: [
                if (onBatal != null)
                  Tombol(
                    label: labelBatal,
                    gaya: GayaTombol.teks,
                    ukuran: UkuranTombol.sedang,
                    onTekan: onBatal,
                  ),
                Tombol(
                  label: labelSetuju,
                  gaya: bahaya ? GayaTombol.bahaya : GayaTombol.utama,
                  ukuran: UkuranTombol.sedang,
                  onTekan: onSetuju,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Menanyakan konfirmasi. Hasilnya `true` hanya bila tombol setuju ditekan;
/// menutup dialog dengan cara lain dianggap batal.
Future<bool> tanyaKonfirmasi(
  BuildContext context, {
  required String judul,
  required String isi,
  required String labelSetuju,
  String labelBatal = 'Kembali',
  bool bahaya = false,
}) async {
  final setuju = await showDialog<bool>(
    context: context,
    builder: (context) => DialogKonfirmasi(
      judul: judul,
      isi: isi,
      labelSetuju: labelSetuju,
      labelBatal: labelBatal,
      bahaya: bahaya,
      onSetuju: () => Navigator.pop(context, true),
      onBatal: () => Navigator.pop(context, false),
    ),
  );
  return setuju ?? false;
}
