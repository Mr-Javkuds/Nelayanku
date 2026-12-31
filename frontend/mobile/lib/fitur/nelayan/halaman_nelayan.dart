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
  });

  final String judul;
  final int tabAktif;
  final ValueChanged<int> onPilihTab;
  final Widget? isi;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarAtas(judul: judul, kanan: const [LencanaAntrean()]),
      body: isi,
      bottomNavigationBar: MenuBawah(
        tujuan: TujuanMenu.nelayan,
        aktif: tabAktif,
        onPilih: onPilihTab,
      ),
    );
  }
}
