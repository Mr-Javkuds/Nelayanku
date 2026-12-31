import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// Bar atas dan menu bawah yang sama untuk semua layar di tab Kapal.
class KerangkaKapal extends StatelessWidget {
  const KerangkaKapal({
    super.key,
    required this.judul,
    required this.onPilihTab,
    required this.child,
    this.onKembali,
  });

  /// Urutan tab Kapal di [TujuanMenu.pengelola].
  static const _tabKapal = 4;

  final String judul;
  final ValueChanged<int> onPilihTab;
  final VoidCallback? onKembali;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarAtas(judul: judul, onKembali: onKembali),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Jarak.tepiLayar),
        child: child,
      ),
      bottomNavigationBar: MenuBawah(
        tujuan: TujuanMenu.pengelola,
        aktif: _tabKapal,
        onPilih: onPilihTab,
      ),
    );
  }
}
