import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../catatan/kerangka_catatan.dart';
import 'kartu_ringkas_pelayaran.dart';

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
    // D01: tombol hanya tampil bila tidak ada pelayaran aktif.
    final bolehBuka = daftar != null && !daftar.any((p) => bacaStatus(p).aktif);
    final aktif = daftar?.where((p) => bacaStatus(p).aktif).toList() ?? [];
    final riwayat = daftar?.where((p) => !bacaStatus(p).aktif).toList() ?? [];

    return Scaffold(
      appBar: const BarAtas(judul: 'Pelayaran', kanan: [LencanaAntrean()]),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Jarak.tepiLayar,
                Jarak.sm,
                Jarak.tepiLayar,
                Jarak.xl,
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
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: Jarak.lg),
                    child: Text(
                      'Satu kapal hanya boleh punya satu pelayaran aktif.',
                      style: Huruf.bodySm.copyWith(
                        color: Warna.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final pelayaran in aktif)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Jarak.lg),
                      child: _KartuPelayaran(
                        pelayaran,
                        onTekan: () => onBukaDetail(pelayaran.idLokal),
                      ),
                    ),
                  if (riwayat.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: Jarak.md),
                      child: Text(
                        'Riwayat',
                        style: Huruf.titleMd.copyWith(color: Warna.onSurface),
                      ),
                    ),
                    for (final pelayaran in riwayat)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Jarak.lg),
                        child: _KartuPelayaran(
                          pelayaran,
                          onTekan: () => onBukaDetail(pelayaran.idLokal),
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ),
          if (bolehBuka)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Jarak.tepiLayar,
                Jarak.sm,
                Jarak.tepiLayar,
                Jarak.lg,
              ),
              child: Tombol(label: 'Buka pelayaran', onTekan: onBukaPelayaran),
            ),
        ],
      ),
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
    final berlayar = status == StatusPelayaran.berlayar;
    final terlambat =
        berlayar &&
        DateTime.now().toUtc().isAfter(pelayaran.estimasiPulang.toUtc());

    return KartuRingkasPelayaran(
      onTekan: onTekan,
      judul: pelayaran.kode ?? 'Pelayaran baru (belum sinkron)',
      // Nama nilai TandaStatus sama dengan StatusPelayaran.
      status: TandaStatus.values.byName(status.name),
      chipTambahan: [
        if (!status.aktif) const ChipLabel('hanya-baca', nada: NadaLabel.info),
      ],
      terlambat: terlambat,
      progres: berlayar
          ? hitungProgresPelayaran(
              waktuBerangkat: pelayaran.waktuBerangkat,
              estimasiPulang: pelayaran.estimasiPulang,
            )
          : null,
      barisInfo: [
        (
          ikon: Ikon.event,
          teks: 'Estimasi pulang: ${formatTanggalJam(estimasi)}',
          kecil: false,
        ),
        (
          ikon: Ikon.directionsBoat,
          teks: 'Rencana berangkat: ${formatTanggal(rencana)}',
          kecil: true,
        ),
        if (pulang != null)
          (
            ikon: Ikon.anchor,
            teks: 'Waktu pulang aktual: ${formatTanggalJam(pulang)}',
            kecil: true,
          ),
      ],
    );
  }
}
