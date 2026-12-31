import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../data/galat.dart';
import '../data/sesi.dart';
import 'alamat.dart';

/// Menu samping dan bar atas yang membungkus semua halaman setelah login.
class KerangkaWeb extends StatelessWidget {
  const KerangkaWeb({super.key, required this.alamat, required this.child});

  /// Di bawah lebar ini halaman digeser ke samping, bukan dimampatkan.
  static const _lebarMinimal = 960.0;

  final String alamat;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, batas) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: max(batas.maxWidth, _lebarMinimal),
            height: batas.maxHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MenuSamping(alamat: alamat),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _BarAtas(),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Isi halaman: bisa digulir dan lebarnya paling besar 1040.
class IsiHalaman extends StatelessWidget {
  const IsiHalaman({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: Jarak.xxl,
        vertical: Jarak.xxl + Jarak.sm,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Jarak.bagian,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _MenuSamping extends StatelessWidget {
  const _MenuSamping({required this.alamat});

  static const _menu = [
    (ikon: Ikon.dashboard, label: 'Beranda', alamat: ruteBeranda),
    (ikon: Ikon.manageAccounts, label: 'Akun', alamat: ruteAkun),
    (ikon: Ikon.info, label: 'Tentang', alamat: ruteTentang),
  ];

  final String alamat;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Material(
        color: Warna.surfaceContainerLow,
        shape: const Border(right: BorderSide(color: Warna.outlineVariant)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: Jarak.md,
            vertical: Jarak.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Jarak.xs,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: Jarak.md,
                  bottom: Jarak.xl,
                ),
                child: Row(
                  spacing: Jarak.sm,
                  children: [
                    const Icon(Ikon.sailing, size: 28, color: Warna.primary),
                    Expanded(
                      child: Text(
                        'NelayanKU Admin',
                        style: Huruf.titleMd.copyWith(color: Warna.primary),
                      ),
                    ),
                  ],
                ),
              ),
              for (final menu in _menu)
                _TombolMenu(
                  ikon: menu.ikon,
                  label: menu.label,
                  aktif:
                      alamat == menu.alamat ||
                      alamat.startsWith('${menu.alamat}/'),
                  onTekan: () => context.go(menu.alamat),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TombolMenu extends StatelessWidget {
  const _TombolMenu({
    required this.ikon,
    required this.label,
    required this.aktif,
    required this.onTekan,
  });

  final IconData ikon;
  final String label;
  final bool aktif;
  final VoidCallback onTekan;

  @override
  Widget build(BuildContext context) {
    final warna = aktif ? Warna.onSecondaryContainer : Warna.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: aktif,
      child: Material(
        color: aktif ? Warna.secondaryContainer : Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTekan,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Sentuh.minimal),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Jarak.lg),
              child: Row(
                spacing: Jarak.md,
                children: [
                  Icon(ikon, color: warna),
                  Expanded(
                    child: Text(
                      label,
                      style: Huruf.labelLg.copyWith(color: warna),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarAtas extends ConsumerStatefulWidget {
  const _BarAtas();

  @override
  ConsumerState<_BarAtas> createState() => _BarAtasState();
}

class _BarAtasState extends ConsumerState<_BarAtas> {
  bool _memuat = false;

  Future<void> _keluar() async {
    setState(() => _memuat = true);
    try {
      await ref.read(sesiProvider.notifier).keluar();
    } on GalatLayanan catch (galat) {
      if (mounted) tampilkanPesanSingkat(context, galat.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kosong sesaat setelah keluar, sebelum halaman masuk terbuka.
    final nama = ref.watch(sesiProvider) ?? '';

    return SizedBox(
      height: 64,
      child: Material(
        color: Warna.surfaceContainerLowest,
        shape: const Border(bottom: BorderSide(color: Warna.outlineVariant)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Jarak.xxl),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: Jarak.md,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Warna.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    nama.characters.take(1).string,
                    style: Huruf.labelLg.copyWith(
                      color: Warna.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Huruf.labelLg.copyWith(color: Warna.onSurface),
                ),
              ),
              Tombol(
                label: 'Keluar',
                gaya: GayaTombol.teks,
                ukuran: UkuranTombol.sedang,
                ikon: Ikon.logout,
                memuat: _memuat,
                onTekan: _keluar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
