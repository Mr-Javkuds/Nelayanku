import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// Halaman sementara untuk tab Pengelola. Isinya baru judul dan menu bawah.
class HalamanPengelola extends StatelessWidget {
  const HalamanPengelola({
    super.key,
    required this.judul,
    required this.tabAktif,
    required this.onPilihTab,
  });

  final String judul;
  final int tabAktif;
  final ValueChanged<int> onPilihTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarAtas(judul: judul),
      bottomNavigationBar: MenuBawah(
        tujuan: TujuanMenu.pengelola,
        aktif: tabAktif,
        onPilih: onPilihTab,
      ),
    );
  }
}
