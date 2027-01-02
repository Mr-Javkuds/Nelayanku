import 'package:domain/domain.dart'
    show Penolakan, StatusPelayaran, periksaUbahStatus;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../biaya/biaya.dart' show isiBiayaProvider;
import '../catatan/catatan.dart' show bacaGalat;
import '../catatan/kerangka_catatan.dart';
import '../hasil/hasil.dart' show isiHasilProvider;
import '../laba_rugi/laba_rugi.dart' show labaRugiProvider;
import '../laba_rugi/rekap_keuangan.dart';
import '../pantauan/pantauan.dart' show tulisBerat;
import '../perawatan/perawatan.dart' show isiPerawatanProvider;
import '../perbekalan/perbekalan.dart' show isiPerbekalanProvider;
import 'hasil_pelayaran.dart';

/// Satu pelayaran milik kapal di sesi. `null` bila tidak ada atau milik kapal
/// lain.
final _pelayaranProvider = StreamProvider.autoDispose
    .family<DataPelayaran?, String>((ref, idLokal) {
      final idKapal = ref.watch(sesiProvider.select((s) => s?.idKapal)) ?? '';
      return ref
          .watch(databaseLokalProvider)
          .pantauPelayaran(idLokal: idLokal, idKapal: idKapal)
          .map((data) => data?.pelayaran);
      // Supaya galat langsung tampil.
    }, retry: (_, _) => null);

/// Menutup pelayaran yang sedang Berlayar (NEL-07).
class HalamanTutupPelayaran extends ConsumerStatefulWidget {
  const HalamanTutupPelayaran({
    super.key,
    required this.idLokal,
    required this.onKembali,
    required this.onSelesai,
  });

  /// `id_lokal` pelayaran.
  final String idLokal;
  final VoidCallback onKembali;

  /// Dipanggil setelah pelayaran tersimpan sebagai Selesai.
  final VoidCallback onSelesai;

  @override
  ConsumerState<HalamanTutupPelayaran> createState() =>
      _HalamanTutupPelayaranState();
}

class _HalamanTutupPelayaranState extends ConsumerState<HalamanTutupPelayaran> {
  DateTime? _waktu;
  String? _galatWaktu;

  @override
  Widget build(BuildContext context) {
    final hasil = ref.watch(_pelayaranProvider(widget.idLokal));
    final pelayaran = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final hasilIkan = ref.watch(hasilPelayaranProvider(widget.idLokal));
    // Bukan `.value`, yang masih memuat angka akun lama saat memuat.
    final ikan = switch (hasilIkan) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final hasilRekap = ref.watch(labaRugiProvider(widget.idLokal));
    final rekap = switch (hasilRekap) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final berlayar = pelayaran?.status == StatusPelayaran.berlayar.teks;
    final selesai = pelayaran?.status == StatusPelayaran.selesai.teks;
    final waktuBerangkat = pelayaran?.waktuBerangkat;

    return KerangkaFormulir(
      judul: 'Tutup pelayaran',
      onKembali: widget.onKembali,
      kanan: const [LencanaAntrean()],
      aksi: berlayar && ikan != null && rekap != null
          ? Tombol(
              label: 'Tutup pelayaran',
              onTekan: () =>
                  _tutup(pelayaran!.kode, waktuBerangkat, ikan.tanggalTerakhir),
            )
          : null,
      child: pelayaran == null
          ? KeadaanBelumDimuat(
              hasil,
              onCobaLagi: () =>
                  ref.invalidate(_pelayaranProvider(widget.idLokal)),
            )
          : !berlayar
          ? BannerPesan(
              selesai
                  ? 'Pelayaran sudah Selesai dan hanya dapat dibaca.'
                  : 'Hanya pelayaran yang sedang Berlayar yang dapat ditutup.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Jarak.lg,
              children: [
                IsianTanggal(
                  label: 'Waktu pulang aktual',
                  wajib: true,
                  denganJam: true,
                  nilai: _waktu,
                  palingAwal: DateTime(2000),
                  palingAkhir: DateTime.now(),
                  galat: _galatWaktu,
                  onPilih: (waktu) => setState(() {
                    _waktu = waktu;
                    _galatWaktu = null;
                  }),
                ),
                Wrap(
                  spacing: Jarak.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Rekap pelayaran', style: Huruf.headlineMd),
                    const ChipLabel('sementara'),
                  ],
                ),
                if (ikan == null)
                  KeadaanBelumDimuat(
                    hasilIkan,
                    jumlah: 1,
                    onCobaLagi: () =>
                        ref.invalidate(hasilPelayaranProvider(widget.idLokal)),
                  )
                else
                  KartuRekap(
                    judul: 'Stok sisa ikan',
                    baris: [
                      if (ikan.stok.isEmpty)
                        (label: 'Belum ada tangkapan.', nilai: ''),
                      for (final satu in ikan.stok)
                        (
                          label: satu.namaIkan,
                          nilai: tulisBerat(satu.stokX100),
                        ),
                    ],
                  ),
                if (rekap == null)
                  KeadaanBelumDimuat(
                    hasilRekap,
                    jumlah: 1,
                    onCobaLagi: _muatUlang,
                  )
                else ...[
                  if (rekap.keuangan.perluDicek) const PeringatanDicek(),
                  RekapKeuangan(rekap.keuangan, denganHasil: true),
                ],
                const Keterangan(
                  'Setelah ditutup, data pelayaran tidak dapat diubah.',
                ),
              ],
            ),
    );
  }

  /// Semua sumber rekap, seperti di layar laba/rugi.
  void _muatUlang() => ref
    ..invalidate(isiPerbekalanProvider)
    ..invalidate(isiBiayaProvider)
    ..invalidate(isiPerawatanProvider)
    ..invalidate(labaRugiProvider(widget.idLokal));

  Future<void> _tutup(
    String? kode,
    DateTime? waktuBerangkat,
    DateTime? hasilTerakhir,
  ) async {
    // Diperiksa sebelum dialog supaya isian yang salah langsung ditandai.
    final salah = periksaUbahStatus(
      dari: StatusPelayaran.berlayar,
      ke: StatusPelayaran.selesai,
      totalItem: 0,
      itemBelumSiap: 0,
      sekarang: DateTime.now().toUtc(),
      waktuBerangkat: waktuBerangkat,
      waktuPulang: _waktu?.toUtc(),
    );
    if (salah != null) {
      setState(() => _galatWaktu = salah.pesan);
      return;
    }

    // Tanggalnya saja yang dibandingkan, menurut waktu setempat.
    if (hasilTerakhir != null &&
        DateUtils.dateOnly(_waktu!).isBefore(hasilTerakhir)) {
      final setuju = await tanyaKonfirmasi(
        context,
        judul: 'Waktu pulang lebih awal',
        isi:
            'Tangkapan atau penjualan terakhir tercatat '
            '${formatTanggal(hasilTerakhir)}, setelah waktu pulang. '
            'Tetap lanjut?',
        labelSetuju: 'Tetap lanjut',
        labelBatal: 'Batal',
      );
      if (!setuju || !mounted) return;
    }

    final int jumlahDitolak;
    try {
      jumlahDitolak = await ref
          .read(databaseLokalProvider)
          .hitungDitolakPelayaran(widget.idLokal);
    } catch (galat) {
      if (mounted) tampilkanPesanSingkat(context, bacaGalat(galat));
      return;
    }
    if (!mounted) return;

    final jawaban = await showDialog<({Penolakan? ditolak})>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _DialogTutup(
        idLokal: widget.idLokal,
        judul: 'Tutup ${kode ?? 'pelayaran ini'}?',
        waktu: _waktu!,
        jumlahDitolak: jumlahDitolak,
      ),
    );
    if (jawaban == null || !mounted) return;
    final ditolak = jawaban.ditolak;
    if (ditolak != null) {
      setState(() => _galatWaktu = ditolak.pesan);
      return;
    }
    tampilkanPesanSingkat(context, 'Tersimpan di HP · menunggu sinkron');
    widget.onSelesai();
  }
}

