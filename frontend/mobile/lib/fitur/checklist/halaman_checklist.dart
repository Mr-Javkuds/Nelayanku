import 'package:domain/domain.dart' show StatusPelayaran;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../../data/database_lokal.dart';
import '../../data/layanan_checklist_lokal.dart';
import '../../data/tabel_pelayaran.dart';
import '../catatan/catatan.dart';
import '../catatan/kerangka_catatan.dart';
import '../perbekalan/perbekalan.dart' show kategoriPerbekalan;
import 'checklist.dart';
import 'lembar_tambah_item.dart';

/// Checklist kesiapan satu pelayaran (NEL-08). Hanya bisa diubah saat
/// Persiapan.
class HalamanChecklist extends ConsumerWidget {
  const HalamanChecklist({
    super.key,
    required this.idLokalPelayaran,
    required this.onKembali,
  });

  final String idLokalPelayaran;
  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pelayaran = ref.watch(pelayaranChecklistProvider(idLokalPelayaran));
    final item = ref.watch(itemChecklistProvider(idLokalPelayaran));

    return Scaffold(
      appBar: BarAtas(
        judul: 'Checklist',
        onKembali: onKembali,
        kanan: const [LencanaAntrean()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        child: switch ((pelayaran, item)) {
          (AsyncData(value: final data?), AsyncData(value: final daftar)) =>
            _isi(context, data, daftar),
          _ => KeadaanBelumDimuat(
            pelayaran.hasError ? pelayaran : item,
            onCobaLagi: () {
              ref.invalidate(pelayaranChecklistProvider(idLokalPelayaran));
              ref.invalidate(itemChecklistProvider(idLokalPelayaran));
            },
          ),
        },
      ),
    );
  }

  Widget _isi(
    BuildContext context,
    DataPelayaran pelayaran,
    List<DataChecklist> daftar,
  ) {
    final bisaDiubah = pelayaran.status == StatusPelayaran.persiapan.teks;
    final belum = jumlahBelumSiap(daftar);
    // Kode dibuat server; sebelum sinkron belum ada.
    final kode = pelayaran.kode;
    final judul = kode == null
        ? 'Pelayaran baru · belum sinkron'
        : 'Pelayaran $kode';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        Keterangan('$judul (${pelayaran.status})'),
        if (daftar.isEmpty)
          const Keterangan('Belum ada item.')
        else if (belum > 0)
          BannerPesan('$belum item belum siap.', nada: NadaBanner.peringatan)
        else
          const BannerPesan(
            'Semua item siap atau dikecualikan.',
            nada: NadaBanner.sukses,
          ),
        for (final kategori in kategoriPerbekalan)
          if (daftar.any((i) => i.kategori == kategori)) ...[
            Semantics(
              header: true,
              child: Text(kategori, style: Huruf.titleMd),
            ),
            for (final satu in daftar.where((i) => i.kategori == kategori))
              _BarisItem(
                key: ValueKey(satu.idLokal),
                item: satu,
                bisaDiubah: bisaDiubah,
              ),
          ],
        if (bisaDiubah)
          Tombol(
            label: '+ Tambah item',
            gaya: GayaTombol.teks,
            onTekan: () => tampilkanTambahItem(context, pelayaran.idLokal),
          ),
        const BannerPesan(
          'Checklist membantu keputusan, bukan jaminan kapal aman.',
        ),
      ],
    );
  }
}

class _BarisItem extends ConsumerStatefulWidget {
  const _BarisItem({super.key, required this.item, required this.bisaDiubah});

  final DataChecklist item;
  final bool bisaDiubah;

  @override
  ConsumerState<_BarisItem> createState() => _BarisItemState();
}

class _BarisItemState extends ConsumerState<_BarisItem> {
  late final _alasan = TextEditingController(
    text: widget.item.alasanPengecualian,
  );

