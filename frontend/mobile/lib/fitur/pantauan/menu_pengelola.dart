import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'pantauan.dart';

/// Menu bawah Pengelola dengan jumlah kapal terlambat di tab Terlambat.
class MenuPengelola extends ConsumerWidget {
  const MenuPengelola({super.key, required this.aktif, required this.onPilih});

  static const tabTerlambat = 2;

  final int aktif;
  final ValueChanged<int> onPilih;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kapal = ref.watch(daftarKapalProvider).value ?? const <KapalSaya>[];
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
