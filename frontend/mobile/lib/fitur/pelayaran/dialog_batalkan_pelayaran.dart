import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_provider.dart';
import '../catatan/kerangka_catatan.dart';
import '../hasil/hasil.dart' show isiHasilProvider;

/// Dialog alasan pembatalan yang langsung menyimpan status Dibatalkan (NEL-07).
///
/// Dialog tetap terbuka dan isiannya tetap ada bila ditolak atau gagal simpan.
class DialogBatalkanPelayaran extends ConsumerStatefulWidget {
  const DialogBatalkanPelayaran({super.key, required this.idLokal});

  final String idLokal;

  @override
  ConsumerState<DialogBatalkanPelayaran> createState() =>
      _DialogBatalkanPelayaranState();
}

class _DialogBatalkanPelayaranState
    extends ConsumerState<DialogBatalkanPelayaran>
    with PenyimpanCatatan {
  final _alasan = TextEditingController();
  String? _galatAlasan;

  @override
  void dispose() {
    _alasan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    Penolakan? penolakan;
    // simpanCatatan mengabaikan ketukan kedua dan menampilkan gangguan.
    final selesai = await simpanCatatan((wadah) async {
      _galatAlasan = null;
      penolakan = await wadah
          .read(databaseLokalProvider)
          .ubahStatusPelayaran(
            idLokalPelayaran: widget.idLokal,
            statusBaru: StatusPelayaran.dibatalkan,
            alasan: _alasan.text,
            waktuPerubahan: DateTime.now().toUtc(),
            sesi: wadah.read(sesiProvider)!,
          );
      wadah.invalidate(isiHasilProvider);
    });
    if (!selesai || !mounted || !masihTerbuka) return;

    final ditolak = penolakan;
    if (ditolak != null) {
      setState(() {
        menyimpan = false;
        // Satu-satunya isian di sini adalah alasan.
        if (ditolak.kode == 'ISIAN_TIDAK_SAH') {
          _galatAlasan = ditolak.pesan;
        } else {
          galatUmum = ditolak.pesan;
        }
      });
      return;
    }
    tampilkanPesanSingkat(context, 'Tersimpan di HP · menunggu sinkron');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final galat = galatUmum;

    // Tidak bisa ditutup selama menyimpan, supaya hasilnya tidak terlewat.
    return PopScope(
      canPop: !menyimpan,
      child: DialogKonfirmasi(
        judul: 'Batalkan pelayaran',
        isi: 'Setelah dibatalkan, pelayaran hanya dapat dibaca.',
        labelSetuju: 'Batalkan pelayaran',
        bahaya: true,
        onSetuju: menyimpan ? null : _simpan,
        onBatal: menyimpan ? null : () => Navigator.pop(context),
        tambahan: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.md,
          children: [
            IsianTeks(
              label: 'Alasan pembatalan',
              wajib: true,
              controller: _alasan,
              galat: _galatAlasan,
              aktif: !menyimpan,
            ),
            if (galat != null) PesanGalat(galat),
          ],
        ),
      ),
    );
  }
}
