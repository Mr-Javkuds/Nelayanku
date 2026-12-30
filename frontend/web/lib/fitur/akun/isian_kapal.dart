import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../data/akun.dart';
import 'tampilan_akun.dart';

/// Pilihan kapal untuk akun Nelayan, termasuk saat dimuat dan saat gagal.
class IsianKapal extends ConsumerWidget {
  const IsianKapal({
    super.key,
    required this.nilai,
    required this.onPilih,
    this.kecuali,
    this.bantuan,
    this.galat,
    this.aktif = true,
  });

  /// Id kapal yang dipilih.
  final String? nilai;
  final ValueChanged<String> onPilih;

  /// Id kapal yang tidak ditawarkan.
  final String? kecuali;
  final String? bantuan;
  final String? galat;
  final bool aktif;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(pilihanKapalProvider);
    final semua = hasil.value;

    if (semua == null) {
      if (hasil.isLoading) return const KeadaanMemuat(jumlah: 1, tinggi: 78);
      return BannerPesan(
        pesanGalat(hasil.error),
        nada: NadaBanner.galat,
        aksi: 'Coba lagi',
        onAksi: () => ref.invalidate(pilihanKapalProvider),
      );
    }

    return IsianPilihan<String>(
      label: 'Kapal',
      wajib: true,
      petunjuk: 'Pilih kapal',
      nilai: nilai,
      pilihan: {
        for (final kapal in semua)
          if (kapal.id != kecuali)
            kapal.id: '${kapal.nama} – ${kapal.namaPengelola}',
      },
      bantuan: bantuan,
      galat: galat,
      aktif: aktif,
      onPilih: onPilih,
    );
  }
}
