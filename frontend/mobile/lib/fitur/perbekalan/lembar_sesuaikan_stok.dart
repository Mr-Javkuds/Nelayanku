import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'kerangka_perbekalan.dart';
import 'perbekalan.dart';

enum HasilLembar { disesuaikan, ubahItem }

/// Lembar dari bawah layar untuk menyesuaikan stok [item] (SRS-F10).
///
/// Hasilnya `null` bila lembar ditutup tanpa memilih apa pun.
Future<HasilLembar?> tampilkanLembarSesuaikanStok(
  BuildContext context,
  ItemPerbekalan item,
) {
  return showModalBottomSheet<HasilLembar>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Warna.surfaceContainerLowest,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Sudut.xl)),
    ),
    builder: (_) => _LembarSesuaikanStok(item),
  );
}

class _LembarSesuaikanStok extends ConsumerStatefulWidget {
  const _LembarSesuaikanStok(this.item);

  final ItemPerbekalan item;

  @override
  ConsumerState<_LembarSesuaikanStok> createState() =>
      _LembarSesuaikanStokState();
}

class _LembarSesuaikanStokState extends ConsumerState<_LembarSesuaikanStok>
    with
        PenyimpanCatatan<_LembarSesuaikanStok>,
        PenyimpanPerbekalan<_LembarSesuaikanStok> {
  final _stok = TextEditingController();
  final _alasan = TextEditingController();
  String? _galatStok;
  String? _galatAlasan;

  @override
  void dispose() {
    _stok.dispose();
    _alasan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final stok = bacaAngka(_stok.text, desimal: 2);
    final alasan = _alasan.text.trim();
    setState(() {
      galatUmum = null;
      _galatStok = stok == null ? 'Stok baru wajib diisi.' : null;
      _galatAlasan = alasan.isEmpty ? 'Alasan penyesuaian wajib diisi.' : null;
    });
    if (stok == null || alasan.isEmpty) return;

    final berhasil = await simpan(
      (layanan) => layanan.sesuaikanStok(
        widget.item.idLokal,
        stokBaruX100: stok,
        alasan: alasan,
      ),
    );
    if (!berhasil || !mounted || !masihTerbuka) return;
    Navigator.pop(context, HasilLembar.disesuaikan);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isian = item.isian;
    final stok = tulisJumlah(item.stokX100, isian.satuan);
    final minimum = tulisJumlah(isian.minimumX100, isian.satuan);
    final galatUmum = this.galatUmum;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Jarak.tepiLayar,
        Jarak.md,
        Jarak.tepiLayar,
        // Naik mengikuti papan ketik.
        Jarak.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: Warna.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text('Sesuaikan stok · ${isian.nama}', style: Huruf.headlineMd),
          Text(
            'Stok saat ini $stok · minimum $minimum',
            style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
          ),
          IsianAngka(
            label: 'Stok baru',
            wajib: true,
            controller: _stok,
            desimal: 2,
            satuan: isian.satuan,
            galat: _galatStok,
            aktif: !menyimpan,
            onBerubah: (_) => setState(() => _galatStok = null),
          ),
          IsianTeks(
            label: 'Alasan',
            wajib: true,
            controller: _alasan,
            petunjuk: 'mis. es mencair, solar terpakai',
            baris: 3,
            galat: _galatAlasan,
            aktif: !menyimpan,
            onBerubah: (_) => setState(() => _galatAlasan = null),
          ),
          if ((item.diubahOleh, item.diubahPada) case (
            final nama?,
            final waktu?,
          ))
            Keterangan(
              'Terakhir diubah $nama, ${formatTanggal(waktu.toLocal())}',
            ),
          if (galatUmum != null) PesanGalat(galatUmum),
          Tombol(label: 'Sesuaikan stok', memuat: menyimpan, onTekan: _simpan),
          Tombol(
            label: 'Ubah item',
            gaya: GayaTombol.teks,
            ukuran: UkuranTombol.sedang,
            onTekan: menyimpan
                ? null
                : () => Navigator.pop(context, HasilLembar.ubahItem),
          ),
        ],
      ),
    );
  }
}
