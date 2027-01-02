import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../data/beranda_nelayan_lokal.dart';

/// Tombol pintasan aksi di Beranda Nelayan (`QuickAction`). Disusun sementara
/// secara lokal memakai token `ui_kit` saja (usulan komponen `ui_kit`).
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

/// Kartu sorotan keuangan ringkas di Beranda Nelayan (`Card/Sorotan`).
/// Disusun sementara secara lokal memakai token `ui_kit` saja (usulan
/// komponen `ui_kit`).
class KartuSorotanKeuangan extends StatelessWidget {
  const KartuSorotanKeuangan({
    super.key,
    required this.nilai,
    required this.onLihatRincian,
  });

  final int nilai;
  final VoidCallback onLihatRincian;

  @override
  Widget build(BuildContext context) {
    final rugi = nilai < 0;

    return Kartu(
      onTekan: onLihatRincian,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Jarak.sm,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  rugi ? 'Rugi sementara' : 'Laba sementara',
                  style: Huruf.labelLg.copyWith(color: Warna.onSurfaceVariant),
                ),
              ),
              const ChipLabel('sementara', nada: NadaLabel.netral),
            ],
          ),
          Text(
            formatRupiah(nilai),
            style: Huruf.displayLgMobile.copyWith(
              color: rugi ? Warna.error : Warna.onSurface,
            ),
          ),
          Text(
            'Dihitung otomatis dari catatan pelayaran ini',
            style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Jarak.xs,
            children: [
              Text(
                'Lihat rincian',
                style: Huruf.labelLg.copyWith(color: Warna.primary),
              ),
              const Icon(Ikon.chevronRight, size: 18, color: Warna.primary),
            ],
          ),
        ],
      ),
    );
  }
}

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
    final totalStokX100 = data.stokIkan.fold<int>(
      0,
      (jumlah, item) => jumlah + item.stokX100,
    );
    final adaPeringatan = rendah.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        if (tampilStok)
          Kartu(
            onTekan: onStok,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Jarak.sm,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Stok ikan di kapal',
                        style: Huruf.titleMd.copyWith(color: Warna.onSurface),
                      ),
                    ),
                    if (data.stokIkan.isNotEmpty)
                      Text(
                        '${formatAngka(totalStokX100, desimal: 2)} kg',
                        style: Huruf.labelLg.copyWith(color: Warna.primary),
                      ),
                  ],
                ),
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
                          child: Text(
                            satu.namaIkan,
                            style: Huruf.bodyMd.copyWith(
                              color: Warna.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Text(
                          '${formatAngka(satu.stokX100, desimal: 2)} kg',
                          style: Huruf.labelLg.copyWith(color: Warna.onSurface),
                        ),
                      ],
                    ),
              ],
            ),
          ),
        // Satu kartu stat gabungan (perbekalan stok rendah + perawatan
        // terdekat) sesuai Figma, dengan area ketuk terpisah untuk masing-
        // masing tujuan.
        Material(
          color: adaPeringatan
              ? Warna.warningContainer
              : Warna.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.circular(Sudut.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: onPerbekalan,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Jarak.lg,
                    Jarak.lg,
                    Jarak.lg,
                    Jarak.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Jarak.xs,
                    children: [
                      Icon(
                        adaPeringatan ? Ikon.warning : Ikon.inventory2,
                        size: 20,
                        color: adaPeringatan ? Warna.warning : Warna.onSurface,
                      ),
                      Text(
                        adaPeringatan
                            ? '${rendah.length} perbekalan stok rendah'
                            : 'Stok perbekalan cukup.',
                        style: Huruf.headlineMd.copyWith(
                          color: adaPeringatan
                              ? Warna.warning
                              : Warna.onSurface,
                        ),
                      ),
                      if (adaPeringatan)
                        Text(
                          rendah.map((e) => e.isian.nama).join(', '),
                          style: Huruf.bodySm.copyWith(
                            color: Warna.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: onPerawatan,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Jarak.lg,
                    Jarak.xs,
                    Jarak.lg,
                    Jarak.lg,
                  ),
                  child: Text(
                    perawatan == null
                        ? 'Belum ada perawatan terjadwal.'
                        : 'Perawatan terdekat: '
                              '${formatTanggal((perawatan.isian.jadwalBerikutnya ?? perawatan.isian.tanggal).toLocal())} '
                              '– ${perawatan.isian.deskripsi}',
                    style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (keuangan != null)
          KartuSorotanKeuangan(
            nilai: keuangan.labaRugi,
            onLihatRincian: onKeuangan,
          ),
      ],
    );
  }
}
