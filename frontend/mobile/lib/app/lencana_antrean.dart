import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../data/database_provider.dart';

/// Alamat tab Sinkron (NEL-16).
const String ruteSinkron = '/nelayan/sinkron';

/// Lencana jumlah data menunggu sinkron untuk `BarAtas(kanan: ...)` (SRS-F16).
/// Berubah menjadi "Gagal sinkron" bila ada data yang ditolak server.
/// Bila ditekan, membuka tab Sinkron.
class LencanaAntrean extends ConsumerWidget {
  const LencanaAntrean({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void buka() => context.go(ruteSinkron);

    // Hanya AsyncData yang ditampilkan. Saat memuat atau gagal, Riverpod masih
    // menyimpan nilai lama, yang bisa jadi milik akun sebelumnya.
    final isi = switch (ref.watch(isiSinkronProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (isi == null) return const SizedBox.shrink();
    // Didahulukan, karena data ditolak tidak terkirim sebelum diperbaiki.
    if (isi.perluDiperbaiki.isNotEmpty) {
      return LencanaSinkron(KeadaanSinkron.gagal, onTekan: buka);
    }
    final menunggu = isi.belumTerkirim.values.fold(0, (total, n) => total + n);
    // Jumlah 0 disembunyikan: belum pasti semua data sudah tersinkron.
    if (menunggu == 0) return const SizedBox.shrink();
    return LencanaSinkron(
      KeadaanSinkron.menunggu,
      menunggu: menunggu,
      onTekan: buka,
    );
  }
}
