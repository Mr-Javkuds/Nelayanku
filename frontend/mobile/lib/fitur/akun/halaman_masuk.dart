import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';

/// Layar masuk untuk Nelayan (NEL-01) dan Pengelola (PGL-01).
class HalamanMasuk extends ConsumerStatefulWidget {
  const HalamanMasuk({super.key});

  @override
  ConsumerState<HalamanMasuk> createState() => _HalamanMasukState();
}

class _HalamanMasukState extends ConsumerState<HalamanMasuk> {
  final _namaPengguna = TextEditingController();
  final _kataSandi = TextEditingController();

  bool _memuat = false;
  String? _galat;
  String? _galatNama;
  String? _galatSandi;

  @override
  void dispose() {
    _namaPengguna.dispose();
    _kataSandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    // Tombol selesai di keyboard tetap bisa ditekan saat tombol Masuk mati.
    if (_memuat) return;
    setState(() {
      _memuat = true;
      _galat = _galatNama = _galatSandi = null;
    });

    try {
      // Setelah berhasil, router membuka beranda sesuai peran.
      await ref
          .read(sesiProvider.notifier)
          .masuk(_namaPengguna.text.trim(), _kataSandi.text);
    } catch (galat) {
      _catatGalat(galat);
    }
    if (mounted) setState(() => _memuat = false);
  }

  void _catatGalat(Object galat) {
    if (galat is GalatServer) {
      _galatNama = galat.kolom['nama_pengguna'];
      _galatSandi = galat.kolom['kata_sandi'];
      // Galat yang sudah tampil di isian tidak diulang di banner.
      if (_galatNama != null || _galatSandi != null) return;
    }
    _galat = switch (galat) {
      GalatServer(:final pesan) => pesan,
      GalatKomunikasi(:final pesan) => pesan,
      GalatPermintaan(:final pesan) => pesan,
      _ => 'Gagal masuk. Coba lagi.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final galat = _galat;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Jarak.xl, 120, Jarak.xl, Jarak.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.lg,
          children: [
            const Center(child: _Logo()),
            Text(
              'NelayanKU',
              textAlign: TextAlign.center,
              style: Huruf.headlineLg.copyWith(color: Warna.primary),
            ),
            const SizedBox(height: Jarak.lg),
            Text(
              'Masuk',
              style: Huruf.headlineLg.copyWith(color: Warna.onSurface),
            ),
            IsianTeks(
              label: 'Nama pengguna',
              controller: _namaPengguna,
              galat: _galatNama,
            ),
            IsianSandi(
              label: 'Kata sandi',
              controller: _kataSandi,
              galat: _galatSandi,
              onSelesai: (_) => _masuk(),
            ),
            if (galat != null)
              Semantics(
                liveRegion: true,
                child: BannerPesan(galat, nada: NadaBanner.galat),
              ),
            Tombol(label: 'Masuk', memuat: _memuat, onTekan: _masuk),
            Text(
              'Lupa sandi? Hubungi Admin.',
              textAlign: TextAlign.center,
              style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
            ),
          ],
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
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Warna.primary,
        borderRadius: BorderRadius.circular(Sudut.xl),
      ),
      child: const Icon(Ikon.sailing, size: 40, color: Warna.onPrimary),
    );
  }
}
