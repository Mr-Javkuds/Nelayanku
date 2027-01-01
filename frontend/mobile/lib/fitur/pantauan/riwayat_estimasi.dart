import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import 'pantauan.dart';

/// Perubahan estimasi pulang satu pelayaran dari yang terbaru, hanya baca.
class RiwayatEstimasi extends ConsumerWidget {
  const RiwayatEstimasi(this.idPelayaran, {super.key});

  final String idPelayaran;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = riwayatEstimasiProvider(idPelayaran);
    final hasil = ref.watch(provider);
    final riwayat = hasil.value;
    if (riwayat == null) {
      return KeadaanBelumDimuat(
        hasil,
        jumlah: 2,
        onCobaLagi: () => ref.invalidate(provider),
      );
    }
    return DaftarEstimasi(riwayat);
  }
}

/// Isi [RiwayatEstimasi] bila datanya sudah ada.
class DaftarEstimasi extends StatelessWidget {
  const DaftarEstimasi(this.riwayat, {super.key});

  /// Dari yang terlama, seperti urutan server.
  final List<PerubahanEstimasi> riwayat;

  @override
  Widget build(BuildContext context) {
    if (riwayat.isEmpty) {
      return const KeadaanKosong(judul: 'Belum ada riwayat estimasi');
    }
    return Kartu(
      child: GarisWaktu(
        butir: [
          for (final satu in riwayat.reversed)
            (
              judul: switch (satu.lama) {
                final lama? => '${_tanggal(lama)} → ${_tanggal(satu.baru)}',
                null => 'Estimasi awal: ${_tanggal(satu.baru)}',
              },
              isi:
                  satu.alasan ??
                  (satu.lama == null ? 'Dicatat saat pelayaran dibuka.' : null),
              keterangan: '${_tanggal(satu.waktu)} · ${satu.pelaku}',
            ),
        ],
      ),
    );
  }

  static String _tanggal(DateTime waktu) => formatTanggal(waktu.toLocal());
}

/// Alasan satu perubahan estimasi beserta pelaku dan tanggalnya.
class KartuAlasan extends StatelessWidget {
  const KartuAlasan(this.perubahan, {super.key});

  final PerubahanEstimasi perubahan;

  @override
  Widget build(BuildContext context) {
    final (:alasan, :pelaku, :waktu, baru: _, lama: _, peranPelaku: _) =
        perubahan;

    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Jarak.xs,
        children: [
          Text(
            '“$alasan”',
            style: Huruf.bodyLg.copyWith(color: Warna.onSurface),
          ),
          Keterangan('$pelaku · ${formatTanggal(waktu.toLocal())}'),
        ],
      ),
    );
  }
}
