import 'package:domain/domain.dart' show periksaNamaJenisIkan;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import 'hasil.dart';

/// Lembar bawah untuk menambah jenis ikan (NEL-12). Hasilnya id lokal jenis
/// itu, atau `null` bila batal.
Future<String?> tampilkanJenisIkanBaru(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        // Naik mengikuti papan ketik.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: const _LembarJenisIkan(),
      ),
    );

class _LembarJenisIkan extends ConsumerStatefulWidget {
  const _LembarJenisIkan();

  @override
  ConsumerState<_LembarJenisIkan> createState() => _LembarJenisIkanState();
}

class _LembarJenisIkanState extends ConsumerState<_LembarJenisIkan>
    with PenyimpanCatatan {
  final _nama = TextEditingController();
  final _keterangan = TextEditingController();
  String? _galatNama;

  @override
  void dispose() {
    _nama.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _tambah(List<JenisIkanKapal> jenis) async {
    final ditolak = periksaNamaJenisIkan(
      _nama.text,
      jenis.map((satu) => satu.namaIkan),
    );
    setState(() => _galatNama = ditolak?.pesan);
    if (ditolak != null) return;

    String? id;
    final berhasil = await simpanCatatan((wadah) async {
      id = await wadah
          .read(layananHasilProvider)
          .tambahJenis(nama: _nama.text, keterangan: _keterangan.text);
      // Di sini supaya daftarnya tetap dimuat ulang walau lembar sudah ditutup.
      wadah.invalidate(isiHasilProvider);
    });
    if (berhasil && mounted && masihTerbuka) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final galat = galatUmum;
    final jenis = switch (ref.watch(isiHasilProvider)) {
      AsyncData(:final value) => value.jenis,
      _ => const <JenisIkanKapal>[],
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Jarak.tepiLayar),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          Semantics(
            header: true,
            child: Text('Jenis ikan baru', style: Huruf.headlineMd),
          ),
          IsianTeks(
            label: 'Nama ikan',
            wajib: true,
            controller: _nama,
            galat: _galatNama,
            aktif: !menyimpan,
            onBerubah: (_) => setState(() => _galatNama = null),
          ),
          IsianTeks(
            label: 'Keterangan',
            controller: _keterangan,
            baris: 3,
            aktif: !menyimpan,
          ),
          if (galat != null) PesanGalat(galat),
          Tombol(
            label: 'Tambah jenis ikan',
            memuat: menyimpan,
            onTekan: () => _tambah(jenis),
          ),
        ],
      ),
    );
  }
}
