import 'package:domain/domain.dart' show batasAmanHari;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import '../pantauan/kartu_kabar.dart';
import '../pantauan/riwayat_estimasi.dart';
import 'halaman_keterlambatan.dart' show TandaKasus;
import 'keterlambatan.dart';

/// Detail satu kasus keterlambatan, hanya baca (PGL-08).
class HalamanDetailKeterlambatan extends ConsumerWidget {
  const HalamanDetailKeterlambatan({
    super.key,
    required this.id,
    required this.onKembali,
    required this.onPerbaruiEstimasi,
    this.onCatatTindakLanjut,
  });

  /// Id kasus.
  final String id;
  final VoidCallback onKembali;

  /// Dipanggil dengan id pelayarannya (PGL-06).
  final ValueChanged<String> onPerbaruiEstimasi;

  /// Membuka PGL-09. Bila kosong, tombolnya mati.
  final VoidCallback? onCatatTindakLanjut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(detailKasusProvider(id));
    // Bukan `.value`, yang masih memuat data akun lama saat akun berganti.
    final detail = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };

    return KerangkaFormulir(
      judul: 'Detail keterlambatan',
      onKembali: onKembali,
      child: detail == null
          ? KeadaanBelumDimuat(
              hasil,
              tinggi: 120,
              onCobaLagi: () => ref.invalidate(detailKasusProvider(id)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Jarak.lg,
              children: _isi(detail),
            ),
    );
  }

  List<Widget> _isi(DetailKasus detail) {
    final kasus = detail.kasus;
    final aktif = kasus.status == StatusKasus.aktif;
    final singgah = detail.persinggahanTerakhir;
    // Alasan terakhir ada di baris paling akhir, sesuai kontrak API-8.
    final terakhir = detail.riwayatEstimasi.lastOrNull;
    final catat = Tombol(
      label: 'Catat tindak lanjut',
      onTekan: onCatatTindakLanjut,
    );

    return [
      Text('${kasus.namaKapal} · ${kasus.kodePelayaran}', style: Huruf.titleMd),
      if (!aktif) TandaKasus(kasus, denganLama: false),
      KartuAngka(
        ikon: Ikon.schedule,
        nilai: tulisTerlambat(kasus.hariTerlambat),
        label: 'dari estimasi ${formatTanggal(kasus.estimasiAcuan.toLocal())}',
        nada: aktif ? NadaAngka.peringatan : NadaAngka.netral,
      ),
      if (aktif && kasus.hariTerlambat >= batasAmanHari)
        const BannerPesan(
          'Waktu kepulangan melebihi batas aman selama 3 bulan.',
          nada: NadaBanner.peringatan,
        ),
      const _JudulBagian('Tahap notifikasi'),
      Kartu(child: GarisTahap(tahap: tahapNotifikasi(kasus))),
      const _JudulBagian('Alasan terakhir'),
      if (terakhir?.alasan == null)
        const Keterangan('Belum ada alasan keterlambatan.')
      else
        KartuAlasan(terakhir!),
      KartuKabar(
        singgah == null
            ? 'Belum ada persinggahan.'
            : 'Persinggahan terakhir: ${singgah.lokasi}, '
                  'tiba ${formatTanggal(singgah.tiba)}',
        sinkronTerakhir: detail.sinkronTerakhir,
      ),
      const _JudulBagian('Riwayat estimasi'),
      DaftarEstimasi(detail.riwayatEstimasi),
      const _JudulBagian('Tindak lanjut'),
      if (detail.tindakLanjut.isEmpty)
        const Keterangan('Belum ada tindak lanjut.')
      else
        Kartu(
          child: GarisWaktu(
            butir: [
              for (final satu in detail.tindakLanjut.reversed)
                (
                  judul: satu.hasil,
                  isi: satu.catatan,
                  keterangan: [
                    formatTanggalJam(satu.waktu.toLocal()),
                    satu.caraKontak,
                    satu.pelaku,
                  ].join(' · '),
                ),
            ],
          ),
        ),
      if (aktif)
        DuaIsian(
          kiri: catat,
          kanan: Tombol(
            label: 'Perbarui estimasi',
            gaya: GayaTombol.kedua,
            onTekan: () => onPerbaruiEstimasi(kasus.idPelayaran),
          ),
        )
      else
        catat,
      const BannerPesan(
        'Penanda ini bersifat administratif, bukan deteksi keadaan darurat.',
      ),
    ];
  }
}

class _JudulBagian extends StatelessWidget {
  const _JudulBagian(this.judul);

  final String judul;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(judul, style: Huruf.titleMd));
}