/// Konfirmasi yang langsung menyimpan status Selesai.
class _DialogTutup extends ConsumerStatefulWidget {
  const _DialogTutup({
    required this.idLokal,
    required this.judul,
    required this.waktu,
    required this.jumlahDitolak,
  });

  final String idLokal;
  final String judul;
  final DateTime waktu;

  /// Data pelayaran ini yang masih ada di "Perlu diperbaiki" (NEL-16).
  final int jumlahDitolak;

  @override
  ConsumerState<_DialogTutup> createState() => _DialogTutupState();
}

class _DialogTutupState extends ConsumerState<_DialogTutup>
    with PenyimpanCatatan {
  Future<void> _simpan() async {
    Penolakan? ditolak;
    // simpanCatatan mengabaikan ketukan kedua dan menampilkan gangguan.
    final selesai = await simpanCatatan((wadah) async {
      ditolak = await wadah
          .read(databaseLokalProvider)
          .ubahStatusPelayaran(
            idLokalPelayaran: widget.idLokal,
            statusBaru: StatusPelayaran.selesai,
            waktu: widget.waktu,
            waktuPerubahan: DateTime.now().toUtc(),
            sesi: wadah.read(sesiProvider)!,
          );
      if (ditolak == null) {
        wadah
          ..invalidate(isiHasilProvider)
          ..invalidate(labaRugiProvider(widget.idLokal));
      }
    });
    if (!selesai || !mounted || !masihTerbuka) return;
    Navigator.pop(context, (ditolak: ditolak));
  }

  @override
  Widget build(BuildContext context) {
    final galat = galatUmum;

    return PopScope(
      canPop: !menyimpan,
      child: DialogKonfirmasi(
        judul: widget.judul,
        isi: widget.jumlahDitolak == 0
            ? 'Setelah ditutup, data pelayaran tidak dapat diubah.'
            : '${widget.jumlahDitolak} data pelayaran ini ditolak server. '
                  'Setelah pelayaran ditutup, data itu tidak dapat diubah. '
                  'Perbaiki dulu di tab Sinkron, atau tetap tutup.',
        labelSetuju: 'Tutup pelayaran',
        onSetuju: menyimpan ? null : _simpan,
        onBatal: menyimpan ? null : () => Navigator.pop(context),
        tambahan: galat == null ? null : PesanGalat(galat),
      ),
    );
  }
}
