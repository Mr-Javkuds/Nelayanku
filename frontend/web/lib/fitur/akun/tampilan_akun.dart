import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../data/akun.dart';
import '../../data/galat.dart';

/// Label status akun. [tulisan] mengganti nama statusnya bila perlu.
class ChipStatusAkun extends StatelessWidget {
  const ChipStatusAkun(this.status, {super.key, this.tulisan});

  final StatusAkun status;
  final String? tulisan;

  @override
  Widget build(BuildContext context) {
    return ChipLabel(
      tulisan ?? status.label,
      nada: switch (status) {
        StatusAkun.aktif => NadaLabel.sukses,
        StatusAkun.nonaktif => NadaLabel.netral,
        StatusAkun.terkunci => NadaLabel.peringatan,
      },
    );
  }
}

/// Contoh: `Terkunci hingga 09.45`, memakai jam setempat.
String tulisTerkunci(Akun akun) {
  final hingga = akun.terkunciHingga?.toLocal();
  if (hingga == null) return StatusAkun.terkunci.label;
  final jam = hingga.hour.toString().padLeft(2, '0');
  final menit = hingga.minute.toString().padLeft(2, '0');
  return 'Terkunci hingga $jam.$menit';
}

String pesanGalat(Object? galat) {
  return galat is GalatLayanan ? galat.pesan : GalatLayanan.gangguan.pesan;
}
