import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../data/tabel_pelayaran.dart';
import '../catatan/kerangka_catatan.dart';
import '../perbekalan/perbekalan.dart' show kategoriPerbekalan;
import 'checklist.dart';

/// Lembar bawah untuk menambah item checklist (nama dan kategori).
Future<void> tampilkanTambahItem(BuildContext context, String idPelayaran) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        // Naik mengikuti papan ketik.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _LembarTambahItem(idPelayaran),
      ),
    );

class _LembarTambahItem extends ConsumerStatefulWidget {
  const _LembarTambahItem(this.idPelayaran);

  final String idPelayaran;

  @override
  ConsumerState<_LembarTambahItem> createState() => _LembarTambahItemState();
}

class _LembarTambahItemState extends ConsumerState<_LembarTambahItem>
    with PenyimpanCatatan<_LembarTambahItem> {
  final _nama = TextEditingController();
  String _kategori = kategoriPerbekalan.last;
  String? _galatNama;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _tambah() async {
    if (_nama.text.trim().isEmpty) {
      setState(() => _galatNama = 'Nama item wajib diisi.');
      return;
    }
    final berhasil = await simpanCatatan(
      (wadah) =>
          wadah.read(layananChecklistProvider).tambah(widget.idPelayaran, (
            namaItem: _nama.text,
            kategori: _kategori,
            status: NilaiStatusChecklist.belumSiap,
            alasan: null,
          )),
    );
    if (berhasil && mounted && masihTerbuka) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final galat = galatUmum;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Jarak.tepiLayar),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          IsianTeks(
            label: 'Nama item',
            wajib: true,
            controller: _nama,
            galat: _galatNama,
            onBerubah: (_) => setState(() => _galatNama = null),
          ),
          IsianPilihan<String>(
            label: 'Kategori',
            nilai: _kategori,
            pilihan: {for (final k in kategoriPerbekalan) k: k},
            onPilih: (k) => setState(() => _kategori = k),
          ),
          if (galat != null) PesanGalat(galat),
          Tombol(label: 'Tambah', memuat: menyimpan, onTekan: _tambah),
        ],
      ),
    );
  }
}
