import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import '../pantauan/menu_pengelola.dart';
import 'keterlambatan.dart';

/// Kasus keterlambatan di semua kapal Pengelola (PGL-07).
class HalamanKeterlambatan extends StatefulWidget {
  const HalamanKeterlambatan({
    super.key,
    required this.onPilihTab,
    required this.onBuka,
  });

  final ValueChanged<int> onPilihTab;

  /// Dipanggil dengan id kasus yang ditekan.
  final ValueChanged<String> onBuka;

  @override
  State<HalamanKeterlambatan> createState() => _HalamanKeterlambatanState();
}

class _HalamanKeterlambatanState extends State<HalamanKeterlambatan> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BarAtas(judul: 'Keterlambatan'),
      bottomNavigationBar: MenuPengelola(
        aktif: MenuPengelola.tabTerlambat,
        onPilih: widget.onPilihTab,
      ),
      body: SingleChildScrollView(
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
            TabKapsul(
              label: const ['Aktif', 'Riwayat'],
              aktif: _tab,
              penuh: true,
              onPilih: (tab) => setState(() => _tab = tab),
            ),
            _Daftar(aktif: _tab == 0, onBuka: widget.onBuka),
          ],
        ),
      ),
    );
  }
}

class _Daftar extends ConsumerWidget {
  const _Daftar({required this.aktif, required this.onBuka});

  final bool aktif;
  final ValueChanged<String> onBuka;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = daftarKasusProvider(aktif);
    final hasil = ref.watch(provider);
    // Bukan `.value`, yang masih memuat data akun lama saat akun berganti.
    final semua = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (semua == null) {
      return KeadaanBelumDimuat(
        hasil,
        jumlah: 2,
        tinggi: 190,
        onCobaLagi: () => ref.invalidate(provider),
      );
    }
    if (semua.isEmpty) {
      return aktif
          ? const KeadaanKosong(
              gambar: Ilustrasi.selesai,
              judul: 'Tidak ada keterlambatan.',
            )
          : const KeadaanKosong(judul: 'Belum ada riwayat keterlambatan.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        for (final satu in semua)
          _KartuKasus(satu, onTekan: () => onBuka(satu.id)),
      ],
    );
  }
}

class _KartuKasus extends StatelessWidget {
  const _KartuKasus(this.kasus, {required this.onTekan});

  final Kasus kasus;
  final VoidCallback onTekan;

  @override
  Widget build(BuildContext context) {
    final terakhir = kasus.tindakLanjutTerakhir;

    return Kartu(
      onTekan: onTekan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.sm,
        children: [
          Text(
            '${kasus.namaKapal} · ${kasus.kodePelayaran}',
            style: Huruf.titleMd,
          ),
          Text(
            'Estimasi ${formatTanggal(kasus.estimasiAcuan.toLocal())}',
            style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
          ),
          TandaKasus(kasus),
          GarisTahap(
            tahap: [
              // Tanggalnya ada di layar detail.
              for (final (:label, :tercapai, keterangan: _) in tahapNotifikasi(
                kasus,
              ))
                (label: label, keterangan: null, tercapai: tercapai),
            ],
          ),
          Text(
            kasus.jumlahTindakLanjut == 0
                ? 'Belum ada tindak lanjut'
                : [
                    '${kasus.jumlahTindakLanjut} tindak lanjut',
                    if (terakhir != null)
                      'terakhir ${formatTanggal(terakhir.toLocal())}',
                  ].join(' · '),
            style: Huruf.bodyMd.copyWith(
              color:
                  kasus.jumlahTindakLanjut == 0 &&
                      kasus.status == StatusKasus.aktif
                  ? Warna.warning
                  : Warna.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lama terlambat, beserta kapan kasusnya ditutup.
class TandaKasus extends StatelessWidget {
  const TandaKasus(this.kasus, {super.key, this.denganLama = true});

  final Kasus kasus;
  final bool denganLama;

  @override
  Widget build(BuildContext context) {
    final aktif = kasus.status == StatusKasus.aktif;
    final ditutup = kasus.ditutupPada;

    return Wrap(
      spacing: Jarak.sm,
      runSpacing: Jarak.xs,
      children: [
        if (denganLama)
          ChipLabel(
            tulisTerlambat(kasus.hariTerlambat),
            nada: aktif ? NadaLabel.peringatan : NadaLabel.netral,
          ),
        if (!aktif)
          ChipLabel(
            [
              kasus.status.label,
              if (ditutup != null) formatTanggal(ditutup.toLocal()),
            ].join(' '),
            nada: kasus.status == StatusKasus.selesai
                ? NadaLabel.sukses
                : NadaLabel.info,
          ),
      ],
    );
  }
}
