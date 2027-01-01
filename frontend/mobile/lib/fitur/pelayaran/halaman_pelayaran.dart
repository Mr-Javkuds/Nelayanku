import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../catatan/kerangka_catatan.dart';

/// Pelayaran kapal milik akun yang masuk. Ikut berubah saat akun berganti.
final daftarPelayaranProvider = StreamProvider.autoDispose<List<DataPelayaran>>(
  (ref) {
    final idKapal = ref.watch(sesiProvider.select((s) => s?.idKapal));
    // Baru saja keluar: tidak ada yang ditampilkan sampai pindah ke Masuk.
    if (idKapal == null) return const Stream.empty();
    return ref.watch(databaseLokalProvider).pantauDaftarPelayaran(idKapal);
  },
  // Pengguna mencoba lagi lewat tombol, bukan otomatis di belakang layar.
  retry: (_, _) => null,
);

/// Daftar pelayaran Nelayan (NEL-04).
class HalamanPelayaran extends ConsumerWidget {
  const HalamanPelayaran({
    super.key,
    required this.onPilihTab,
    required this.onBukaPelayaran,
    required this.onBukaDetail,
  });

  final ValueChanged<int> onPilihTab;

  /// Membuka formulir pelayaran baru.
  final VoidCallback onBukaPelayaran;

  /// Dipanggil dengan `id_lokal` pelayaran yang ditekan.
  final ValueChanged<String> onBukaDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(daftarPelayaranProvider);
    // Sengaja bukan `hasil.value`: saat akun berganti, `value` masih memuat
    // data akun lama sampai data akun baru selesai dimuat.
    final daftar = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };
    // Sudah masuk, tetapi akunnya belum ditautkan ke kapal.
    final tanpaKapal = ref.watch(
      sesiProvider.select((s) => s != null && s.idKapal == null),
    );
    final bolehBuka = daftar != null && !daftar.any((p) => bacaStatus(p).aktif);

    return Scaffold(
      appBar: const BarAtas(judul: 'Pelayaran', kanan: [LencanaAntrean()]),
      body: ListView(
        // Ruang bawah supaya kartu terakhir tidak tertutup tombol.
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          96,
        ),
        children: [
          if (tanpaKapal)
            const KeadaanKosong(
              judul: 'Akun belum dapat digunakan. Hubungi Admin.',
            )
          else if (daftar == null)
            KeadaanBelumDimuat(
              hasil,
              onCobaLagi: () => ref.invalidate(daftarPelayaranProvider),
            )
          else if (daftar.isEmpty)
            const KeadaanKosong(judul: 'Belum ada pelayaran')
          else
            for (final pelayaran in daftar)
              Padding(
                padding: const EdgeInsets.only(bottom: Jarak.md),
                child: _KartuPelayaran(
                  pelayaran,
                  onTekan: () => onBukaDetail(pelayaran.idLokal),
                ),
              ),
        ],
      ),
      floatingActionButton: bolehBuka
          ? FloatingActionButton.extended(
              backgroundColor: Warna.primaryContainer,
              foregroundColor: Warna.onPrimary,
              onPressed: onBukaPelayaran,
              icon: const Icon(Ikon.add),
              label: const Text('Buka pelayaran'),
            )
          : null,
      bottomNavigationBar: MenuBawah(
        tujuan: TujuanMenu.nelayan,
        aktif: 1,
        onPilih: onPilihTab,
      ),
    );
  }
}

StatusPelayaran bacaStatus(DataPelayaran pelayaran) =>
    StatusPelayaran.values.firstWhere((s) => s.teks == pelayaran.status);

class _KartuPelayaran extends StatelessWidget {
  const _KartuPelayaran(this.pelayaran, {required this.onTekan});

  final DataPelayaran pelayaran;
  final VoidCallback onTekan;

  @override
  Widget build(BuildContext context) {
    final status = bacaStatus(pelayaran);
    final rencana = DateTime.parse(pelayaran.tglRencanaBerangkat);
    final estimasi = pelayaran.estimasiPulang.toLocal();
    final pulang = pelayaran.waktuPulangAktual?.toLocal();

    return Kartu(
      onTekan: onTekan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.sm,
        children: [
          Wrap(
            spacing: Jarak.sm,
            runSpacing: Jarak.xs,
            children: [
              // Nama nilai TandaStatus sama dengan StatusPelayaran.
              ChipStatus(TandaStatus.values.byName(status.name)),
              if (!status.aktif)
                const ChipLabel('hanya-baca', nada: NadaLabel.info),
            ],
          ),
          Text(
            pelayaran.kode ?? 'Pelayaran baru (belum sinkron)',
            style: Huruf.titleMd,
          ),
          for (final baris in [
            'Rencana berangkat: ${formatTanggal(rencana)}',
            'Estimasi pulang: ${formatTanggalJam(estimasi)}',
            if (pulang != null)
              'Waktu pulang aktual: ${formatTanggalJam(pulang)}',
          ])
            Text(
              baris,
              style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
