import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import '../perawatan/perawatan.dart' show perawatanTerjadwal, riwayatPerawatan;
import '../perbekalan/perbekalan.dart'
    show ikonPerbekalan, stokRendah, tulisJumlah;
import 'kartu_laba_rugi.dart';
import 'pantauan.dart';

enum TabPantauan {
  checklist('Checklist'),
  persinggahan('Persinggahan'),
  tangkapan('Tangkapan'),
  penjualan('Penjualan'),
  perbekalan('Perbekalan'),
  perawatan('Perawatan'),
  biaya('Biaya'),
  labaRugi('Laba/Rugi'),
  riwayatEstimasi('Riwayat estimasi');

  const TabPantauan(this.label);

  final String label;
}

/// Isi satu tab di detail pelayaran. Semuanya hanya baca.
class IsiTabPantauan extends StatelessWidget {
  const IsiTabPantauan(
    this.tab, {
    super.key,
    required this.detail,
    required this.sekarang,
  });

  final TabPantauan tab;
  final DetailPelayaran detail;
  final DateTime sekarang;

  @override
  Widget build(BuildContext context) => switch (tab) {
    TabPantauan.checklist => _Checklist(detail.checklist),
    TabPantauan.persinggahan => _Persinggahan(detail),
    TabPantauan.tangkapan => _Tangkapan(detail),
    TabPantauan.penjualan => _Penjualan(detail.penjualan),
    TabPantauan.perbekalan => _Perbekalan(detail.pelayaran.idKapal),
    TabPantauan.perawatan => _Perawatan(detail, sekarang: sekarang),
    TabPantauan.biaya => _Biaya(detail),
    TabPantauan.labaRugi => _LabaRugi(detail.pelayaran),
    TabPantauan.riwayatEstimasi => _RiwayatEstimasi(detail.pelayaran.id),
  };
}

class _Checklist extends StatelessWidget {
  const _Checklist(this.checklist);

  final List<ItemChecklist> checklist;

  @override
  Widget build(BuildContext context) {
    if (checklist.isEmpty) {
      return const KeadaanKosong(judul: 'Belum ada checklist');
    }
    final tandaDiBawah = hurufBesar(context);
    return KartuDaftar(
      baris: [
        for (final satu in checklist)
          BarisDaftar(
            judul: satu.nama,
            keterangan: [
              satu.kategori,
              ?satu.alasanPengecualian,
              if (tandaDiBawah) satu.status.label,
            ].join('\n'),
            kanan: tandaDiBawah
                ? null
                : ChipLabel(satu.status.label, nada: satu.status.nada),
          ),
      ],
    );
  }
}

class _Persinggahan extends StatelessWidget {
  const _Persinggahan(this.detail);

  final DetailPelayaran detail;

  @override
  Widget build(BuildContext context) {
    if (detail.persinggahan.isEmpty) {
      return const KeadaanKosong(
        gambar: Ilustrasi.jangkar,
        judul: 'Belum ada persinggahan',
      );
    }
    final urut = terbaruDulu(detail.persinggahan, (satu) => satu.tiba);
    final berlayar = detail.pelayaran.status == StatusPelayaran.berlayar;
    return Kartu(
      child: GarisWaktu(
        butir: [
          for (final (urutan, satu) in urut.indexed)
            (
              judul: satu.lokasi,
              isi: [
                _waktu(satu, masihSinggah: berlayar && urutan == 0),
                ?satu.catatan,
              ].join('\n'),
              // Kontraknya belum memuat siapa dan kapan yang mencatat.
              keterangan: null,
            ),
        ],
      ),
    );
  }

  static String _waktu(Persinggahan satu, {required bool masihSinggah}) => [
    'Tiba ${formatTanggal(satu.tiba)}',
    if (satu.berangkat case final berangkat?)
      ' – berangkat ${formatTanggal(berangkat)}'
    else if (masihSinggah)
      ' · masih singgah',
  ].join();
}

class _Tangkapan extends StatelessWidget {
  const _Tangkapan(this.detail);

  final DetailPelayaran detail;

