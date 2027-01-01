import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../catatan/kerangka_catatan.dart';
import 'perawatan.dart';

/// Jadwal dan riwayat perawatan kapal (NEL-10).
class HalamanPerawatan extends ConsumerWidget {
  const HalamanPerawatan({
    super.key,
    required this.onKembali,
    required this.onCatat,
    required this.onBuka,
  });

  final VoidCallback onKembali;
  final VoidCallback onCatat;

  /// Dipanggil dengan id lokal perawatan yang ditekan.
  final ValueChanged<String> onBuka;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(isiPerawatanProvider);
    final isi = hasil.value;

    void muatUlang() => ref.invalidate(isiPerawatanProvider);

    return Scaffold(
      appBar: BarAtas(
        judul: 'Perawatan',
        onKembali: onKembali,
        kanan: const [LencanaAntrean()],
      ),
      floatingActionButton: isi == null
          ? null
          : TombolTambah(label: 'Catat perawatan', onTekan: onCatat),
      body: SingleChildScrollView(
        // Bawahnya longgar supaya baris terakhir tidak tertutup tombol tambah.
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          96,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.lg,
          children: [
            if (isi != null && hasil.hasError)
              BannerPesan(
                bacaGalat(hasil.error),
                nada: NadaBanner.galat,
                aksi: 'Coba lagi',
                onAksi: muatUlang,
              ),
            if (isi == null)
              KeadaanBelumDimuat(hasil, jumlah: 3, onCobaLagi: muatUlang)
            else if (isi.catatan.isEmpty)
              const KeadaanKosong(
                gambar: Ilustrasi.perawatan,
                judul: 'Belum ada catatan perawatan',
                isi: 'Ketuk + untuk mencatat jadwal servis atau kerusakan.',
              )
            else ...[
              ..._bagian('Terjadwal', perawatanTerjadwal(isi.catatan)),
              ..._bagian('Riwayat', riwayatPerawatan(isi.catatan)),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _bagian(String judul, List<CatatanPerawatan> catatan) => [
    if (catatan.isNotEmpty) ...[
      Semantics(header: true, child: Text(judul, style: Huruf.titleMd)),
      KartuDaftar(
        baris: [
          for (final satu in catatan)
            _Baris(satu.isian, onTekan: () => onBuka(satu.idLokal)),
        ],
      ),
    ],
  ];
}

class _Baris extends StatelessWidget {
  const _Baris(this.isian, {required this.onTekan});

  final IsianPerawatan isian;
  final VoidCallback onTekan;

  @override
  Widget build(BuildContext context) {
    final terjadwal = isian.status == StatusPerawatan.terjadwal;
    final tanda = isian.status.nilai.toLowerCase();
    // Chip tidak muat di samping tulisan yang dibesarkan.
    final tandaDiBawah = hurufBesar(context);

    return BarisDaftar(
      ikon: terjadwal ? Ikon.event : Ikon.build,
      judul: isian.deskripsi,
      // Deskripsi bisa sampai 500 huruf. Isi lengkapnya ada di formulir.
      barisJudul: 2,
      keterangan: [
        [
          formatTanggal(isian.tanggal),
          isian.jenis.nilai,
          if (isian.biaya > 0) formatRupiah(isian.biaya),
        ].join(' · '),
        if (tandaDiBawah) tanda,
      ].join('\n'),
      kanan: tandaDiBawah
          ? null
          : ChipLabel(
              tanda,
              nada: terjadwal ? NadaLabel.utama : NadaLabel.sukses,
            ),
      onTekan: onTekan,
    );
  }
}
