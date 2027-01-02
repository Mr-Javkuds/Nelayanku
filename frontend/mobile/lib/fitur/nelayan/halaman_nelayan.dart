import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';

/// Kerangka tab Nelayan: judul, lencana sinkron, dan menu bawah. Tab yang
/// layarnya belum ada tidak diberi [isi].
class HalamanNelayan extends StatelessWidget {
  const HalamanNelayan({
    super.key,
    required this.judul,
    required this.tabAktif,
    required this.onPilihTab,
    this.isi,
    this.onProfilKapal,
    this.onAkunSaya,
    this.onTentang,
  });

  final String judul;
  final int tabAktif;
  final ValueChanged<int> onPilihTab;
  final Widget? isi;

  /// Bila diisi, bilah atas punya ikon menu. Hanya dipakai di Beranda.
  final VoidCallback? onProfilKapal;

  /// Bila diisi, menu bilah atas menampilkan tautan Akun saya (NEL-18).
  final VoidCallback? onAkunSaya;

  /// Bila diisi, menu bilah atas menampilkan tautan Tentang (NEL-19).
  final VoidCallback? onTentang;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarAtas(
        judul: judul,
        kanan: [
          const LencanaAntrean(),
          if (onProfilKapal != null || onAkunSaya != null || onTentang != null)
            PopupMenuButton<void>(
              tooltip: 'Menu',
              icon: const Icon(Ikon.moreVert),
              // Pengingat menyusul.
              itemBuilder: (_) => [
                if (onProfilKapal != null)
                  PopupMenuItem(
                    onTap: onProfilKapal,
                    child: const Text('Profil kapal'),
                  ),
                if (onAkunSaya != null)
                  PopupMenuItem(
                    onTap: onAkunSaya,
                    child: const Text('Akun saya'),
                  ),
                if (onTentang != null)
                  PopupMenuItem(onTap: onTentang, child: const Text('Tentang')),
              ],
            ),
        ],
      ),
      body: isi,
      bottomNavigationBar: MenuBawah(
        tujuan: TujuanMenu.nelayan,
        aktif: tabAktif,
        onPilih: onPilihTab,
      ),
    );
  }
}
