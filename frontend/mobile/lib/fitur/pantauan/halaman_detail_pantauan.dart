import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import 'isi_tab_pantauan.dart';
import 'kartu_pelayaran.dart';
import 'pantauan.dart';

/// Isi satu pelayaran, hanya baca (PGL-05).
class HalamanDetailPantauan extends ConsumerWidget {
  const HalamanDetailPantauan({
    super.key,
    required this.id,
    required this.onKembali,
    required this.onPerbaruiEstimasi,
  });

  /// Id pelayaran.
  final String id;
  final VoidCallback onKembali;

  /// Membuka layar perbarui estimasi pulang (PGL-06).
  final VoidCallback onPerbaruiEstimasi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(detailPelayaranProvider(id));
    final detail = hasil.value;

    return Scaffold(
      appBar: BarAtas(
        judul: detail?.pelayaran.kode ?? 'Detail pelayaran',
        onKembali: onKembali,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        child: detail == null
            ? KeadaanBelumDimuat(
                hasil,
                onCobaLagi: () => ref.invalidate(detailPelayaranProvider(id)),
              )
            : _Isi(detail, onPerbaruiEstimasi: onPerbaruiEstimasi),
      ),
    );
  }
}

class _Isi extends ConsumerStatefulWidget {
  const _Isi(this.detail, {required this.onPerbaruiEstimasi});

  final DetailPelayaran detail;
  final VoidCallback onPerbaruiEstimasi;

  @override
  ConsumerState<_Isi> createState() => _IsiState();
}

class _IsiState extends ConsumerState<_Isi> {
  TabPantauan _tab = TabPantauan.persinggahan;

  /// Nama nakhoda diambil dari kapalnya karena tidak ada di data pelayaran.
  String? _namaNakhoda(String idKapal) {
    final semua = ref.watch(daftarKapalProvider).value ?? const <KapalSaya>[];
    for (final kapal in semua) {
      if (kapal.id == idKapal) return kapal.namaNakhoda;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final pelayaran = detail.pelayaran;
    final sekarang = ref.watch(sekarangProvider)();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        TandaPelayaran(pelayaran, hanyaBaca: true),
        _KabarTerakhir(detail),
        KartuRekap(
          judul: 'Informasi pelayaran',
          baris: _informasi(pelayaran, sekarang),
        ),
        if (pelayaran.status.aktif)
          Tombol(
            label: 'Perbarui estimasi',
            gaya: GayaTombol.kedua,
            onTekan: widget.onPerbaruiEstimasi,
          )
        else
          BannerPesan(
            pelayaran.status == StatusPelayaran.selesai
                ? 'Pelayaran sudah selesai. Semua data hanya bisa dibaca.'
                : [
                    'Pelayaran dibatalkan sebelum berangkat.',
                    if (pelayaran.alasanBatal case final alasan?)
                      'Alasan: $alasan',
                  ].join(' '),
          ),
        TabKapsul(
          label: [for (final tab in TabPantauan.values) tab.label],
          aktif: _tab.index,
          onPilih: (urutan) =>
              setState(() => _tab = TabPantauan.values[urutan]),
        ),
        IsiTabPantauan(_tab, detail: detail, sekarang: sekarang),
      ],
    );
  }

  List<BarisRekap> _informasi(Pelayaran pelayaran, DateTime sekarang) {
    final estimasi = pelayaran.estimasiPulang.toLocal();
    final aktif = pelayaran.status.aktif;
    final nakhoda = _namaNakhoda(pelayaran.idKapal);

    return [
      // Nakhoda kapal bisa berganti, jadi untuk pelayaran lama namanya belum
      // tentu benar.
      if (aktif && nakhoda != null) (label: 'Nakhoda', nilai: nakhoda),
      (
        label: 'Rencana berangkat',
        nilai: formatTanggal(pelayaran.rencanaBerangkat),
      ),
      (label: 'Waktu berangkat', nilai: _waktu(pelayaran.waktuBerangkat)),
      (
        label: 'Estimasi pulang',
        nilai: [
          formatTanggal(estimasi),
          if (aktif) '(${tulisSisaHari(sisaHari(estimasi, sekarang))})',
        ].join(' '),
      ),
      (
        label: 'Waktu pulang aktual',
        nilai: _waktu(pelayaran.waktuPulangAktual),
      ),
    ];
  }

  static String _waktu(DateTime? waktu) =>
      waktu == null ? '–' : formatTanggalJam(waktu.toLocal());
}

class _KabarTerakhir extends StatelessWidget {
  const _KabarTerakhir(this.detail);

  final DetailPelayaran detail;

  @override
  Widget build(BuildContext context) {
    final diterima = detail.sinkronTerakhir;

    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.sm,
        children: [
          const Row(
            spacing: Jarak.sm,
            children: [
              Icon(Ikon.campaign, size: 20, color: Warna.primary),
              Expanded(child: Text('Kabar terakhir', style: Huruf.titleMd)),
            ],
          ),
          Text(
            kabarTerakhir(detail) ?? 'Belum ada catatan.',
            style: Huruf.bodyMd,
          ),
          Keterangan(
            diterima == null
                ? 'Belum ada data dari HP nelayan'
                : 'Data terakhir diterima '
                      '${formatTanggalJam(diterima.toLocal())}',
          ),
        ],
      ),
    );
  }
}
