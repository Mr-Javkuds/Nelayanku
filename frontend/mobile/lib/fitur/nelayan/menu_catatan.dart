import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../perbekalan/perbekalan.dart';

/// Isi tab Catatan (NEL-CAT).
class MenuCatatan extends ConsumerWidget {
  const MenuCatatan({super.key, required this.onBuka});

  /// Dipanggil dengan alamat layar yang dipilih.
  final ValueChanged<String> onBuka;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Saat memuat atau gagal, keterangannya kosong.
    final stok = switch (ref.watch(isiPerbekalanProvider)) {
      AsyncData(:final value) => value.item.where(stokRendah).length,
      _ => 0,
    };

    return ListView(
      children: [
        const _Baris(Ikon.checklist, 'Checklist'),
        _Baris(
          Ikon.inventory2,
          'Perbekalan & Pembelian',
          keterangan: stok > 0 ? '$stok stok rendah' : null,
          onTekan: () => onBuka('/nelayan/perbekalan'),
        ),
        _Baris(
          Ikon.build,
          'Perawatan',
          onTekan: () => onBuka('/nelayan/perawatan'),
        ),
        const _Baris(Ikon.anchor, 'Persinggahan'),
        _Baris(Ikon.payments, 'Biaya', onTekan: () => onBuka('/nelayan/biaya')),
      ],
    );
  }
}

/// Satu baris menu. Tanpa [onTekan] berarti layarnya belum terpasang.
class _Baris extends StatelessWidget {
  const _Baris(this.ikon, this.judul, {this.keterangan, this.onTekan});

  final IconData ikon;
  final String judul;
  final String? keterangan;
  final VoidCallback? onTekan;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 72),
      child: BarisDaftar(
        ikon: ikon,
        judul: judul,
        keterangan: onTekan == null ? 'Belum tersedia' : keterangan,
        onTekan: onTekan,
      ),
    );
  }
}
