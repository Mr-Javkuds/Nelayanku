import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../catatan/kerangka_catatan.dart';
import '../perbekalan/perbekalan.dart';
import 'biaya.dart';

/// Biaya operasional pelayaran dan biaya umum (NEL-14).
class HalamanBiaya extends ConsumerWidget {
  const HalamanBiaya({
    super.key,
    required this.onKembali,
    required this.onCatat,
    required this.onBuka,
    required this.onBukaPembelian,
  });

  final VoidCallback onKembali;
  final VoidCallback onCatat;

  /// Dipanggil dengan id lokal biaya yang ditekan.
  final ValueChanged<String> onBuka;

  /// Dipanggil dengan id lokal pembelian perbekalan yang ditekan.
  final ValueChanged<String> onBukaPembelian;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(isiBiayaProvider);
    final isi = hasil.value;

    void muatUlang() => ref
      ..invalidate(isiPerbekalanProvider)
      ..invalidate(isiBiayaProvider);

    return Scaffold(
      appBar: BarAtas(
        judul: 'Biaya',
        onKembali: onKembali,
        kanan: const [LencanaAntrean()],
      ),
      floatingActionButton: isi == null
          ? null
          : TombolTambah(label: 'Catat biaya', onTekan: onCatat),
      body: SingleChildScrollView(
        // Bawahnya longgar supaya baris terakhir tidak tertutup tombol tambah.
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          96,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.lg,
          children: [
            if (isi != null && hasil.hasError)
              BannerPesan(
                bacaGalat(hasil.error),
                nada: NadaBanner.galat,
                aksi: 'Coba lagi',
                onAksi: muatUlang,
              ),
            if (isi == null)
              KeadaanBelumDimuat(hasil, onCobaLagi: muatUlang)
            else if (isi.catatan.isEmpty)
              const KeadaanKosong(
                judul: 'Belum ada biaya',
                isi: 'Ketuk + untuk mencatat biaya pelayaran atau biaya umum.',
              )
            else
              ..._isi(isi),
          ],
        ),
      ),
    );
  }

  List<Widget> _isi(IsiBiaya isi) {
    final (:pelayaranIni, :umum, :pelayaranLain) = kelompokkanBiaya(isi);
    final aktif = isi.pelayaranAktif;

    return [
      if (aktif != null)
        KartuAngka(
          ikon: Ikon.payments,
          nilai: formatRupiah(totalBiaya(pelayaranIni)),
          label: 'Total biaya operasional ${tulisPelayaran(aktif)}',
        ),
      ..._bagian('Biaya pelayaran ini', pelayaranIni),
      ..._bagian('Biaya umum · belum dialokasikan', umum),
      ..._bagian('Biaya pelayaran sebelumnya', pelayaranLain, denganKode: true),
    ];
  }

  List<Widget> _bagian(
    String judul,
    List<CatatanBiaya> catatan, {
    bool denganKode = false,
  }) => [
    if (catatan.isNotEmpty) ...[
      Semantics(header: true, child: Text(judul, style: Huruf.titleMd)),
      KartuDaftar(
        baris: [
          for (final satu in catatan)
            _baris(
              satu.isian,
              denganKode: denganKode,
              onTekan: () => satu.pembelian
                  ? onBukaPembelian(satu.idLokal)
                  : onBuka(satu.idLokal),
            ),
        ],
      ),
    ],
  ];

  Widget _baris(
    IsianBiaya isian, {
    required bool denganKode,
    required VoidCallback onTekan,
  }) {
    final (:kategori, :tanggal, :jumlah, :keterangan, :pelayaran) = isian;
    return BarisDaftar(
      ikon: kategori.ikon,
      judul: keterangan ?? kategori.nilai,
      // Isi lengkapnya ada di formulir.
      barisJudul: 3,
      keterangan: [
        formatTanggal(tanggal),
        if (keterangan != null) kategori.nilai,
        if (denganKode && pelayaran != null) tulisPelayaran(pelayaran),
      ].join(' · '),
      nilai: formatRupiah(jumlah),
      onTekan: onTekan,
    );
  }
}
