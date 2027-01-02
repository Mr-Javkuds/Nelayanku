import 'package:domain/domain.dart' show batasBeratKgX100, periksaBerat;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import '../laba_rugi/laba_rugi.dart' show labaRugiProvider;
import '../pantauan/pantauan.dart' show tulisBerat;
import '../pelayaran/hasil_pelayaran.dart' show hasilPelayaranProvider;
import 'hasil.dart';

/// Membuka lembar jenis ikan (NEL-12). Hasilnya id lokal jenis itu, atau
/// `null` bila batal.
typedef BukaJenisBaru = Future<String?> Function(
  BuildContext context, {
  String? idUbah,
});

/// Galat kolom berat, atau `null` bila sah.
String? galatBerat(int beratX100) => switch (periksaBerat(beratX100)) {
  null => null,
  _ when beratX100 <= 0 => 'Harus lebih dari 0.',
  _ => 'Maksimal ${tulisBerat(batasBeratKgX100)}.',
};

/// Mengembalikan [idJenis] bila masih ada di [isi.jenis], selain itu `null`.
String? idJenisMasihAda(IsiHasil isi, String? idJenis) =>
    idJenis != null && isi.jenis.any((satu) => satu.idLokal == idJenis)
    ? idJenis
    : null;

/// Kartu stok dan pilihan jenis ikan, sama di kedua formulir.
class JenisDanStok extends StatelessWidget {
  const JenisDanStok({
    super.key,
    required this.isi,
    required this.idJenis,
    required this.galat,
    required this.aktif,
    required this.onPilih,
    required this.onJenisBaru,
    this.tanpaPenjualan,
  });

  final IsiHasil isi;
  final String? idJenis;
  final String? galat;
  final bool aktif;
  final ValueChanged<String> onPilih;

  /// Bila kosong, tombolnya mati.
  final BukaJenisBaru? onJenisBaru;

  /// Penjualan yang sedang diubah, lihat [stokX100].
  final String? tanpaPenjualan;

  @override
  Widget build(BuildContext context) {
    final onJenisBaru = this.onJenisBaru;
    final pilihan = {for (final satu in isi.jenis) satu.idLokal: satu.namaIkan};
    final idJenis = this.idJenis;
    final nama = pilihan[idJenis];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        KartuAngka(
          ikon: Ikon.inventory2,
          nilai: idJenis == null || nama == null
              ? '-'
              : tulisBerat(
                  stokX100(isi, idJenis, tanpaPenjualan: tanpaPenjualan),
                ),
          label: 'Stok tersedia – ${nama ?? 'pilih jenis ikan'}',
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Jarak.sm,
          children: [
            Expanded(
              child: IsianPilihan<String>(
                label: 'Jenis ikan',
                wajib: true,
                nilai: idJenis,
                pilihan: pilihan,
                petunjuk: 'Pilih jenis ikan',
                galat: galat,
                aktif: aktif,
                onPilih: onPilih,
              ),
            ),
            Padding(
              // Sejajar dengan kolomnya, di bawah label.
              padding: const EdgeInsets.only(top: Jarak.xl),
              child: Tombol(
                label: 'baru',
                ikon: Ikon.add,
                gaya: GayaTombol.teks,
                onTekan: aktif && onJenisBaru != null
                    ? () async {
                        final id = await onJenisBaru(context);
                        if (id != null && context.mounted) onPilih(id);
                      }
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Cara menyimpan dan menghapus yang sama di kedua formulir.
mixin PenyimpanHasil<T extends ConsumerStatefulWidget> on PenyimpanCatatan<T> {
  /// Setelah berhasil, layar ubah ditutup bila [tutup], sedangkan formulir
  /// catat bisa langsung dipakai lagi. Hasilnya `true` bila berhasil.
  Future<bool> simpanHasil(
    Future<void> Function(LayananHasil layanan) aksi, {
    required bool tutup,
    String pesan = 'Tersimpan di HP · menunggu sinkron',
  }) async {
    final berhasil = await simpanCatatan((wadah) async {
      await aksi(wadah.read(layananHasilProvider));
      wadah
        ..invalidate(isiHasilProvider)
        ..invalidate(hasilPelayaranProvider)
        ..invalidate(labaRugiProvider);
    });
    if (!berhasil || !mounted) return berhasil;
    if (!tutup) setState(() => menyimpan = false);
    if (masihTerbuka) {
      tampilkanPesanSingkat(context, pesan);
      if (tutup) Navigator.pop(context);
    }
    return true;
  }

  Future<void> hapusHasil(
    String nama,
    Future<void> Function(LayananHasil layanan) aksi,
  ) async {
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Hapus $nama ini?',
      isi: 'Data yang dihapus tidak bisa dikembalikan.',
      labelSetuju: 'Hapus',
      bahaya: true,
    );
    if (!setuju || !mounted) return;
    await simpanHasil(
      aksi,
      tutup: true,
      pesan: 'Terhapus di HP · menunggu sinkron',
    );
  }
}