  @override
  Widget build(BuildContext context) {
    final stok = detail.stokIkan;
    if (stok.isEmpty && detail.tangkapan.isEmpty) {
      return const KeadaanKosong(
        gambar: Ilustrasi.jaring,
        judul: 'Belum ada tangkapan',
      );
    }
    final total = stok.fold(0, (jumlah, satu) => jumlah + satu.stokX100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        KartuRekap(
          judul: 'Stok ikan di kapal',
          baris: [
            for (final satu in stok)
              (label: satu.namaIkan, nilai: tulisBerat(satu.stokX100)),
          ],
          total: (label: 'Total', nilai: tulisBerat(total)),
        ),
        if (detail.tangkapan.isNotEmpty)
          KartuDaftar(
            baris: [
              for (final satu in terbaruDulu(
                detail.tangkapan,
                (satu) => satu.tanggal,
              ))
                BarisDaftar(
                  ikon: Ikon.setMeal,
                  judul: '${satu.namaIkan} ${tulisBerat(satu.beratX100)}',
                  keterangan: [
                    formatTanggal(satu.tanggal),
                    ?satu.lokasiPerairan,
                  ].join(' · '),
                ),
            ],
          ),
      ],
    );
  }
}

class _Penjualan extends StatelessWidget {
  const _Penjualan(this.penjualan);

  final List<Penjualan> penjualan;

  @override
  Widget build(BuildContext context) {
    if (penjualan.isEmpty) {
      return const KeadaanKosong(
        gambar: Ilustrasi.jaring,
        judul: 'Belum ada penjualan',
      );
    }
    return KartuDaftar(
      baris: [
        for (final satu in terbaruDulu(penjualan, (satu) => satu.tanggal))
          BarisDaftar(
            ikon: Ikon.sell,
            judul:
                '${satu.namaIkan} ${tulisBerat(satu.jumlahX100)} × '
                '${formatRupiah(satu.hargaPerKg)}',
            keterangan: [
              formatTanggal(satu.tanggal),
              satu.lokasi,
              ?satu.pembeli,
            ].join(' · '),
            nilai: formatRupiah(satu.total),
          ),
      ],
    );
  }
}

class _Perbekalan extends ConsumerWidget {
  const _Perbekalan(this.idKapal);

  final String idKapal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = perbekalanKapalProvider(idKapal);
    final hasil = ref.watch(provider);
    final item = hasil.value;
    if (item == null) {
      return KeadaanBelumDimuat(
        hasil,
        jumlah: 3,
        onCobaLagi: () => ref.invalidate(provider),
      );
    }
    if (item.isEmpty) {
      return const KeadaanKosong(judul: 'Belum ada perbekalan');
    }
    final tandaDiBawah = hurufBesar(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.sm,
      children: [
        KartuDaftar(
          baris: [
            for (final satu in item)
              _barisStok(satu, tandaDiBawah: tandaDiBawah),
          ],
        ),
        const Keterangan('Stok kapal saat ini.'),
      ],
    );
  }

  Widget _barisStok(ItemPerbekalan satu, {required bool tandaDiBawah}) {
    final isian = satu.isian;
    final rendah = stokRendah(satu);
    return BarisDaftar(
      ikon: ikonPerbekalan(isian.kategori),
      judul: '${isian.nama} · ${tulisJumlah(satu.stokX100, isian.satuan)}',
      keterangan: [
        '${isian.kategori} · minimum '
            '${tulisJumlah(isian.minimumX100, isian.satuan)}',
        if (rendah && tandaDiBawah) 'stok rendah',
      ].join('\n'),
      kanan: rendah && !tandaDiBawah
          ? const ChipLabel('stok rendah', nada: NadaLabel.peringatan)
          : null,
    );
  }
}

/// Jadwal diambil dari semua perawatan kapal, sedangkan riwayat hanya yang
/// tertaut ke pelayaran ini.
class _Perawatan extends ConsumerWidget {
  const _Perawatan(this.detail, {required this.sekarang});

