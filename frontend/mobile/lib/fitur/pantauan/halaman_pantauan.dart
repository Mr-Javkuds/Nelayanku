import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import 'kartu_pelayaran.dart';
import 'menu_pengelola.dart';
import 'pantauan.dart';
import 'pilih_kapal.dart';

/// Daftar pelayaran kapal yang dipantau Pengelola (PGL-04).
class HalamanPantauan extends ConsumerWidget {
  const HalamanPantauan({
    super.key,
    required this.onPilihTab,
    required this.onBuka,
  });

  static const _tabPelayaran = 1;
  static const _tabKapal = 4;

  final ValueChanged<int> onPilihTab;

  /// Dipanggil dengan id pelayaran yang ditekan.
  final ValueChanged<String> onBuka;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(daftarKapalProvider);
    final semua = kapalAkunIni(ref, hasil);
    final kapal = semua == null
        ? null
        : kapalTerpilih(semua, ref.watch(idKapalPilihanProvider));

    return Scaffold(
      appBar: const BarPilihKapal(judul: 'Pelayaran'),
      bottomNavigationBar: MenuPengelola(
        aktif: _tabPelayaran,
        onPilih: onPilihTab,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        child: semua == null
            ? KeadaanBelumDimuat(
                hasil,
                jumlah: 3,
                tinggi: 154,
                onCobaLagi: () => ref.invalidate(daftarKapalProvider),
              )
            : kapal == null
            ? KeadaanKosong(
                judul: 'Belum ada kapal',
                isi: 'Isi profil kapal untuk mulai.',
                labelAksi: 'Isi profil kapal',
                onAksi: () => onPilihTab(_tabKapal),
              )
            : _Daftar(kapal, onBuka: onBuka),
      ),
    );
  }
}

class _Daftar extends ConsumerWidget {
  const _Daftar(this.kapal, {required this.onBuka});

  final KapalSaya kapal;
  final ValueChanged<String> onBuka;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(daftarPelayaranProvider(kapal.id));
    final semua = hasil.value;
    if (semua == null) {
      return KeadaanBelumDimuat(
        hasil,
        jumlah: 3,
        tinggi: 154,
        onCobaLagi: () => ref.invalidate(daftarPelayaranProvider(kapal.id)),
      );
    }
    if (semua.isEmpty) {
      return const KeadaanKosong(
        judul: 'Belum ada pelayaran',
        isi: 'Pelayaran dibuka oleh nelayan.',
      );
    }

    final sekarang = ref.watch(sekarangProvider)();
    final riwayat = [
      for (final satu in semua)
        if (!satu.status.aktif) satu,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        for (final satu in semua)
          if (satu.status.aktif)
            KartuPelayaran(
              satu,
              sekarang: sekarang,
              namaNakhoda: kapal.namaNakhoda,
              onTekan: () => onBuka(satu.id),
            ),
        if (riwayat.isNotEmpty)
          Semantics(
            header: true,
            child: const Text('Riwayat', style: Huruf.titleMd),
          ),
        for (final satu in riwayat)
          KartuPelayaran(
            satu,
            sekarang: sekarang,
            onTekan: () => onBuka(satu.id),
          ),
      ],
    );
  }
}
