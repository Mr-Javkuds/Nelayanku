import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/peran.dart';
import '../akun/halaman_akun_saya.dart';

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

/// Layar profil akun Pengelola dari sesi aktif (PGL-11).
class HalamanAkunPengelola extends StatelessWidget {
  const HalamanAkunPengelola({super.key, required this.onKembali});

  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context) {
    return HalamanAkunSaya(onKembali: onKembali, peranHarapan: Peran.pengelola);
  }
}