  final DetailPelayaran detail;
  final DateTime sekarang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var jadwal = perawatanTerjadwal(detail.perawatan);
    final riwayat = riwayatPerawatan(detail.perawatan);
    Widget? belumDimuat;
    if (detail.pelayaran.status.aktif) {
      final provider = perawatanKapalProvider(detail.pelayaran.idKapal);
      final hasil = ref.watch(provider);
      final semua = hasil.value;
      if (semua == null) {
        belumDimuat = KeadaanBelumDimuat(
          hasil,
          jumlah: 1,
          onCobaLagi: () => ref.invalidate(provider),
        );
      } else {
        jadwal = perawatanTerjadwal(semua);
      }
    }
    if (belumDimuat == null && jadwal.isEmpty && riwayat.isEmpty) {
      return const KeadaanKosong(
        gambar: Ilustrasi.perawatan,
        judul: 'Belum ada perawatan',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        // Riwayatnya tetap tampil walau jadwalnya gagal dimuat.
        ?belumDimuat,
        if (belumDimuat == null && jadwal.isNotEmpty)
          _Bagian(
            'Terjadwal',
            baris: [
              for (final satu in jadwal)
                BarisDaftar(
                  ikon: Ikon.event,
                  judul: satu.isian.deskripsi,
                  barisJudul: 2,
                  keterangan: _keterangan(satu),
                  nilai: tulisSisaHari(sisaHari(satu.isian.tanggal, sekarang)),
                ),
            ],
          ),
        if (riwayat.isNotEmpty)
          _Bagian(
            'Riwayat',
            baris: [
              for (final satu in riwayat)
                BarisDaftar(
                  ikon: Ikon.build,
                  judul: satu.isian.deskripsi,
                  barisJudul: 2,
                  keterangan: _keterangan(satu),
                  nilai: formatRupiah(satu.isian.biaya),
                ),
            ],
          ),
      ],
    );
  }

  static String _keterangan(CatatanPerawatan satu) =>
      '${formatTanggal(satu.isian.tanggal)} · ${satu.isian.jenis.nilai}';
}

class _Biaya extends ConsumerWidget {
  const _Biaya(this.detail);

  final DetailPelayaran detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = keuanganPelayaranProvider(detail.pelayaran.id);
    final hasil = ref.watch(provider);
    final keuangan = hasil.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        if (detail.biaya.isEmpty)
          const KeadaanKosong(judul: 'Belum ada biaya')
        else
          _Bagian(
            'Biaya pelayaran',
            baris: [
              for (final satu in terbaruDulu(
                detail.biaya,
                (satu) => satu.isian.tanggal,
              ))
                BarisDaftar(
                  ikon: satu.isian.kategori.ikon,
                  judul: satu.isian.kategori.nilai,
                  keterangan: [
                    formatTanggal(satu.isian.tanggal),
                    ?satu.isian.keterangan,
                  ].join(' · '),
                  nilai: formatRupiah(satu.isian.jumlah),
                ),
            ],
          ),
        if (keuangan == null)
          KeadaanBelumDimuat(
            hasil,
            jumlah: 1,
            onCobaLagi: () => ref.invalidate(provider),
          )
        else
          _Bagian(
            'Biaya umum',
            baris: [
              BarisDaftar(
                ikon: Ikon.payments,
                judul: 'Belum dialokasikan',
                keterangan: 'Tidak masuk hitungan laba pelayaran',
                nilai: formatRupiah(keuangan.biayaUmum),
              ),
            ],
          ),
      ],
    );
  }
}

class _LabaRugi extends ConsumerWidget {
  const _LabaRugi(this.pelayaran);

  final Pelayaran pelayaran;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = keuanganPelayaranProvider(pelayaran.id);
    final hasil = ref.watch(provider);
    final keuangan = hasil.value;
    if (keuangan == null) {
      return KeadaanBelumDimuat(
        hasil,
        jumlah: 2,
        tinggi: 118,
        onCobaLagi: () => ref.invalidate(provider),
      );
    }
    return RincianLabaRugi(
      keuangan,
      dibatalkan: pelayaran.status == StatusPelayaran.dibatalkan,
    );
  }
}

class _RiwayatEstimasi extends ConsumerWidget {
  const _RiwayatEstimasi(this.idPelayaran);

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
    if (riwayat.isEmpty) {
      return const KeadaanKosong(judul: 'Belum ada riwayat estimasi');
    }
    return Kartu(
      child: GarisWaktu(
        butir: [
          // Dari server urut yang terlama.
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

/// Judul bagian dengan daftar di bawahnya.
class _Bagian extends StatelessWidget {
  const _Bagian(this.judul, {required this.baris});

  final String judul;
  final List<Widget> baris;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        Semantics(header: true, child: Text(judul, style: Huruf.titleMd)),
        KartuDaftar(baris: baris),
      ],
    );
  }
}
