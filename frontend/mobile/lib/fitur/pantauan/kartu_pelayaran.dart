import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'pantauan.dart';

/// Ringkasan satu pelayaran di daftar.
class KartuPelayaran extends StatelessWidget {
  const KartuPelayaran(
    this.pelayaran, {
    super.key,
    required this.sekarang,
    this.namaNakhoda,
    required this.onTekan,
  });

  final Pelayaran pelayaran;
  final DateTime sekarang;
  final String? namaNakhoda;
  final VoidCallback onTekan;

  @override
  Widget build(BuildContext context) {
    final (utama, kedua) = _tulisan();
    final terlambat = pelayaran.terlambat;
    final berangkat = pelayaran.waktuBerangkat;
    final warnaUtama = terlambat ? Warna.warning : Warna.onSurfaceVariant;

    return Kartu(
      onTekan: onTekan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.sm,
        children: [
          TandaPelayaran(pelayaran),
          Text('Pelayaran ${pelayaran.kode}', style: Huruf.titleMd),
          _BarisIkon(
            terlambat ? Ikon.schedule : Ikon.event,
            utama,
            gaya: Huruf.bodyMd.copyWith(color: warnaUtama),
          ),
          _BarisIkon(
            Ikon.directionsBoat,
            kedua,
            gaya: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
          ),
          if (pelayaran.status == StatusPelayaran.berlayar && berangkat != null)
            _Kemajuan(
              nilai: terlambat
                  ? 1
                  : kemajuanPelayaran(
                      berangkat: berangkat,
                      estimasi: pelayaran.estimasiPulang,
                      sekarang: sekarang,
                    ),
              terlambat: terlambat,
            ),
        ],
      ),
    );
  }

  (String, String) _tulisan() {
    final rencana =
        'Rencana berangkat ${formatTanggal(pelayaran.rencanaBerangkat)}';
    final berangkat = switch (pelayaran.waktuBerangkat) {
      final waktu? => 'Berangkat ${formatTanggalJam(waktu.toLocal())}',
      null => rencana,
    };
    switch (pelayaran.status) {
      case StatusPelayaran.persiapan || StatusPelayaran.berlayar:
        final estimasi = pelayaran.estimasiPulang.toLocal();
        final sisa = tulisSisaHari(sisaHari(estimasi, sekarang));
        return (
          'Estimasi pulang ${formatTanggal(estimasi)} · $sisa',
          [
            berangkat,
            if (namaNakhoda case final nama?) 'Nakhoda $nama',
          ].join(' · '),
        );
      case StatusPelayaran.selesai:
        final pulang = pelayaran.waktuPulangAktual;
        return (
          pulang == null
              ? 'Sudah pulang'
              : 'Pulang ${formatTanggal(pulang.toLocal())}',
          berangkat,
        );
      case StatusPelayaran.dibatalkan:
        return ('Dibatalkan sebelum berangkat', rencana);
    }
  }
}

/// Status pelayaran beserta tanda lain di sampingnya.
class TandaPelayaran extends StatelessWidget {
  const TandaPelayaran(this.pelayaran, {super.key, this.hanyaBaca = false});

  final Pelayaran pelayaran;

  /// Tampilkan `hanya-baca` walau pelayarannya masih aktif.
  final bool hanyaBaca;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Jarak.sm,
      runSpacing: Jarak.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ChipStatus(pelayaran.status.tanda),
        // Bukan status pelayaran, jadi tampil terpisah (D09).
        if (pelayaran.terlambat) const ChipStatus(TandaStatus.terlambat),
        if (hanyaBaca || !pelayaran.status.aktif)
          const ChipLabel('hanya-baca', nada: NadaLabel.info),
      ],
    );
  }
}

class _BarisIkon extends StatelessWidget {
  const _BarisIkon(this.ikon, this.tulisan, {required this.gaya});

  final IconData ikon;
  final String tulisan;
  final TextStyle gaya;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: Jarak.sm,
      children: [
        Icon(ikon, size: 18, color: gaya.color),
        Expanded(child: Text(tulisan, style: gaya)),
      ],
    );
  }
}

/// Batang dari waktu berangkat sampai estimasi pulang.
class _Kemajuan extends StatelessWidget {
  const _Kemajuan({required this.nilai, required this.terlambat});

  final double nilai;
  final bool terlambat;

  @override
  Widget build(BuildContext context) {
    final gaya = Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant);

    // Isinya sudah disebut di tulisan atasnya.
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.xs,
        children: [
          LinearProgressIndicator(
            value: nilai,
            minHeight: 8,
            color: terlambat ? Warna.warning : Warna.primary,
            backgroundColor: Warna.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(Sudut.penuh),
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: Jarak.sm,
            children: [
              Text('Berangkat', style: gaya),
              if (terlambat)
                Text(
                  'Lewat estimasi',
                  style: gaya.copyWith(color: Warna.warning),
                ),
              Text('Estimasi pulang', style: gaya),
            ],
          ),
        ],
      ),
    );
  }
}
