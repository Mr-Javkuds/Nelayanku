import 'package:domain/domain.dart' show StatusPelayaran;
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../catatan/kerangka_catatan.dart';
import '../checklist/checklist.dart' show pelayaranChecklistProvider;
import '../hasil/hasil.dart' show isiHasilProvider;
import 'halaman_persinggahan.dart';

/// Daftar persinggahan milik satu pelayaran kapal di sesi, urut tanggal tiba.
final daftarPersinggahanProvider = StreamProvider.autoDispose
    .family<List<DataPersinggahanTampilan>, String>((ref, idPelayaran) {
      final db = ref.watch(databaseLokalProvider);
      final idKapal = ref.watch(sesiProvider.select((s) => s?.idKapal)) ?? '';
      return db
          .pantauPelayaran(idLokal: idPelayaran, idKapal: idKapal)
          .asyncExpand((data) {
            if (data == null) return Stream.value(const []);
            return (db.select(db.persinggahan)
                  ..where(
                    (t) =>
                        t.idLokalPelayaran.equals(idPelayaran) &
                        t.dihapusPada.isNull(),
                  )
                  ..orderBy([(t) => OrderingTerm.asc(t.tglTiba)]))
                .watch()
                .map(
                  (baris) => [
                    for (final b in baris)
                      DataPersinggahanTampilan(
                        idLokal: b.idLokal,
                        lokasi: b.lokasi,
                        tglTiba: DateTime.parse(b.tglTiba),
                        tglBerangkat: b.tglBerangkat == null
                            ? null
                            : DateTime.parse(b.tglBerangkat!),
                        catatan: b.catatan,
                      ),
                  ],
                );
          });
    }, retry: (_, _) => null);

String _rentangSingkat(DataPersinggahanTampilan item) {
  final tiba = 'tiba ${formatTanggal(item.tglTiba.toLocal())}';
  final berangkat = item.tglBerangkat;
  if (berangkat == null) return tiba;
  return '$tiba – berangkat ${formatTanggal(berangkat.toLocal())}';
}

/// Daftar persinggahan hanya-baca untuk tab Persinggahan di detail pelayaran.
class DaftarPersinggahan extends ConsumerWidget {
  const DaftarPersinggahan(this.idLokal, {super.key});

  final String idLokal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(daftarPersinggahanProvider(idLokal));
    if (hasil is! AsyncData<List<DataPersinggahanTampilan>>) {
      return KeadaanBelumDimuat(
        hasil,
        onCobaLagi: () => ref.invalidate(daftarPersinggahanProvider(idLokal)),
      );
    }
    if (hasil.value.isEmpty) {
      return const KeadaanKosong(judul: 'Belum ada persinggahan.');
    }
    return KartuDaftar(
      baris: [
        for (final item in hasil.value)
          BarisDaftar(
            ikon: Ikon.anchor,
            judul: item.lokasi,
            keterangan: [
              _rentangSingkat(item),
              if (item.catatan != null && item.catatan!.isNotEmpty)
                item.catatan!,
            ].join('\n'),
          ),
      ],
    );
  }
}

/// Layar persinggahan yang tersambung ke database lokal (NEL-13, SRS-F05).
class LayarPersinggahan extends ConsumerWidget {
  const LayarPersinggahan({
    super.key,
    required this.idLokalPelayaran,
    required this.onKembali,
    this.onPerbaruiEstimasi,
    this.idDiubah,
  });

  final String idLokalPelayaran;
  final VoidCallback onKembali;

  /// Bila diisi, ditawarkan setelah persinggahan berhasil tersimpan (NEL-06).
  final VoidCallback? onPerbaruiEstimasi;