  /// Pilihan yang belum tersimpan. Dikecualikan tanpa alasan disimpan dulu
  /// sebagai Belum siap sampai alasannya diisi.
  String? _pilihan;
  String? _galatAlasan;
  String? _galat;

  @override
  void didUpdateWidget(_BarisItem lama) {
    super.didUpdateWidget(lama);
    if (widget.item == lama.item) return;
    final menungguAlasan =
        _pilihan == NilaiStatusChecklist.dikecualikan &&
        widget.item.status == NilaiStatusChecklist.belumSiap;
    if (!menungguAlasan) {
      _pilihan = null;
      _alasan.text = widget.item.alasanPengecualian ?? '';
    }
  }

  @override
  void dispose() {
    _alasan.dispose();
    super.dispose();
  }

  Future<void> _jalankan(
    Future<void> Function(LayananChecklistLokal) aksi,
  ) async {
    setState(() => _galat = null);
    try {
      await aksi(ref.read(layananChecklistProvider));
    } catch (galat) {
      if (!mounted) return;
      setState(() {
        _galat = bacaGalat(galat);
        _pilihan = null;
      });
    }
  }

  Future<void> _simpan(String status) => _jalankan(
    (layanan) => layanan.ubah(widget.item.idLokal, (
      namaItem: widget.item.namaItem,
      kategori: widget.item.kategori,
      status: status,
      alasan: _alasan.text,
    )),
  );

  void _pilih(String status) {
    setState(() {
      _pilihan = status;
      _galatAlasan = null;
    });
    if (status != NilaiStatusChecklist.dikecualikan) {
      _simpan(status);
    } else if (_alasan.text.trim().isEmpty &&
        widget.item.status != NilaiStatusChecklist.belumSiap) {
      _simpan(NilaiStatusChecklist.belumSiap);
    }
  }

  void _simpanAlasan() {
    if (_alasan.text.trim().isEmpty) {
      setState(
        () => _galatAlasan =
            'Isi alasan pengecualian untuk item ${widget.item.namaItem}.',
      );
      return;
    }
    _simpan(NilaiStatusChecklist.dikecualikan);
  }

  Future<void> _hapus() async {
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Hapus item ini?',
      isi: '${widget.item.namaItem} dihapus dari checklist.',
      labelSetuju: 'Hapus',
      bahaya: true,
    );
    if (!setuju || !mounted) return;
    await _jalankan((layanan) => layanan.hapus(widget.item.idLokal));
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final status = _pilihan ?? item.status;
    final dikecualikan = status == NilaiStatusChecklist.dikecualikan;
    final galat = _galat;

    if (!widget.bisaDiubah) {
      return BarisDaftar(
        judul: item.namaItem,
        keterangan: [item.status, ?item.alasanPengecualian].join(' · '),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.sm,
      children: [
        Row(
          children: [
            Expanded(child: Text(item.namaItem, style: Huruf.titleMd)),
            IconButton(
              tooltip: 'Hapus ${item.namaItem}',
              icon: const Icon(Ikon.delete),
              onPressed: _hapus,
            ),
          ],
        ),
        PilihanBerjajar<String>(
          opsi: const [
            OpsiPilihan(NilaiStatusChecklist.siap, 'Siap'),
            OpsiPilihan(NilaiStatusChecklist.belumSiap, 'Belum siap'),
            OpsiPilihan(NilaiStatusChecklist.dikecualikan, 'Dikecualikan'),
          ],
          nilai: status,
          onPilih: _pilih,
        ),
        if (dikecualikan) ...[
          IsianTeks(
            label: 'Alasan pengecualian',
            wajib: true,
            controller: _alasan,
            galat: _galatAlasan,
            onBerubah: (_) => setState(() => _galatAlasan = null),
            onSelesai: (_) => _simpanAlasan(),
          ),
          Tombol(
            label: 'Simpan alasan',
            gaya: GayaTombol.kedua,
            onTekan: _simpanAlasan,
          ),
        ],
        if (galat != null) PesanGalat(galat),
      ],
    );
  }
}
