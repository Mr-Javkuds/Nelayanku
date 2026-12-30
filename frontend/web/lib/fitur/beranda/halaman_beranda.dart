import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../data/sesi.dart';

/// Beranda sementara. Isinya (ADM-02) dibuat di tugas berikutnya.
class HalamanBeranda extends ConsumerStatefulWidget {
  const HalamanBeranda({super.key});

  @override
  ConsumerState<HalamanBeranda> createState() => _HalamanBerandaState();
}

class _HalamanBerandaState extends ConsumerState<HalamanBeranda> {
  bool _memuat = false;

  Future<void> _keluar() async {
    setState(() => _memuat = true);
    try {
      await ref.read(sesiProvider.notifier).keluar();
    } on GalatSesi catch (galat) {
      if (mounted) tampilkanPesanSingkat(context, galat.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Jarak.lg,
          children: [
            const Text('Beranda', style: Huruf.headlineLg),
            Tombol(
              label: 'Keluar',
              gaya: GayaTombol.kedua,
              ukuran: UkuranTombol.sedang,
              ikon: Ikon.logout,
              memuat: _memuat,
              onTekan: _keluar,
            ),
          ],
        ),
      ),
    );
  }
}
