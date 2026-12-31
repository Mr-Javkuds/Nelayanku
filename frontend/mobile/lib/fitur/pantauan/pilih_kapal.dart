import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'pantauan.dart';

/// Lembar dari bawah layar untuk memilih kapal yang dipantau.
///
/// Hasilnya id kapal, atau `null` bila lembar ditutup tanpa memilih.
Future<String?> tampilkanPilihKapal(
  BuildContext context, {
  required List<KapalSaya> kapal,
  required String idTerpilih,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Warna.surfaceContainerLowest,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Sudut.xl)),
    ),
    builder: (context) => SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: Jarak.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.sm,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Jarak.tepiLayar),
            child: Text('Pilih kapal', style: Huruf.headlineMd),
          ),
          for (final satu in kapal)
            _PilihanKapal(satu, terpilih: satu.id == idTerpilih),
        ],
      ),
    ),
  );
}

class _PilihanKapal extends StatelessWidget {
  const _PilihanKapal(this.kapal, {required this.terpilih});

  final KapalSaya kapal;
  final bool terpilih;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: terpilih,
      child: InkWell(
        onTap: () => Navigator.pop(context, kapal.id),
        child: BarisDaftar(
          judul: kapal.profil.namaKapal,
          keterangan: switch (kapal.status) {
            StatusAktif.persiapan => 'Persiapan',
            StatusAktif.berlayar => 'Berlayar',
            null => 'Tidak ada pelayaran aktif',
          },
          kanan: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Jarak.sm,
            children: [
              if (kapal.terlambat) const ChipStatus(TandaStatus.terlambat),
              if (terpilih) const Icon(Ikon.check, color: Warna.primary),
            ],
          ),
        ),
      ),
    );
  }
}
