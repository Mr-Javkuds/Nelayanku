import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/beranda_nelayan_lokal.dart';
import '../../data/database_provider.dart';
import '../catatan/kerangka_catatan.dart';
import '../pelayaran/kartu_ringkas_pelayaran.dart';
import 'kartu_beranda_nelayan.dart';

/// Ringkasan data Beranda Nelayan dari database lokal (SRS-F12, NEL-02).
final berandaNelayanProvider = StreamProvider.autoDispose<DataBerandaNelayan?>((
  ref,
) {
  final sesi = ref.watch(sesiProvider);
  if (sesi == null || sesi.idKapal == null) return Stream.value(null);
  return pantauBerandaNelayan(ref.watch(databaseLokalProvider), sesi: sesi);
}, retry: (_, _) => null);

String _tulisSelisih(int selisih) {
  if (selisih > 0) return 'H-$selisih';
  if (selisih == 0) return 'hari ini';
  return 'terlewat ${-selisih} hari';
}

String _sapaanWaktu(DateTime lokal) {
  final jam = lokal.hour;
  if (jam >= 4 && jam < 11) return 'Pagi';
  if (jam >= 11 && jam < 15) return 'Siang';
  if (jam >= 15 && jam < 18) return 'Sore';
  return 'Malam';
}

/// Isi tab Beranda Nelayan (NEL-02, SRS-F12, D05, N07).
class IsiBerandaNelayan extends ConsumerWidget {
  const IsiBerandaNelayan({super.key, required this.onBuka});

  /// Membuka rute lain.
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

    Future<void> buka(String alamat) => onBuka(alamat);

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
    final kiniLokal = DateTime.now().toLocal();
    final berangkat = aktif?.waktuBerangkat?.toLocal();
    final hariKe = berlayar && berangkat != null
        ? (kiniLokal.difference(berangkat).inDays + 1).clamp(1, 99999)
        : null;
    final teksSapaan =
        '${_sapaanWaktu(kiniLokal)}, ${sesi.namaLengkap}'
        '${hariKe == null ? '' : ' · Hari ke-$hariKe'}';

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
          Text(
            teksSapaan,
            style: Huruf.titleMd.copyWith(color: Warna.onSurface),
          ),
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
            KartuRingkasPelayaran(
              judul: aktif.kode ?? 'Pelayaran baru · belum sinkron',
              status: persiapan ? TandaStatus.persiapan : TandaStatus.berlayar,
              terlambat: data.keadaan == KeadaanBeranda.estimasiTerlewat,
              progres: berlayar
                  ? hitungProgresPelayaran(
                      waktuBerangkat: aktif.waktuBerangkat,
                      estimasiPulang: aktif.estimasiPulang,
                    )
                  : null,
              onTekan: () => buka('/nelayan/pelayaran/$id'),
              barisInfo: [
                (
                  ikon: Ikon.event,
                  teks:
                      'Estimasi pulang '
                      '${formatTanggal(aktif.estimasiPulang.toLocal())}'
                      '${data.selisihHari == null ? '' : ' (${_tulisSelisih(data.selisihHari!)})'}',
                  kecil: false,
                ),
                if (persiapan)
                  (
                    ikon: Ikon.directionsBoat,
                    teks:
                        'Rencana berangkat '
                        '${formatTanggal(DateTime.parse(aktif.tglRencanaBerangkat))}',
                    kecil: true,
                  )
                else if (berangkat != null)
                  (
                    ikon: Ikon.directionsBoat,
                    teks: 'Berangkat ${formatTanggal(berangkat)}',
                    kecil: true,
                  ),
              ],
              aksi: berlayar
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: Tombol(
                        label: 'Perbarui estimasi',
                        gaya: GayaTombol.teks,
                        ukuran: UkuranTombol.sedang,
                        onTekan: () => buka('/nelayan/pelayaran/$id/estimasi'),
                      ),
                    )
                  : null,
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
            if (berlayar) ...[
              Text(
                'Catat cepat',
                style: Huruf.titleMd.copyWith(color: Warna.onSurface),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Jarak.lg,
                children: [
                  Row(
                    spacing: Jarak.lg,
                    children: [
                      Expanded(
                        child: TombolAksiCepat(
                          ikon: Ikon.setMeal,
                          label: '+ Tangkapan',
                          utama: true,
                          onTekan: () => buka('/nelayan/tangkapan'),
                        ),
                      ),
                      Expanded(
                        child: TombolAksiCepat(
                          ikon: Ikon.sell,
                          label: '+ Penjualan',
                          onTekan: () => buka('/nelayan/tangkapan'),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    spacing: Jarak.lg,
                    children: [
                      Expanded(
                        child: TombolAksiCepat(
                          ikon: Ikon.anchor,
                          label: '+ Persinggahan',
                          onTekan: () =>
                              buka('/nelayan/pelayaran/$id/persinggahan'),
                        ),
                      ),
                      Expanded(
                        child: TombolAksiCepat(
                          ikon: Ikon.payments,
                          label: '+ Biaya',
                          onTekan: () => buka('/nelayan/biaya/tambah'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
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
