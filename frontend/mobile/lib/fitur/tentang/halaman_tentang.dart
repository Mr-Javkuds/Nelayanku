import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/peran.dart';
import '../../app/sesi_provider.dart';
import '../../data/database_provider.dart';

/// Layar Tentang dan batas fungsi aplikasi (NEL-19, PGL-12, D05).
class HalamanTentang extends ConsumerWidget {
  const HalamanTentang({
    super.key,
    this.onKembali,
    this.peran,
    this.jumlahAntrean,
  });

  final VoidCallback? onKembali;

  /// Bila `null`, dibaca dari [peranProvider].
  final Peran? peran;

  /// Jumlah antrean belum terkirim (khusus Nelayan). Bila `null`, dibaca dari
  /// [isiSinkronProvider].
  final int? jumlahAntrean;

  /// Sama dengan `version` di `pubspec.yaml`, tanpa nomor build.
  static const versi = '1.0.0';

  static const batasFungsi =
      'NelayanKU adalah alat bantu administrasi. Aplikasi ini:\n'
      '• bukan pelacak GPS\n'
      '• tidak mendeteksi darurat\n'
      '• tidak menjamin keselamatan\n'
      '• bukan pengganti logbook atau pelaporan resmi';

  int _hitungAntrean(WidgetRef ref, Peran? peranAktif) {
    if (peranAktif != Peran.nelayan) return 0;
    if (jumlahAntrean != null) return jumlahAntrean!;
    return switch (ref.watch(isiSinkronProvider)) {
      AsyncData(:final value) =>
        value.belumTerkirim.values.fold(0, (total, n) => total + n) +
            value.perluDiperbaiki.length,
      _ => 0,
    };
  }

  Future<void> _keluar(BuildContext context, WidgetRef ref, int antrean) async {
    if (antrean > 0) {
      final setuju = await tanyaKonfirmasi(
        context,
        judul: 'Keluar dari akun?',
        isi:
            'Masih ada $antrean data belum terkirim. '
            'Keluar sekarang dapat menunda pengiriman.',
        labelSetuju: 'Keluar',
        bahaya: true,
      );
      if (!setuju || !context.mounted) return;
    }
    await ref.read(sesiProvider.notifier).keluar();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final antrean = _hitungAntrean(ref, peran ?? ref.watch(peranProvider));
    final logo = Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Warna.primary,
        borderRadius: BorderRadius.circular(Sudut.xl),
      ),
      child: const Icon(Ikon.sailing, size: 40, color: Warna.onPrimary),
    );
    return Scaffold(
      appBar: BarAtas(judul: 'Tentang', onKembali: onKembali),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Jarak.tepiLayar),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.lg,
          children: [
            Center(child: logo),
            Text(
              'NelayanKU',
              textAlign: TextAlign.center,
              style: Huruf.headlineLg.copyWith(color: Warna.primary),
            ),
            Text(
              'Versi $versi',
              textAlign: TextAlign.center,
              style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
            ),
            const BannerPesan(batasFungsi),
            Tombol(
              label: 'Keluar',
              gaya: GayaTombol.bahaya,
              ukuran: UkuranTombol.sedang,
              onTekan: () => _keluar(context, ref, antrean),
            ),
          ],
        ),
      ),
    );
  }
}
