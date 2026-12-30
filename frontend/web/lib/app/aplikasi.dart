import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../data/sesi.dart';
import 'rute.dart';

/// Akar web admin.
class Aplikasi extends ConsumerStatefulWidget {
  const Aplikasi({super.key});

  @override
  ConsumerState<Aplikasi> createState() => _AplikasiState();
}

class _AplikasiState extends ConsumerState<Aplikasi> {
  late final Future<void> _pemulihan;

  @override
  void initState() {
    super.initState();
    _pemulihan = ref.read(sesiProvider.notifier).pulihkan();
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
        builder: (_, hasil) => hasil.connectionState == ConnectionState.done
            ? isi!
            : const _MemeriksaSesi(),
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
