import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'catatan.dart';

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
    this.kanan = const [],
    this.galat,
    this.aksi,
  });

  final String judul;
  final VoidCallback onKembali;
  final Widget child;

  /// Isi kanan bar atas. Layar Nelayan mengisinya dengan lencana antrean,
  /// sedangkan layar Pengelola tidak punya antrean.
  final List<Widget> kanan;

  /// Penolakan yang tidak menunjuk salah satu kolom. Tampil di atas [aksi]
  /// supaya terlihat tanpa menggulir layar.
  final String? galat;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    final galat = this.galat;
    final aksi = this.aksi;

    return Scaffold(
      appBar: BarAtas(judul: judul, onKembali: onKembali, kanan: kanan),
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
class KeadaanBelumDimuat extends StatelessWidget {
  const KeadaanBelumDimuat(
    this.hasil, {
    super.key,
    required this.onCobaLagi,
    this.jumlah = 4,
    this.tinggi = 76,
  });

  final AsyncValue<Object?> hasil;
  final VoidCallback onCobaLagi;
  final int jumlah;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    if (hasil.isLoading) return KeadaanMemuat(jumlah: jumlah, tinggi: tinggi);

    return KeadaanGalat(
      isi: hasil.hasError ? bacaGalat(hasil.error) : 'Data tidak ditemukan.',
      onCobaLagi: onCobaLagi,
    );
  }
}

/// Tombol mengambang untuk menambah data.
class TombolTambah extends StatelessWidget {
  const TombolTambah({super.key, required this.label, required this.onTekan});

  /// Dibacakan pembaca layar, misalnya `Catat perawatan`.
  final String label;
  final VoidCallback onTekan;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      tooltip: label,
      backgroundColor: Warna.primaryContainer,
      foregroundColor: Warna.onPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sudut.lg),
      ),
      onPressed: onTekan,
      child: const Icon(Ikon.add, size: 24),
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

/// Cara menyimpan yang sama untuk semua formulir di tab Catatan.
mixin PenyimpanCatatan<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool menyimpan = false;
  String? galatUmum;

  /// Layar ini belum ditutup. Setelah ditutup pengguna, `mounted` masih benar
  /// sampai animasinya selesai, sehingga menutup lagi akan menutup layar di
  /// bawahnya.
  bool get masihTerbuka => ModalRoute.of(context)?.isCurrent ?? true;

  /// Menghasilkan `true` bila [aksi] berhasil.
  ///
  /// [aksi] memakai wadah provider, bukan `ref`, supaya daftarnya tetap dimuat
  /// ulang walau layar ini sudah ditutup.
  Future<bool> simpanCatatan(
    Future<void> Function(ProviderContainer wadah) aksi,
  ) async {
    // Ketukan kedua bisa masuk sebelum tombolnya sempat dimatikan.
    if (menyimpan) return false;
    final wadah = ProviderScope.containerOf(context, listen: false);
    setState(() {
      menyimpan = true;
      galatUmum = null;
    });
    try {
      await aksi(wadah);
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
