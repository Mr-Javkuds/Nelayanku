import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'perbekalan.dart';

/// Huruf di HP dibesarkan sampai isi yang berdampingan tidak muat lagi.
bool hurufBesar(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 13;

/// Layar formulir dengan tombol utama yang menetap di bawah.
class KerangkaFormulir extends StatelessWidget {
  const KerangkaFormulir({
    super.key,
    required this.judul,
    required this.onKembali,
    required this.child,
    this.galat,
    this.aksi,
  });

  final String judul;
  final VoidCallback onKembali;
  final Widget child;

  /// Penolakan yang tidak menunjuk salah satu kolom. Tampil di atas [aksi]
  /// supaya terlihat tanpa menggulir layar.
  final String? galat;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    final galat = this.galat;
    final aksi = this.aksi;

    return Scaffold(
      appBar: BarAtas(judul: judul, onKembali: onKembali),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        child: child,
      ),
      bottomNavigationBar: aksi == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Jarak.tepiLayar,
                  Jarak.md,
                  Jarak.tepiLayar,
                  Jarak.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Jarak.md,
                  children: [if (galat != null) PesanGalat(galat), aksi],
                ),
              ),
            ),
    );
  }
}

/// Banner galat yang dibacakan pembaca layar begitu muncul.
class PesanGalat extends StatelessWidget {
  const PesanGalat(this.pesan, {super.key});

  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: BannerPesan(pesan, nada: NadaBanner.galat),
    );
  }
}

/// Pengganti isi layar selama datanya belum ada.
class BelumDimuat extends ConsumerWidget {
  const BelumDimuat({super.key, this.jumlah = 4, this.tinggi = 76});

  final int jumlah;
  final double tinggi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(isiPerbekalanProvider);
    if (hasil.isLoading) return KeadaanMemuat(jumlah: jumlah, tinggi: tinggi);

    return KeadaanGalat(
      isi: hasil.hasError ? bacaGalat(hasil.error) : 'Data tidak ditemukan.',
      onCobaLagi: () => ref.invalidate(isiPerbekalanProvider),
    );
  }
}

/// Dua kolom isian berdampingan, atau bersusun bila hurufnya besar.
class DuaIsian extends StatelessWidget {
  const DuaIsian({super.key, required this.kiri, required this.kanan});

  final Widget kiri;
  final Widget kanan;

  @override
  Widget build(BuildContext context) {
    if (hurufBesar(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [kiri, kanan],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Jarak.md,
      children: [
        Expanded(child: kiri),
        Expanded(child: kanan),
      ],
    );
  }
}

/// Keterangan kecil di bawah isian atau daftar.
class Keterangan extends StatelessWidget {
  const Keterangan(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Text(
      teks,
      style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
    );
  }
}

/// Cara menyimpan yang sama untuk semua formulir perbekalan.
mixin PenyimpanPerbekalan<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  bool menyimpan = false;
  String? galatUmum;

  /// Layar ini belum ditutup. Setelah ditutup pengguna, `mounted` masih benar
  /// sampai animasinya selesai, sehingga menutup lagi akan menutup layar di
  /// bawahnya.
  bool get masihTerbuka => ModalRoute.of(context)?.isCurrent ?? true;

  /// Menghasilkan `true` bila [aksi] berhasil.
  ///
  /// Daftarnya tetap dimuat ulang walau layar ini sudah ditutup, supaya
  /// perubahan yang tersimpan tidak terlihat hilang.
  Future<bool> simpan(Future<void> Function(LayananPerbekalan) aksi) async {
    // Ketukan kedua bisa masuk sebelum tombolnya sempat dimatikan.
    if (menyimpan) return false;
    final wadah = ProviderScope.containerOf(context, listen: false);
    setState(() {
      menyimpan = true;
      galatUmum = null;
    });
    try {
      await aksi(wadah.read(layananPerbekalanProvider));
      wadah.invalidate(isiPerbekalanProvider);
      return true;
    } catch (galat) {
      // Termasuk `Error`, supaya tombolnya tidak memuat terus tanpa pesan.
      if (mounted) {
        setState(() {
          menyimpan = false;
          galatUmum = bacaGalat(galat);
        });
      }
      return false;
    }
  }
}
