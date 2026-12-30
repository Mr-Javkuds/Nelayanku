import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'ikon.dart';
import 'ukuran.dart';
import 'warna.dart';

enum NadaBanner {
  info(
    Ikon.info,
    latar: Warna.infoContainer,
    tulisan: Warna.onSurface,
    warnaIkon: Warna.onSurfaceVariant,
    warnaAksi: Warna.primary,
  ),
  sukses(
    Ikon.checkCircle,
    latar: Warna.successContainer,
    tulisan: Warna.success,
    warnaIkon: Warna.success,
    warnaAksi: Warna.success,
  ),
  peringatan(
    Ikon.schedule,
    latar: Warna.warningContainer,
    tulisan: Warna.warning,
    warnaIkon: Warna.warning,
    warnaAksi: Warna.warning,
  ),
  galat(
    Ikon.error,
    latar: Warna.errorContainer,
    tulisan: Warna.onErrorContainer,
    warnaIkon: Warna.onErrorContainer,
    warnaAksi: Warna.onErrorContainer,
  );

  const NadaBanner(
    this.ikon, {
    required this.latar,
    required this.tulisan,
    required this.warnaIkon,
    required this.warnaAksi,
  });

  final IconData ikon;
  final Color latar;
  final Color tulisan;
  final Color warnaIkon;
  final Color warnaAksi;
}

/// Pesan yang menetap di dalam layar.
///
/// Bila [onAksi] diisi, seluruh banner bisa ditekan, bukan hanya tulisan
/// [aksi] yang tingginya di bawah 48.
class BannerPesan extends StatelessWidget {
  const BannerPesan(
    this.pesan, {
    super.key,
    this.nada = NadaBanner.info,
    this.ikon,
    this.aksi,
    this.onAksi,
  }) : assert((aksi == null) == (onAksi == null));

  final String pesan;
  final NadaBanner nada;

  /// Pengganti ikon bawaan [nada].
  final IconData? ikon;
  final String? aksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    final aksi = this.aksi;

    return Semantics(
      container: true,
      button: onAksi != null,
      child: Material(
        color: nada.latar,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(Sudut.md),
        child: InkWell(
          onTap: onAksi,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Jarak.lg,
              vertical: Jarak.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Jarak.md,
              children: [
                Icon(ikon ?? nada.ikon, size: 20, color: nada.warnaIkon),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Jarak.xs,
                    children: [
                      Text(
                        pesan,
                        style: Huruf.bodyMd.copyWith(color: nada.tulisan),
                      ),
                      if (aksi != null)
                        Text(
                          aksi,
                          style: Huruf.labelLg.copyWith(color: nada.warnaAksi),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pernyataan batas fungsi aplikasi yang wajib tampil di Beranda (D05).
class BannerBatasFungsi extends StatelessWidget {
  const BannerBatasFungsi({super.key});

  static const teks = 'Aplikasi ini alat bantu administrasi, bukan GPS.';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Jarak.md,
        vertical: Jarak.sm,
      ),
      decoration: BoxDecoration(
        color: Warna.infoContainer,
        borderRadius: BorderRadius.circular(Sudut.dasar),
        border: Border.all(color: Warna.outlineVariant),
      ),
      child: Row(
        spacing: Jarak.sm,
        children: [
          const Icon(Ikon.info, size: 18, color: Warna.onSurfaceVariant),
          Expanded(
            child: Text(
              teks,
              style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pesan singkat di bawah layar yang hilang sendiri, misalnya `Tersimpan`.
void tampilkanPesanSingkat(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Warna.inverseSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sudut.dasar),
        ),
        content: Text(
          pesan,
          style: Huruf.bodyMd.copyWith(color: Warna.inverseOnSurface),
        ),
      ),
    );
}
