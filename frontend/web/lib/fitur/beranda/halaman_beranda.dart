import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/kerangka_web.dart';

/// Beranda sementara. Isinya (ADM-02) dibuat di tugas berikutnya.
class HalamanBeranda extends StatelessWidget {
  const HalamanBeranda({super.key});

  @override
  Widget build(BuildContext context) {
    return const IsiHalaman(
      children: [
        Text('Beranda', style: Huruf.headlineLg),
        Text('Halaman ini belum tersedia.', style: Huruf.bodyMd),
      ],
    );
  }
}
