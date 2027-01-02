import 'package:domain/domain.dart' show hitungTotalPenjualan;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../../data/stok_ikan_lokal.dart';
import '../catatan/kerangka_catatan.dart';
import '../pantauan/pantauan.dart' show StokIkan, terbaruDulu, tulisBerat;

typedef HasilPelayaran = ({
  /// Dari yang terbaru.
  List<DataTangkapan> tangkapan,
  List<DataPenjualan> penjualan,
  List<StokIkan> stok,

  /// Tanggal tangkapan atau penjualan yang paling akhir.
  DateTime? tanggalTerakhir,
});

/// Tangkapan, penjualan, dan stok satu pelayaran, termasuk yang sudah ditutup.
/// Kosong bila pelayarannya milik kapal lain.
final hasilPelayaranProvider = FutureProvider.autoDispose
    .family<HasilPelayaran, String>((ref, idLokal) async {
      final db = ref.watch(databaseLokalProvider);
      final idKapal = ref.watch(sesiProvider.select((s) => s?.idKapal)) ?? '';
      final milikKapal =
          await (db.select(db.pelayaran)
                ..where((t) => t.idLokal.equals(idLokal))
                ..where((t) => t.idKapal.equals(idKapal)))
              .getSingleOrNull();
      if (milikKapal == null) {
        return (
          tangkapan: <DataTangkapan>[],
          penjualan: <DataPenjualan>[],
          stok: <StokIkan>[],
          tanggalTerakhir: null,
        );
      }

      final tangkapan =
          await (db.select(db.tangkapan)
                ..where((t) => t.idLokalPelayaran.equals(idLokal))
                ..where((t) => t.dihapusPada.isNull()))
              .get();
      final penjualan =
          await (db.select(db.penjualan)
                ..where((t) => t.idLokalPelayaran.equals(idLokal))
                ..where((t) => t.dihapusPada.isNull()))
              .get();
      final tanggal = [
        for (final satu in tangkapan) DateTime.parse(satu.tanggal),
        for (final satu in penjualan) DateTime.parse(satu.tanggal),
      ]..sort();
      return (
        tangkapan: terbaruDulu(tangkapan, (t) => DateTime.parse(t.tanggal)),
        penjualan: terbaruDulu(penjualan, (p) => DateTime.parse(p.tanggal)),
        stok: await bacaStokIkan(db, idKapal, idLokal),
        tanggalTerakhir: tanggal.lastOrNull,
      );
      // Supaya galat langsung tampil.
    }, retry: (_, _) => null);

/// Daftar tangkapan dan penjualan satu pelayaran, hanya baca.
class DaftarHasil extends ConsumerWidget {
  const DaftarHasil(this.idLokal, {super.key});

  final String idLokal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(hasilPelayaranProvider(idLokal));
    if (hasil is! AsyncData<HasilPelayaran>) {
      return KeadaanBelumDimuat(
        hasil,
        onCobaLagi: () => ref.invalidate(hasilPelayaranProvider(idLokal)),
      );
    }
    final (:tangkapan, :penjualan, stok: _, tanggalTerakhir: _) = hasil.value;
    if (tangkapan.isEmpty && penjualan.isEmpty) {
      return const KeadaanKosong(
        gambar: Ilustrasi.jaring,
        judul: 'Belum ada tangkapan dan penjualan',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        ..._bagian('Tangkapan', [
          for (final satu in tangkapan)
            BarisDaftar(
              ikon: Ikon.setMeal,
              judul: '${satu.namaIkan} ${tulisBerat(satu.beratX100)}',
              keterangan: [
                formatTanggal(DateTime.parse(satu.tanggal)),
                ?satu.lokasiPerairan,
              ].join(' · '),
            ),
        ]),
        ..._bagian('Penjualan', [
          for (final satu in penjualan)
            BarisDaftar(
              ikon: Ikon.sell,
              judul: '${satu.namaIkan} ${tulisBerat(satu.jumlahX100)}',
              keterangan:
                  '${formatTanggal(DateTime.parse(satu.tanggal))} · '
                  '${satu.lokasi}',
              nilai: formatRupiah(
                hitungTotalPenjualan(
                  jumlahX100: satu.jumlahX100,
                  hargaPerKg: satu.hargaPerKg,
                ),
              ),
            ),
        ]),
      ],
    );
  }

  List<Widget> _bagian(String judul, List<Widget> baris) => [
    if (baris.isNotEmpty) ...[
      Semantics(header: true, child: Text(judul, style: Huruf.titleMd)),
      KartuDaftar(baris: baris),
    ],
  ];
}
