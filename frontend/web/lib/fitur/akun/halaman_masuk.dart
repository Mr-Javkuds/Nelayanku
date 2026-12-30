import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../data/galat.dart';
import '../../data/sesi.dart';

/// Login web admin (ADM-01).
class HalamanMasuk extends ConsumerStatefulWidget {
  const HalamanMasuk({super.key});

  @override
  ConsumerState<HalamanMasuk> createState() => _HalamanMasukState();
}

class _HalamanMasukState extends ConsumerState<HalamanMasuk> {
  final _namaPengguna = TextEditingController();
  final _kataSandi = TextEditingController();

  GalatLayanan? _galat;
  Map<String, String> _galatKolom = const {};
  bool _memuat = false;

  bool get _terkunci => _galat?.akunTerkunci ?? false;

  @override
  void dispose() {
    _namaPengguna.dispose();
    _kataSandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    // Tombol Enter tetap bisa ditekan walaupun tombol Masuk sedang mati.
    if (_memuat || _terkunci) return;

    final namaPengguna = _namaPengguna.text.trim();
    final kataSandi = _kataSandi.text;
    final galatIsian = {
      if (namaPengguna.isEmpty)
        'nama_pengguna': 'Nama pengguna wajib diisi.'
      else if (namaPengguna.length < 4 || namaPengguna.length > 50)
        'nama_pengguna': 'Nama pengguna harus 4–50 karakter.',
      if (kataSandi.isEmpty) 'kata_sandi': 'Kata sandi wajib diisi.',
    };
    setState(() {
      _galat = null;
      _galatKolom = galatIsian;
      _memuat = galatIsian.isEmpty;
    });
    if (galatIsian.isNotEmpty) return;

    GalatLayanan? galat;
    try {
      await ref
          .read(sesiProvider.notifier)
          .masuk(namaPengguna: namaPengguna, kataSandi: kataSandi);
    } on GalatLayanan catch (ditolak) {
      galat = ditolak;
    } finally {
      if (mounted) {
        setState(() {
          _galat = galat;
          _galatKolom = galat?.kolom ?? const {};
          _memuat = false;
        });
      }
    }
  }

  /// Pesan lama tidak berlaku lagi setelah isiannya diubah.
  void _hapusGalat() {
    if (_galat == null && _galatKolom.isEmpty) return;
    setState(() {
      _galat = null;
      _galatKolom = const {};
    });
  }

  @override
  Widget build(BuildContext context) {
    final galat = _galat;
    final abu = Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Jarak.tepiLayar),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(Jarak.xxl),
            decoration: BoxDecoration(
              color: Warna.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(Sudut.lg),
              border: Border.all(color: Warna.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Jarak.lg,
              children: [
                const Center(child: _Logo()),
                Text(
                  'NelayanKU Admin',
                  textAlign: TextAlign.center,
                  style: Huruf.headlineMd.copyWith(color: Warna.onSurface),
                ),
                Text(
                  'Masuk untuk mengelola akun.',
                  textAlign: TextAlign.center,
                  style: abu,
                ),
                IsianTeks(
                  label: 'Nama pengguna',
                  controller: _namaPengguna,
                  galat: _galatKolom['nama_pengguna'],
                  onBerubah: (_) => _hapusGalat(),
                  onSelesai: (_) => _masuk(),
                ),
                IsianSandi(
                  label: 'Kata sandi',
                  controller: _kataSandi,
                  galat: _galatKolom['kata_sandi'],
                  onBerubah: (_) => _hapusGalat(),
                  onSelesai: (_) => _masuk(),
                ),
                if (galat != null)
                  Semantics(
                    liveRegion: true,
                    child: BannerPesan(
                      galat.pesan,
                      nada: galat.akunTerkunci
                          ? NadaBanner.peringatan
                          : NadaBanner.galat,
                    ),
                  ),
                Tombol(
                  label: 'Masuk',
                  memuat: _memuat,
                  onTekan: _terkunci ? null : _masuk,
                ),
                Text(
                  'Lupa sandi? Hubungi admin lain.',
                  textAlign: TextAlign.center,
                  style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Warna.primary,
        borderRadius: BorderRadius.circular(Sudut.lg),
      ),
      child: const Icon(Ikon.sailing, size: 32, color: Warna.onPrimary),
    );
  }
}
