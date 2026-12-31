import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../catatan/kerangka_catatan.dart';
import 'perbekalan.dart';

export '../catatan/kerangka_catatan.dart';

/// Pengganti isi layar selama data perbekalan belum ada.
class BelumDimuat extends ConsumerWidget {
  const BelumDimuat({super.key, this.jumlah = 4});

  final int jumlah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return KeadaanBelumDimuat(
      ref.watch(isiPerbekalanProvider),
      jumlah: jumlah,
      onCobaLagi: () => ref.invalidate(isiPerbekalanProvider),
    );
  }
}

/// Menyimpan perbekalan, lalu memuat ulang daftarnya.
mixin PenyimpanPerbekalan<T extends ConsumerStatefulWidget>
    on PenyimpanCatatan<T> {
  Future<bool> simpan(Future<void> Function(LayananPerbekalan) aksi) =>
      simpanCatatan((wadah) async {
        await aksi(wadah.read(layananPerbekalanProvider));
        wadah.invalidate(isiPerbekalanProvider);
      });
}
