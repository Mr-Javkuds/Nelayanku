import 'package:domain/domain.dart'
    show Penolakan, StatusPelayaran, periksaUbahStatus;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../../data/stok_ikan_lokal.dart';
import '../biaya/biaya.dart' show isiBiayaProvider;
import '../catatan/kerangka_catatan.dart';
import '../laba_rugi/laba_rugi.dart' show labaRugiProvider;
import '../laba_rugi/rekap_keuangan.dart';
import '../pantauan/pantauan.dart' show StokIkan, tulisBerat;
import '../perawatan/perawatan.dart' show isiPerawatanProvider;
import '../perbekalan/perbekalan.dart' show isiPerbekalanProvider;

// `retry` dimatikan di kedua penyedia supaya galat langsung tampil.

/// Satu pelayaran milik kapal di sesi. `null` bila tidak ada atau milik kapal
/// lain.
final _pelayaranProvider = StreamProvider.autoDispose
    .family<DataPelayaran?, String>((ref, idLokal) {
      final idKapal = ref.watch(sesiProvider.select((s) => s?.idKapal)) ?? '';
      return ref
          .watch(databaseLokalProvider)
          .pantauPelayaran(idLokal: idLokal, idKapal: idKapal)
          .map((data) => data?.pelayaran);
    }, retry: (_, _) => null);

/// Stok sisa ikan pelayaran itu.
final _stokProvider = FutureProvider.autoDispose.family<List<StokIkan>, String>(
  (ref, idLokal) {
    final idKapal = ref.watch(sesiProvider.select((s) => s?.idKapal)) ?? '';
    return bacaStokIkan(ref.watch(databaseLokalProvider), idKapal, idLokal);
  },
  retry: (_, _) => null,
);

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
    final hasilStok = ref.watch(_stokProvider(widget.idLokal));
    // Bukan `.value`, yang masih memuat angka akun lama saat memuat.
    final stok = switch (hasilStok) {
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
      aksi: berlayar && stok != null && rekap != null
          ? Tombol(
              label: 'Tutup pelayaran',
              onTekan: () => _tutup(pelayaran!.kode, waktuBerangkat),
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
                if (stok == null)
                  KeadaanBelumDimuat(
                    hasilStok,
                    jumlah: 1,
                    onCobaLagi: () =>
                        ref.invalidate(_stokProvider(widget.idLokal)),
                  )
                else
                  KartuRekap(
                    judul: 'Stok sisa ikan',
                    baris: [
                      if (stok.isEmpty)
                        (label: 'Belum ada tangkapan.', nilai: ''),
                      for (final ikan in stok)
                        (
                          label: ikan.namaIkan,
                          nilai: tulisBerat(ikan.stokX100),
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

  Future<void> _tutup(String? kode, DateTime? waktuBerangkat) async {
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

    final jawaban = await showDialog<({Penolakan? ditolak})>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _DialogTutup(
        idLokal: widget.idLokal,
        judul: 'Tutup ${kode ?? 'pelayaran ini'}?',
        waktu: _waktu!,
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
  });

  final String idLokal;
  final String judul;
  final DateTime waktu;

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
        wadah.invalidate(labaRugiProvider(widget.idLokal));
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
        isi: 'Setelah ditutup, data pelayaran tidak dapat diubah.',
        labelSetuju: 'Tutup pelayaran',
        onSetuju: menyimpan ? null : _simpan,
        onBatal: menyimpan ? null : () => Navigator.pop(context),
        tambahan: galat == null ? null : PesanGalat(galat),
      ),
    );
  }
}
