import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../data/beranda_nelayan_lokal.dart';

/// Kartu ringkasan stok ikan, perbekalan, perawatan terdekat, dan laba
/// sementara untuk Beranda Nelayan (NEL-02, SRS-F12, D05, N07).
class KartuBerandaNelayan extends StatelessWidget {
  const KartuBerandaNelayan({
    super.key,
    required this.data,
    required this.onStok,
    required this.onPerbekalan,
    required this.onPerawatan,
    required this.onKeuangan,
  });

  final DataBerandaNelayan data;
  final VoidCallback onStok;
  final VoidCallback onPerbekalan;
  final VoidCallback onPerawatan;
  final VoidCallback onKeuangan;

  @override
  Widget build(BuildContext context) {
    final tampilStok =
        data.keadaan == KeadaanBeranda.berlayar ||
        data.keadaan == KeadaanBeranda.estimasiTerlewat;
    final rendah = data.perbekalanStokRendah;
    final perawatan = data.perawatanTerdekat;
    final keuangan = data.labaRugi;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.md,
      children: [
        if (tampilStok)
          Kartu(
            onTekan: onStok,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Jarak.xs,
              children: [
                Text('Stok ikan', style: Huruf.titleMd),
                if (data.stokIkan.isEmpty)
                  Text(
                    'Belum ada stok ikan.',
                    style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
                  )
                else
                  for (final satu in data.stokIkan)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(satu.namaIkan, style: Huruf.bodyMd),
                        ),
                        Text(
                          '${formatAngka(satu.stokX100, desimal: 2)} kg',
                          style: Huruf.labelLg,
                        ),
                      ],
                    ),
              ],
            ),
          ),
        Kartu(
          onTekan: onPerbekalan,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Jarak.xs,
            children: [
              Text(
                rendah.isEmpty
                    ? 'Stok perbekalan cukup.'
                    : '${rendah.length} perbekalan stok rendah',
                style: Huruf.titleMd.copyWith(
                  color: rendah.isEmpty ? Warna.onSurface : Warna.warning,
                ),
              ),
              if (rendah.isNotEmpty)
                Text(
                  rendah.map((e) => e.isian.nama).join(', '),
                  style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
                ),
            ],
          ),
        ),
        Kartu(
          onTekan: onPerawatan,
          child: Text(
            perawatan == null
                ? 'Belum ada perawatan terjadwal.'
                : 'Perawatan terdekat: '
                      '${formatTanggal((perawatan.isian.jadwalBerikutnya ?? perawatan.isian.tanggal).toLocal())} '
                      '– ${perawatan.isian.deskripsi}',
            style: Huruf.bodyMd,
          ),
        ),
        if (keuangan != null)
          Kartu(
            onTekan: onKeuangan,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Jarak.xs,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        keuangan.labaRugi < 0
                            ? 'Rugi sementara'
                            : 'Laba sementara',
                        style: Huruf.titleMd,
                      ),
                    ),
                    const ChipLabel('sementara', nada: NadaLabel.peringatan),
                  ],
                ),
                Text(
                  formatRupiah(keuangan.labaRugi),
                  style: Huruf.headlineMd.copyWith(
                    color: keuangan.labaRugi < 0
                        ? Warna.error
                        : Warna.onSurface,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Tombol(
                    label: 'Lihat rincian',
                    gaya: GayaTombol.teks,
                    ukuran: UkuranTombol.sedang,
                    onTekan: onKeuangan,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
