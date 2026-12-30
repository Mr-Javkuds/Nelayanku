import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/kerangka_web.dart';

/// Tentang sementara. Isinya (ADM-06) dibuat di tugas berikutnya.
class HalamanTentang extends StatelessWidget {
  const HalamanTentang({super.key});

  @override
  Widget build(BuildContext context) {
    return const IsiHalaman(
      children: [
        Text('Tentang', style: Huruf.headlineLg),
        Text('Halaman ini belum tersedia.', style: Huruf.bodyMd),
      ],
    );
  }
}
