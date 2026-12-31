import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import 'kartu_pelayaran.dart';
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
  static const _tabTerlambat = 2;
  static const _tabKapal = 4;

  final ValueChanged<int> onPilihTab;

  /// Dipanggil dengan id pelayaran yang ditekan.
  final ValueChanged<String> onBuka;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(daftarKapalProvider);
    final semua = hasil.value;
    final kapal = semua == null
        ? null
        : kapalTerpilih(semua, ref.watch(idKapalPilihanProvider));
    final banyakKapal = semua != null && semua.length > 1;

    Future<void> pilihKapal() async {
      final id = await tampilkanPilihKapal(
        context,
        kapal: semua!,
        idTerpilih: kapal!.id,
      );
      if (id == null || !context.mounted) return;
      ref.read(idKapalPilihanProvider.notifier).pilih(id);
    }

    return Scaffold(
      appBar: BarAtas(
        judul: banyakKapal ? kapal!.profil.namaKapal : 'Pelayaran',
        onTekanJudul: banyakKapal ? pilihKapal : null,
      ),
      bottomNavigationBar: MenuBawah(
        tujuan: [
          for (final (urutan, tujuan) in TujuanMenu.pengelola.indexed)
            TujuanMenu(
              ikon: tujuan.ikon,
              label: tujuan.label,
              angka: urutan == _tabTerlambat
                  ? semua?.where((satu) => satu.terlambat).length ?? 0
                  : 0,
            ),
        ],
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
