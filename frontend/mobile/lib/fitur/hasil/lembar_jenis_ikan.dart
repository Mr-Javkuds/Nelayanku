import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import 'hasil.dart';

Future<String?> tampilkanJenisIkanBaru(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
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

class _LembarJenisIkanState extends ConsumerState<_LembarJenisIkan> {
  final _nama = TextEditingController();
  final _keterangan = TextEditingController();
  String? _galatNama;
  String? galatUmum;
  bool menyimpan = false;

  @override
  void dispose() {
    _nama.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _tambah() async {
    if (_nama.text.trim().isEmpty) {
      setState(() => _galatNama = 'Nama ikan wajib diisi.');
      return;
    }
    setState(() {
      menyimpan = true;
      galatUmum = null;
    });
    try {
      final id = await ref
          .read(layananHasilProvider)
          .tambahJenis(
            nama: _nama.text,
            keterangan: _keterangan.text.trim().isEmpty
                ? null
                : _keterangan.text.trim(),
          );
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
        Navigator.pop(context, id);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => galatUmum = e is GalatCatatan
              ? e.pesan
              : 'Terjadi gangguan. Coba lagi nanti.',
        );
      }
    } finally {
      if (mounted) setState(() => menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Jarak.tepiLayar),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        IsianTeks(
          label: 'Nama ikan',
          wajib: true,
          controller: _nama,
          galat: _galatNama,
          onBerubah: (_) => setState(() => _galatNama = null),
        ),
        IsianTeks(label: 'Keterangan', controller: _keterangan),
        if (galatUmum != null) PesanGalat(galatUmum!),
        Tombol(label: 'Tambah jenis ikan', memuat: menyimpan, onTekan: _tambah),
      ],
    ),
  );
}
