import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'pantauan.dart';

/// Menu bawah Pengelola dengan jumlah kapal terlambat di tab Terlambat.
class MenuPengelola extends ConsumerWidget {
  const MenuPengelola({super.key, required this.aktif, required this.onPilih});

  static const tabTerlambat = 2;
  static const tabLaporan = 3;
  static const tabKapal = 4;

  final int aktif;
  final ValueChanged<int> onPilih;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daftar = ref.watch(daftarKapalProvider);
    // Hanya AsyncData selesai muat, agar lencana akun lama tidak tampil.
    final kapal = switch (daftar) {
      AsyncData(:final value) when !daftar.isLoading => value,
      _ => const <KapalSaya>[],
    };
    final terlambat = kapal.where((satu) => satu.terlambat).length;

    return MenuBawah(
      tujuan: [
        for (final (urutan, tujuan) in TujuanMenu.pengelola.indexed)
          TujuanMenu(
            ikon: tujuan.ikon,
            label: tujuan.label,
            angka: urutan == tabTerlambat ? terlambat : 0,
          ),
      ],
      aktif: aktif,
      onPilih: onPilih,
    );
  }
}
