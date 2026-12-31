import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../data/sesi.dart';
import '../fitur/akun/tampilan_akun.dart';
import 'rute.dart';

/// Akar web admin.
class Aplikasi extends ConsumerStatefulWidget {
  const Aplikasi({super.key});

  @override
  ConsumerState<Aplikasi> createState() => _AplikasiState();
}

class _AplikasiState extends ConsumerState<Aplikasi> {
  late Future<void> _pemulihan;

  @override
  void initState() {
    super.initState();
    _periksaSesi();
  }

  void _periksaSesi() {
    // Galatnya ditampilkan FutureBuilder, yang baru mendengarkan saat dibangun.
    _pemulihan = ref.read(sesiProvider.notifier).pulihkan()..ignore();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NelayanKU Admin',
      debugShowCheckedModeBanner: false,
      theme: temaTerang(),
      routerConfig: ref.watch(ruterProvider),
      // Rute baru dibuka setelah sesi diperiksa, supaya alamat yang dimuat
      // ulang tidak lebih dulu dialihkan ke halaman masuk.
      builder: (_, isi) => FutureBuilder(
        future: _pemulihan,
        builder: (_, hasil) {
          if (hasil.connectionState != ConnectionState.done) {
            return const _MemeriksaSesi();
          }
          if (!hasil.hasError) return isi!;
          return _GagalMemeriksaSesi(
            pesan: pesanGalat(hasil.error),
            onCobaLagi: () => setState(_periksaSesi),
          );
        },
      ),
    );
  }
}

class _MemeriksaSesi extends StatelessWidget {
  const _MemeriksaSesi();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(semanticsLabel: 'Sedang memuat'),
      ),
    );
  }
}

class _GagalMemeriksaSesi extends StatelessWidget {
  const _GagalMemeriksaSesi({required this.pesan, required this.onCobaLagi});

  final String pesan;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Jarak.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: KeadaanGalat(isi: pesan, onCobaLagi: onCobaLagi),
          ),
        ),
      ),
    );
  }
}
