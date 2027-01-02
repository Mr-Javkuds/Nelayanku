import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_provider.dart';
import '../catatan/kerangka_catatan.dart';
import '../hasil/hasil.dart' show isiHasilProvider;

/// Dialog waktu berangkat yang langsung menyimpan status Berlayar (NEL-05).
///
/// Ditutup dengan [Penolakan] bila checklist belum siap, dan `null` bila
/// berhasil atau batal. Penolakan lain tampil sebagai pesan di dialog ini.
class DialogMulaiBerlayar extends ConsumerStatefulWidget {
  const DialogMulaiBerlayar({super.key, required this.idLokal});

  final String idLokal;

  @override
  ConsumerState<DialogMulaiBerlayar> createState() =>
      _DialogMulaiBerlayarState();
}

class _DialogMulaiBerlayarState extends ConsumerState<DialogMulaiBerlayar>
    with PenyimpanCatatan {
  DateTime _waktu = DateTime.now();

  Future<void> _simpan() async {
    Penolakan? penolakan;
    // simpanCatatan mengabaikan ketukan kedua dan menampilkan gangguan.
    final selesai = await simpanCatatan((wadah) async {
      penolakan = await wadah
          .read(databaseLokalProvider)
          .ubahStatusPelayaran(
            idLokalPelayaran: widget.idLokal,
            statusBaru: StatusPelayaran.berlayar,
            waktu: _waktu,
            waktuPerubahan: DateTime.now().toUtc(),
            sesi: wadah.read(sesiProvider)!,
          );
      wadah.invalidate(isiHasilProvider);
    });
    if (!selesai || !mounted || !masihTerbuka) return;

    final ditolak = penolakan;
    if (ditolak != null && ditolak.kode != 'CHECKLIST_BELUM_SIAP') {
      setState(() {
        menyimpan = false;
        galatUmum = ditolak.pesan;
      });
      return;
    }
    if (ditolak == null) {
      tampilkanPesanSingkat(context, 'Tersimpan di HP · menunggu sinkron');
    }
    Navigator.pop(context, ditolak);
  }

  @override
  Widget build(BuildContext context) {
    final galat = galatUmum;

    // Tidak bisa ditutup selama menyimpan, supaya hasilnya tidak terlewat.
    return PopScope(
      canPop: !menyimpan,
      child: DialogKonfirmasi(
        judul: 'Mulai berlayar',
        isi: 'Setelah berlayar, checklist hanya dapat dibaca.',
        labelSetuju: 'Mulai berlayar',
        onSetuju: menyimpan ? null : _simpan,
        onBatal: menyimpan ? null : () => Navigator.pop(context),
        tambahan: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.md,
          children: [
            IsianTanggal(
              label: 'Waktu berangkat',
              wajib: true,
              denganJam: true,
              nilai: _waktu,
              palingAwal: DateTime(2000),
              palingAkhir: DateTime.now(),
              aktif: !menyimpan,
              onPilih: (waktu) => setState(() => _waktu = waktu),
            ),
            if (galat != null) PesanGalat(galat),
          ],
        ),
      ),
    );
  }
}
