import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../data/database_provider.dart';
import '../fitur/sinkronisasi/halaman_status_sinkronisasi.dart'
    show isiSinkronProvider;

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

    // Didahulukan, karena data ditolak tidak terkirim sebelum diperbaiki.
    if (ref.watch(isiSinkronProvider) case AsyncData(:final value)
        when value.perluDiperbaiki.isNotEmpty) {
      return LencanaSinkron(KeadaanSinkron.gagal, onTekan: buka);
    }
    // Jumlah 0 disembunyikan: belum pasti semua data sudah tersinkron.
    // Hanya AsyncData yang ditampilkan. Saat memuat atau gagal, Riverpod masih
    // menyimpan nilai lama, yang bisa jadi milik akun sebelumnya.
    return switch (ref.watch(jumlahMenungguProvider)) {
      AsyncData(:final value) when value > 0 => LencanaSinkron(
        KeadaanSinkron.menunggu,
        menunggu: value,
        onTekan: buka,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
