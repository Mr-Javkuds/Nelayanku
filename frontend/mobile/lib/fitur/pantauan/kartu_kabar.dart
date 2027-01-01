import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';

/// Catatan terbaru dari Nelayan dan kapan datanya diterima.
class KartuKabar extends StatelessWidget {
  const KartuKabar(
    this.kabar, {
    super.key,
    required this.sinkronTerakhir,
    this.hariTanpaData = 0,
  });

  /// Kosong bila belum ada catatan.
  final String? kabar;

  /// Kapan data terakhir diterima dari HP Nelayan (UTC).
  final DateTime? sinkronTerakhir;

  /// Nilai 0 berarti keterangannya tidak tampil.
  final int hariTanpaData;

  @override
  Widget build(BuildContext context) {
    final diterima = sinkronTerakhir;

    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.sm,
        children: [
          const Row(
            spacing: Jarak.sm,
            children: [
              Icon(Ikon.campaign, size: 20, color: Warna.primary),
              Expanded(child: Text('Kabar terakhir', style: Huruf.titleMd)),
            ],
          ),
          Text(kabar ?? 'Belum ada catatan.', style: Huruf.bodyMd),
          if (hariTanpaData > 0)
            Text(
              'Belum ada data baru sejak $hariTanpaData hari.',
              style: Huruf.bodyMd,
            ),
          Keterangan(
            diterima == null
                ? 'Belum ada data dari HP nelayan'
                : 'Data terakhir diterima '
                      '${formatTanggalJam(diterima.toLocal())}',
          ),
        ],
      ),
    );
  }
}
