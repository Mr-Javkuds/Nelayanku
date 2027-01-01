import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/beranda_nelayan_lokal.dart';
import '../../data/database_provider.dart';
import '../catatan/kerangka_catatan.dart';
import 'kartu_beranda_nelayan.dart';

/// Ringkasan data Beranda Nelayan dari database lokal (SRS-F12, NEL-02).
final berandaNelayanProvider = FutureProvider.autoDispose<DataBerandaNelayan?>((
  ref,
) async {
  final sesi = ref.watch(sesiProvider);
  if (sesi == null || sesi.idKapal == null) return null;
  return bacaBerandaNelayan(ref.watch(databaseLokalProvider), sesi: sesi);
}, retry: (_, _) => null);

String _tulisSelisih(int selisih) {
  if (selisih > 0) return 'H-$selisih';
  if (selisih == 0) return 'hari ini';
  return 'terlewat ${-selisih} hari';
}

/// Isi tab Beranda Nelayan (NEL-02, SRS-F12, D05, N07).
class IsiBerandaNelayan extends ConsumerWidget {
  const IsiBerandaNelayan({super.key, required this.onBuka});

  /// Membuka rute lain; setelah kembali, data beranda dimuat ulang.
  final Future<Object?> Function(String alamat) onBuka;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(berandaNelayanProvider);
    final data = switch (hasil) {
      AsyncData(:final value) when !hasil.isLoading => value,
      _ => null,
    };
    final sesi = ref.watch(sesiProvider);
    if (sesi == null || sesi.idKapal == null) {
      return const Padding(
        padding: EdgeInsets.all(Jarak.tepiLayar),
        child: BannerPesan('Akun belum dapat digunakan. Hubungi Admin.'),
      );
    }

    Future<void> buka(String alamat) async {
      await onBuka(alamat);
      ref.invalidate(berandaNelayanProvider);
    }

    if (data == null) {
      return Padding(
        padding: const EdgeInsets.all(Jarak.tepiLayar),
        child: KeadaanBelumDimuat(
          hasil,
          jumlah: 3,
          onCobaLagi: () => ref.invalidate(berandaNelayanProvider),
        ),
      );
    }

    final aktif = data.pelayaranAktif;
    final id = aktif?.idLokal;
    final persiapan = data.keadaan == KeadaanBeranda.persiapan;
    final berlayar =
        data.keadaan == KeadaanBeranda.berlayar ||
        data.keadaan == KeadaanBeranda.estimasiTerlewat;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        Jarak.tepiLayar,
        Jarak.sm,
        Jarak.tepiLayar,
        Jarak.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          // Wajib tampil di semua keadaan (D05).
          const BannerBatasFungsi(),
          if (data.keadaan == KeadaanBeranda.estimasiTerlewat &&
              id != null &&
              data.selisihHari != null)
            BannerPesan(
              data.selisihHari == 0
                  ? 'Estimasi pulang sudah terlewat hari ini. '
                        'Perbarui estimasi bila ada sinyal.'
                  : 'Estimasi pulang sudah terlewat ${-data.selisihHari!} hari. '
                        'Perbarui estimasi bila ada sinyal.',
              nada: NadaBanner.peringatan,
              aksi: 'Perbarui',
              onAksi: () => buka('/nelayan/pelayaran/$id/estimasi'),
            ),
          if (data.keadaan == KeadaanBeranda.kosong)
            KeadaanKosong(
              judul: 'Belum ada pelayaran aktif',
              labelAksi: 'Buka pelayaran',
              onAksi: () => buka('/nelayan/pelayaran/buka'),
            )
          else if (aktif != null && id != null) ...[
            Kartu(
              onTekan: () => buka('/nelayan/pelayaran/$id'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Jarak.xs,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          aktif.kode ?? 'Pelayaran baru · belum sinkron',
                          style: Huruf.titleMd,
                        ),
                      ),
                      ChipStatus(
                        persiapan
                            ? TandaStatus.persiapan
                            : TandaStatus.berlayar,
                      ),
                    ],
                  ),
                  if (persiapan)
                    Text(
                      'Rencana berangkat '
                      '${formatTanggal(DateTime.parse(aktif.tglRencanaBerangkat))}',
                      style: Huruf.bodyMd,
                    )
                  else if (aktif.waktuBerangkat case final berangkat?)
                    Text(
                      'Berangkat ${formatTanggal(berangkat.toLocal())}',
                      style: Huruf.bodyMd,
                    ),
                  Text(
                    'Estimasi pulang '
                    '${formatTanggal(aktif.estimasiPulang.toLocal())}'
                    '${data.selisihHari == null ? '' : ' (${_tulisSelisih(data.selisihHari!)})'}',
                    style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
                  ),
                  if (berlayar)
                    Tombol(
                      label: 'Perbarui estimasi',
                      gaya: GayaTombol.teks,
                      ukuran: UkuranTombol.sedang,
                      onTekan: () => buka('/nelayan/pelayaran/$id/estimasi'),
                    ),
                ],
              ),
            ),
            if (persiapan) ...[
              if (data.checklistBelumSiap > 0)
                BannerPesan(
                  '${data.checklistBelumSiap} item checklist belum siap',
                  nada: NadaBanner.peringatan,
                  aksi: 'Buka checklist',
                  onAksi: () => buka('/nelayan/pelayaran/$id/checklist'),
                ),
              Tombol(
                label: 'Mulai berlayar',
                onTekan: () => buka('/nelayan/pelayaran/$id'),
              ),
            ],
            if (berlayar)
              Wrap(
                spacing: Jarak.sm,
                runSpacing: Jarak.sm,
                children: [
                  for (final (label, alamat) in [
                    ('+ Tangkapan', '/nelayan/tangkapan'),
                    ('+ Penjualan', '/nelayan/tangkapan'),
                    ('+ Persinggahan', '/nelayan/pelayaran/$id/persinggahan'),
                    ('+ Biaya', '/nelayan/biaya/tambah'),
                  ])
                    Tombol(
                      label: label,
                      gaya: GayaTombol.kedua,
                      ukuran: UkuranTombol.sedang,
                      onTekan: () => buka(alamat),
                    ),
                ],
              ),
          ],
          KartuBerandaNelayan(
            data: data,
            onStok: () => buka('/nelayan/tangkapan'),
            onPerbekalan: () => buka('/nelayan/perbekalan'),
            onPerawatan: () => buka('/nelayan/perawatan'),
            onKeuangan: () {
              if (id != null) buka('/nelayan/laba-rugi/$id');
            },
          ),
        ],
      ),
    );
  }
}
