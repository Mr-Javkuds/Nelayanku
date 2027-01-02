import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../checklist/checklist.dart';
import '../pelayaran/halaman_pelayaran.dart';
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

    final daftar = switch (ref.watch(daftarPelayaranProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final aktif = daftar?.where((p) => bacaStatus(p).aktif).firstOrNull;
    final item = aktif == null
        ? null
        : ref.watch(itemChecklistProvider(aktif.idLokal));
    final belumSiap = switch (item) {
      AsyncData(:final value) => jumlahBelumSiap(value),
      _ => 0,
    };

    return ListView(
      children: [
        if (aktif != null)
          _Baris(
            Ikon.checklist,
            'Checklist',
            keterangan: belumSiap > 0 ? '$belumSiap item belum siap' : null,
            onTekan: () =>
                onBuka('/nelayan/pelayaran/${aktif.idLokal}/checklist'),
          )
        else
          _Baris(
            Ikon.checklist,
            'Checklist',
            // Daftar yang belum terbaca tidak berarti pelayarannya tidak ada.
            keterangan: daftar == null ? '' : 'Belum ada pelayaran aktif',
          ),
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
        if (aktif != null)
          _Baris(
            Ikon.anchor,
            'Persinggahan',
            onTekan: () =>
                onBuka('/nelayan/pelayaran/${aktif.idLokal}/persinggahan'),
          )
        else
          _Baris(
            Ikon.anchor,
            'Persinggahan',
            keterangan: daftar == null ? '' : 'Belum ada pelayaran aktif',
          ),
        _Baris(Ikon.payments, 'Biaya', onTekan: () => onBuka('/nelayan/biaya')),
      ],
    );
  }
}

/// Satu baris menu. Tanpa [onTekan] dan [keterangan] berarti layarnya belum
/// terpasang.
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
        keterangan: keterangan ?? (onTekan == null ? 'Belum tersedia' : null),
        onTekan: onTekan,
      ),
    );
  }
}
