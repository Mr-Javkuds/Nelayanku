import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/kerangka_web.dart';

/// Batas fungsi aplikasi (D05) dan versi web admin (ADM-06).
class HalamanTentang extends StatelessWidget {
  const HalamanTentang({super.key});

  /// Sama dengan `version` di `pubspec.yaml`, tanpa nomor build.
  static const versi = '1.0.0';

  static const batasFungsi =
      'NelayanKU adalah alat bantu administrasi. Aplikasi ini:\n'
      '• bukan pelacak GPS posisi kapal\n'
      '• tidak mendeteksi keadaan darurat\n'
      '• tidak menjamin keselamatan kapal dan awak\n'
      '• bukan pengganti logbook atau pelaporan resmi';

  @override
  Widget build(BuildContext context) {
    return IsiHalaman(
      children: [
        const Text('Tentang', style: Huruf.headlineLg),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: const BannerPesan(batasFungsi),
          ),
        ),
        Text(
          'Web Admin $versi',
          style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
        ),
      ],
    );
  }
}
