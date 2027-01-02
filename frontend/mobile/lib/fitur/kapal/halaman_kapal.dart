import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'kapal.dart';
import 'kerangka_kapal.dart';

/// Daftar kapal milik Pengelola (PGL-03).
class HalamanKapal extends ConsumerWidget {
  const HalamanKapal({
    super.key,
    required this.onPilihTab,
    required this.onTambah,
    required this.onBuka,
  });

  final ValueChanged<int> onPilihTab;
  final VoidCallback onTambah;

  /// Dipanggil dengan id kapal yang ditekan.
  final ValueChanged<String> onBuka;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(daftarKapalProvider);

    return KerangkaKapal(
      judul: 'Kapal Saya',
      onPilihTab: onPilihTab,
      child: switch (kapalAkunIni(ref, hasil)) {
        // Tanpa pesan ini kapal yang baru ditambah terlihat hilang, lalu
        // ditambah lagi.
        final kapal? when hasil.hasError => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.lg,
          children: [
            BannerPesan(
              bacaGalat(hasil.error).pesan,
              nada: NadaBanner.galat,
              aksi: 'Coba lagi',
              onAksi: () => ref.invalidate(daftarKapalProvider),
            ),
            _isi(kapal),
          ],
        ),
        final kapal? => _isi(kapal),
        null when hasil.isLoading => const KeadaanMemuat(),
        null => KeadaanGalat(
          isi: bacaGalat(hasil.error).pesan,
          onCobaLagi: () => ref.invalidate(daftarKapalProvider),
        ),
      },
    );
  }

  Widget _isi(List<KapalSaya> kapal) => kapal.isEmpty
      ? KeadaanKosong(
          judul: 'Isi profil kapal untuk mulai',
          labelAksi: 'Isi profil kapal',
          onAksi: onTambah,
        )
      : _Isi(kapal: kapal, onTambah: onTambah, onBuka: onBuka);
}

class _Isi extends StatelessWidget {
  const _Isi({
    required this.kapal,
    required this.onTambah,
    required this.onBuka,
  });

  final List<KapalSaya> kapal;
  final VoidCallback onTambah;
  final ValueChanged<String> onBuka;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        KartuDaftar(
          baris: [
            for (final satu in kapal)
              BarisDaftar(
                judul: satu.profil.namaKapal,
                keterangan: [
                  ?satu.profil.nomorRegistrasi,
                  if (satu.namaNakhoda case final nama?)
                    'Nakhoda: $nama'
                  else
                    'Belum ada nakhoda',
                ].join('\n'),
                kanan: _Tanda(satu),
                onTekan: () => onBuka(satu.id),
              ),
          ],
        ),
        Tombol(
          label: 'Tambah kapal',
          gaya: GayaTombol.kedua,
          ikon: Ikon.add,
          onTekan: onTambah,
        ),
      ],
    );
  }
}

class _Tanda extends StatelessWidget {
  const _Tanda(this.kapal);

  final KapalSaya kapal;

  @override
  Widget build(BuildContext context) {
    final status = kapal.status;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: Jarak.xs,
      children: [
        if (status != null)
          ChipStatus(switch (status) {
            StatusAktif.persiapan => TandaStatus.persiapan,
            StatusAktif.berlayar => TandaStatus.berlayar,
          }),
        // Bukan status pelayaran, jadi tampil terpisah (D09).
        if (kapal.terlambat) const ChipStatus(TandaStatus.terlambat),
      ],
    );
  }
}
