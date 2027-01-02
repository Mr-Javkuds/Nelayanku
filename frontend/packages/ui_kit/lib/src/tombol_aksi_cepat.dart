import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Tombol pintasan aksi di Beranda Nelayan (`QuickAction`).
class TombolAksiCepat extends StatelessWidget {
  const TombolAksiCepat({
    super.key,
    required this.ikon,
    required this.label,
    required this.onTekan,
    this.utama = false,
  });

  final IconData ikon;
  final String label;
  final VoidCallback onTekan;
  final bool utama;

  @override
  Widget build(BuildContext context) {
    final latar = utama ? Warna.primary : Warna.surfaceContainerLowest;
    final warnaIkon = utama ? Warna.onPrimary : Warna.primary;
    final warnaTeks = utama ? Warna.onPrimary : Warna.onSurface;

    return Semantics(
      button: true,
      child: Material(
        color: latar,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sudut.md),
          side: utama
              ? BorderSide.none
              : const BorderSide(color: Warna.outlineVariant),
        ),
        child: InkWell(
          onTap: onTekan,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Sentuh.tombolUtama),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Jarak.lg,
                vertical: Jarak.md,
              ),
              child: Row(
                spacing: Jarak.md,
                children: [
                  Icon(ikon, size: 24, color: warnaIkon),
                  Expanded(
                    child: Text(
                      label,
                      style: Huruf.labelLg.copyWith(color: warnaTeks),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
