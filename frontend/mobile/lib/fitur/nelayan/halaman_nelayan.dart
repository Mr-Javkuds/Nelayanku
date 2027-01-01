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
  });

  final String judul;
  final int tabAktif;
  final ValueChanged<int> onPilihTab;
  final Widget? isi;

  /// Bila diisi, bilah atas punya ikon menu. Hanya dipakai di Beranda.
  final VoidCallback? onProfilKapal;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarAtas(
        judul: judul,
        kanan: [
          const LencanaAntrean(),
          if (onProfilKapal != null)
            PopupMenuButton<void>(
              tooltip: 'Menu',
              icon: const Icon(Ikon.moreVert),
              // Pengingat, akun, dan tentang menyusul.
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: onProfilKapal,
                  child: const Text('Profil kapal'),
                ),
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
