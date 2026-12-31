import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'kerangka_perbekalan.dart';
import 'lembar_sesuaikan_stok.dart';
import 'perbekalan.dart';

/// Daftar stok dan pembelian perbekalan (NEL-09).
class HalamanPerbekalan extends ConsumerStatefulWidget {
  const HalamanPerbekalan({
    super.key,
    required this.onKembali,
    required this.onTambahItem,
    required this.onUbahItem,
    required this.onCatatPembelian,
    required this.onBukaPembelian,
  });

  final VoidCallback onKembali;
  final VoidCallback onTambahItem;

  /// Dipanggil dengan id lokal item.
  final ValueChanged<String> onUbahItem;
  final VoidCallback onCatatPembelian;

  /// Dipanggil dengan id lokal pembelian yang ditekan.
  final ValueChanged<String> onBukaPembelian;

  @override
  ConsumerState<HalamanPerbekalan> createState() => _HalamanPerbekalanState();
}

class _HalamanPerbekalanState extends ConsumerState<HalamanPerbekalan> {
  static const _tabStok = 0;

  int _tab = _tabStok;

  Future<void> _sesuaikan(ItemPerbekalan item) async {
    final hasil = await tampilkanLembarSesuaikanStok(context, item);
    if (!mounted) return;
    switch (hasil) {
      case HasilLembar.disesuaikan:
        tampilkanPesanSingkat(context, 'Stok disesuaikan');
      case HasilLembar.ubahItem:
        widget.onUbahItem(item.idLokal);
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasil = ref.watch(isiPerbekalanProvider);
    final isi = hasil.value;
    final diStok = _tab == _tabStok;
    final adaIsi =
        isi != null &&
        (diStok ? isi.item.isNotEmpty : isi.pembelian.isNotEmpty);

    return Scaffold(
      appBar: BarAtas(judul: 'Perbekalan', onKembali: widget.onKembali),
      // Saat masih kosong, tombol tambahnya sudah ada di tengah layar.
      floatingActionButton: adaIsi
          ? FloatingActionButton(
              tooltip: diStok ? 'Tambah perbekalan' : 'Catat pembelian',
              backgroundColor: Warna.primaryContainer,
              foregroundColor: Warna.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sudut.lg),
              ),
              onPressed: diStok ? widget.onTambahItem : widget.onCatatPembelian,
              child: const Icon(Ikon.add, size: 24),
            )
          : null,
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
            TabKapsul(
              label: const ['Stok', 'Pembelian'],
              aktif: _tab,
              penuh: true,
              onPilih: (tab) => setState(() => _tab = tab),
            ),
            if (isi != null && hasil.hasError)
              BannerPesan(
                bacaGalat(hasil.error),
                nada: NadaBanner.galat,
                aksi: 'Coba lagi',
                onAksi: () => ref.invalidate(isiPerbekalanProvider),
              ),
            if (isi == null)
              const BelumDimuat(jumlah: 3)
            else if (diStok)
              _DaftarStok(
                item: isi.item,
                onTekan: _sesuaikan,
                onTambah: widget.onTambahItem,
              )
            else
              _DaftarPembelian(
                isi: isi,
                onTekan: widget.onBukaPembelian,
                onCatat: widget.onCatatPembelian,
              ),
          ],
        ),
      ),
    );
  }
}

class _DaftarStok extends StatelessWidget {
  const _DaftarStok({
    required this.item,
    required this.onTekan,
    required this.onTambah,
  });

  final List<ItemPerbekalan> item;
  final ValueChanged<ItemPerbekalan> onTekan;
  final VoidCallback onTambah;

  static IconData _ikon(String kategori) => switch (kategori) {
    'BBM' => Ikon.localGasStation,
    'Es/Freezer' => Ikon.acUnit,
    'Makanan' => Ikon.riceBowl,
    'Suku cadang' || 'Perawatan kapal' => Ikon.build,
    _ => Ikon.inventory2,
  };

  @override
  Widget build(BuildContext context) {
    if (item.isEmpty) {
      return KeadaanKosong(
        judul: 'Belum ada perbekalan',
        labelAksi: 'Tambah perbekalan',
        onAksi: onTambah,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        KartuDaftar(
          baris: [
            // Yang perlu dibeli tampil lebih dulu.
            for (final satu in item)
              if (stokRendah(satu)) _baris(context, satu, rendah: true),
            for (final satu in item)
              if (!stokRendah(satu)) _baris(context, satu, rendah: false),
          ],
        ),
        const Keterangan('Ketuk item untuk menyesuaikan stok.'),
      ],
    );
  }

  Widget _baris(
    BuildContext context,
    ItemPerbekalan satu, {
    required bool rendah,
  }) {
    final isian = satu.isian;
    final stok = formatAngka(satu.stokX100, desimal: 2);
    final minimum = tulisJumlah(isian.minimumX100, isian.satuan);
    // Chip tidak muat di samping tulisan yang dibesarkan.
    final tandaDiBawah = rendah && hurufBesar(context);

    return BarisDaftar(
      ikon: _ikon(isian.kategori),
      judul: isian.nama,
      keterangan: [
        '${isian.kategori} · $stok / min $minimum',
        if (tandaDiBawah) 'stok rendah',
      ].join('\n'),
      kanan: rendah && !tandaDiBawah
          ? const ChipLabel('stok rendah', nada: NadaLabel.peringatan)
          : null,
      onTekan: () => onTekan(satu),
    );
  }
}

class _DaftarPembelian extends StatelessWidget {
  const _DaftarPembelian({
    required this.isi,
    required this.onTekan,
    required this.onCatat,
  });

  final IsiPerbekalan isi;
  final ValueChanged<String> onTekan;
  final VoidCallback onCatat;

  @override
  Widget build(BuildContext context) {
    if (isi.pembelian.isEmpty) {
      return KeadaanKosong(
        judul: 'Belum ada pembelian',
        labelAksi: 'Catat pembelian',
        onAksi: onCatat,
      );
    }

    final item = {for (final satu in isi.item) satu.idLokal: satu.isian};
    final terbaruDulu = [...isi.pembelian]
      ..sort((a, b) => b.isian.tanggal.compareTo(a.isian.tanggal));

    return KartuDaftar(
      baris: [
        for (final satu in terbaruDulu) _baris(satu, item[satu.isian.idItem]),
      ],
    );
  }

  Widget _baris(Pembelian satu, IsianItem? item) {
    final isian = satu.isian;
    final total = totalPembelian(
      kuantitasX100: isian.kuantitasX100,
      hargaSatuan: isian.hargaSatuan,
    );

    return BarisDaftar(
      judul: item?.nama ?? 'Perbekalan',
      keterangan: [
        [
          tulisJumlah(isian.kuantitasX100, item?.satuan ?? ''),
          ?isian.pemasok,
        ].join(' · '),
        [
          formatTanggal(isian.tanggal),
          switch (isian.pelayaran) {
            final pelayaran? => tulisPelayaran(pelayaran),
            null => 'Tanpa pelayaran',
          },
        ].join(' · '),
      ].join('\n'),
      nilai: total == null ? null : formatRupiah(total),
      onTekan: () => onTekan(satu.idLokal),
    );
  }
}
