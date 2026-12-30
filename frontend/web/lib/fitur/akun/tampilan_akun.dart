import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/alamat.dart';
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

/// Tulisan seperti `Akun / Buat akun` untuk kembali ke daftar.
class JejakHalaman extends StatelessWidget {
  const JejakHalaman(this.judul, {super.key});

  /// Kosong selama halamannya masih dimuat.
  final String? judul;

  @override
  Widget build(BuildContext context) {
    final abu = Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant);

    return Row(
      children: [
        Semantics(
          link: true,
          child: InkWell(
            onTap: () => context.go(ruteAkun),
            child: Text(
              'Akun',
              style: Huruf.bodyMd.copyWith(color: Warna.primary),
            ),
          ),
        ),
        Expanded(child: Text('  /  ${judul ?? ''}', style: abu)),
      ],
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