  /// Bila diisi (dari NEL-16), langsung membuka form ubah persinggahan itu.
  final String? idDiubah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasilPelayaran = ref.watch(
      pelayaranChecklistProvider(idLokalPelayaran),
    );
    final pelayaran = switch (hasilPelayaran) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final hasilDaftar = ref.watch(daftarPersinggahanProvider(idLokalPelayaran));
    final daftar = switch (hasilDaftar) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (pelayaran == null || daftar == null) {
      return Scaffold(
        appBar: BarAtas(judul: 'Persinggahan', onKembali: onKembali),
        body: Padding(
          padding: const EdgeInsets.all(Jarak.tepiLayar),
          child: KeadaanBelumDimuat(
            pelayaran == null ? hasilPelayaran : hasilDaftar,
            onCobaLagi: () => ref
              ..invalidate(pelayaranChecklistProvider(idLokalPelayaran))
              ..invalidate(daftarPersinggahanProvider(idLokalPelayaran)),
          ),
        ),
      );
    }

    Future<String?> simpan(String? idLokal, IsianPersinggahan isian) async {
      final sesi = ref.read(sesiProvider);
      if (sesi == null) return 'Sesi berakhir. Masuk lagi.';
      final db = ref.read(databaseLokalProvider);
      final sekarang = DateTime.now().toUtc();
      try {
        final tolak = idLokal == null
            ? await db.catatPersinggahan(
                idLokalPelayaran: idLokalPelayaran,
                lokasi: isian.lokasi,
                tglTiba: isian.tglTiba,
                tglBerangkat: isian.tglBerangkat,
                catatan: isian.catatan,
                konfirmasiTanggal: isian.konfirmasiTanggal,
                waktuPerubahan: sekarang,
                sesi: sesi,
              )
            : await db.ubahPersinggahan(
                idLokal: idLokal,
                lokasi: isian.lokasi,
                tglTiba: isian.tglTiba,
                tglBerangkat: isian.tglBerangkat,
                catatan: isian.catatan,
                konfirmasiTanggal: isian.konfirmasiTanggal,
                waktuPerubahan: sekarang,
                sesi: sesi,
              );
        if (tolak == null) {
          ref.invalidate(isiHasilProvider);
          final tawarkan = onPerbaruiEstimasi;
          if (tawarkan != null && context.mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (!context.mounted) return;
              final ya = await tanyaKonfirmasi(
                context,
                judul: 'Perbarui estimasi pulang?',
                isi: 'Persinggahan tersimpan. Perbarui estimasi pulang sekarang?',
                labelSetuju: 'Perbarui',
              );
              if (ya && context.mounted) tawarkan();
            });
          }
        }
        return tolak?.pesan;
      } on GalatDatabase catch (g) {
        return '$g';
      }
    }

    Future<String?> hapus(String idLokal) async {
      final sesi = ref.read(sesiProvider);
      if (sesi == null) return 'Sesi berakhir. Masuk lagi.';
      try {
        final tolak = await ref
            .read(databaseLokalProvider)
            .hapusPersinggahan(
              idLokal: idLokal,
              dihapusPada: DateTime.now().toUtc(),
              sesi: sesi,
            );
        if (tolak == null) ref.invalidate(isiHasilProvider);
        return tolak?.pesan;
      } on GalatDatabase catch (g) {
        return '$g';
      }
    }

    final bisaDiubah = pelayaran.status == StatusPelayaran.berlayar.teks;
    final awalRentang = pelayaran.waktuBerangkat?.toLocal();
    final akhirRentang = DateTime.now();

    final targetId = idDiubah;
    if (targetId != null) {
      final awal = daftar.where((d) => d.idLokal == targetId).firstOrNull;
      if (awal == null) {
        return Scaffold(
          appBar: BarAtas(judul: 'Ubah persinggahan', onKembali: onKembali),
          body: const Padding(
            padding: EdgeInsets.all(Jarak.tepiLayar),
            child: KeadaanKosong(judul: 'Data tidak ditemukan.'),
          ),
        );
      }
      return HalamanFormPersinggahan(
        awal: awal,
        bisaDiubah: bisaDiubah,
        awalRentang: awalRentang,
        akhirRentang: akhirRentang,
        onKembali: onKembali,
        onSimpan: simpan,
        onHapus: hapus,
      );
    }

    return HalamanPersinggahan(
      daftar: daftar,
      bisaDiubah: bisaDiubah,
      awalRentang: awalRentang,
      akhirRentang: akhirRentang,
      onKembali: onKembali,
      onSimpan: simpan,
      onHapus: hapus,
    );
  }
}
