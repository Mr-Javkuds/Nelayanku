import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../data/database_provider.dart';

/// Lencana jumlah data menunggu sinkron untuk `BarAtas(kanan: ...)` (SRS-F16).
class LencanaAntrean extends ConsumerWidget {
  const LencanaAntrean({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Jumlah 0 disembunyikan: belum pasti semua data sudah tersinkron.
    // Hanya AsyncData yang ditampilkan. Saat memuat atau gagal, Riverpod masih
    // menyimpan nilai lama, yang bisa jadi milik akun sebelumnya.
    return switch (ref.watch(jumlahMenungguProvider)) {
      AsyncData(:final value) when value > 0 => Padding(
        padding: const EdgeInsets.only(right: Jarak.tepiLayar),
        child: LencanaSinkron(KeadaanSinkron.menunggu, menunggu: value),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
