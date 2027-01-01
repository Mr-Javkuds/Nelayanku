import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../biaya/biaya.dart' show isiBiayaProvider;
import '../catatan/kerangka_catatan.dart';
import '../perawatan/perawatan.dart' show isiPerawatanProvider;
import '../perbekalan/perbekalan.dart' show isiPerbekalanProvider;
import 'laba_rugi.dart';
import 'rekap_keuangan.dart';

/// Rincian laba/rugi satu pelayaran, hanya baca (NEL-15).
class HalamanLabaRugi extends ConsumerWidget {
  const HalamanLabaRugi({super.key, required this.id, required this.onKembali});

  /// Id lokal pelayaran.
  final String id;
  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(labaRugiProvider(id));
    // Bukan `hasil.value`, yang masih memuat angka akun lama saat memuat.
    final isi = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };

    void muatUlang() => ref
      ..invalidate(isiPerbekalanProvider)
      ..invalidate(isiBiayaProvider)
      ..invalidate(isiPerawatanProvider)
      ..invalidate(labaRugiProvider(id));

    return Scaffold(
      appBar: BarAtas(
        judul: 'Rincian laba/rugi',
        onKembali: onKembali,
        kanan: const [LencanaAntrean()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        // Angka lama tidak ditampilkan bila yang baru gagal dihitung.
        child: isi == null
            ? KeadaanBelumDimuat(
                hasil,
                jumlah: 2,
                tinggi: 118,
                onCobaLagi: muatUlang,
              )
            : _Isi(isi),
      ),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi(this.isi);

  final LabaRugi isi;

  @override
  Widget build(BuildContext context) {
    final (:kode, :status, :keuangan) = isi;
    final (tanda, nada, penjelasan) = switch (status) {
      StatusPelayaran.persiapan || StatusPelayaran.berlayar => (
        'sementara',
        NadaLabel.netral,
        'Angka dihitung sistem dan berubah sampai pelayaran ditutup.',
      ),
      StatusPelayaran.selesai => (
        'final',
        NadaLabel.sukses,
        'Pelayaran sudah ditutup. Angka ini final.',
      ),
      StatusPelayaran.dibatalkan => (
        'dibatalkan',
        NadaLabel.netral,
        'Pelayaran dibatalkan. Angka ini final.',
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        Wrap(
          spacing: Jarak.sm,
          runSpacing: Jarak.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              kode == null
                  ? 'Pelayaran baru · belum sinkron'
                  : 'Pelayaran $kode',
              style: Huruf.labelLg.copyWith(color: Warna.onSurface),
            ),
            ChipLabel(tanda, nada: nada),
          ],
        ),
        if (keuangan.perluDicek) const PeringatanDicek(),
        _Hasil(keuangan),
        RekapKeuangan(keuangan, denganHasil: true),
        BannerPesan(penjelasan),
      ],
    );
  }
}

/// Angka laba atau rugi yang paling menonjol di layar.
class _Hasil extends StatelessWidget {
  const _Hasil(this.keuangan);

  final Keuangan keuangan;

  @override
  Widget build(BuildContext context) {
    final keterangan = keuangan.isFinal ? 'pelayaran ini' : 'sementara';
    final nilai = formatRupiah(keuangan.labaRugi);
    if (keuangan.labaRugi < 0) {
      return KartuAngka(
        ikon: Ikon.trendingDown,
        nilai: nilai,
        label: 'Rugi $keterangan',
        nada: NadaAngka.galat,
      );
    }

    final biaya = keuangan.biayaOperasional + keuangan.biayaPerawatan;
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Jarak.xs,
        children: [
          Text(
            'Laba $keterangan',
            style: Huruf.labelLg.copyWith(color: Warna.onSurfaceVariant),
          ),
          Text(nilai, style: Huruf.displayLgMobile),
          Keterangan(
            'Pendapatan ${formatRupiah(keuangan.pendapatan)} − '
            'Biaya ${formatRupiah(biaya)}',
          ),
        ],
      ),
    );
  }
}
