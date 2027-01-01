import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../beranda_pengelola/beranda_pengelola.dart'
    show berandaPengelolaProvider;
import '../catatan/kerangka_catatan.dart';
import '../pantauan/pantauan.dart';
import '../pantauan/riwayat_estimasi.dart';
import 'estimasi.dart';

/// Memperbarui estimasi pulang satu pelayaran, untuk Pengelola (PGL-06).
class HalamanEstimasi extends ConsumerWidget {
  const HalamanEstimasi({super.key, required this.id, required this.onKembali});

  /// Id pelayaran.
  final String id;
  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(detailPelayaranProvider(id));
    final pelayaran = hasil.value?.pelayaran;
    final alasanTerakhir = alasanTerakhirNelayan(
      ref.watch(riwayatEstimasiProvider(id)).value ?? const [],
    );

    return KerangkaFormulir(
      judul: 'Perbarui estimasi',
      onKembali: onKembali,
      child: pelayaran == null
          ? KeadaanBelumDimuat(
              hasil,
              onCobaLagi: () => ref.invalidate(detailPelayaranProvider(id)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Jarak.lg,
              children: [
                _EstimasiSaatIni(pelayaran),
                if (alasanTerakhir != null) ...[
                  const _JudulBagian('Alasan terakhir dari nelayan'),
                  _Alasan(alasanTerakhir),
                ],
                if (pelayaran.status.aktif)
                  _Formulir(
                    key: ValueKey(id),
                    pelayaran: pelayaran,
                    onKembali: onKembali,
                  )
                else
                  const BannerPesan(pesanPelayaranDitutup),
                const _JudulBagian('Riwayat estimasi'),
                RiwayatEstimasi(id),
              ],
            ),
    );
  }
}

class _EstimasiSaatIni extends ConsumerWidget {
  const _EstimasiSaatIni(this.pelayaran);

  final Pelayaran pelayaran;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estimasi = pelayaran.estimasiPulang.toLocal();
    final sisa = sisaHari(estimasi, ref.watch(sekarangProvider)());
    final terlambat = pelayaran.terlambat;

    return KartuAngka(
      ikon: Ikon.schedule,
      nilai: formatTanggal(estimasi),
      label: [
        'Estimasi pulang saat ini',
        if (terlambat && sisa < 0)
          'terlambat ${-sisa} hari'
        else if (pelayaran.status.aktif)
          tulisSisaHari(sisa),
      ].join(' · '),
      nada: terlambat ? NadaAngka.peringatan : NadaAngka.netral,
    );
  }
}

class _Alasan extends StatelessWidget {
  const _Alasan(this.perubahan);

  final PerubahanEstimasi perubahan;

  @override
  Widget build(BuildContext context) {
    final (:alasan, :pelaku, :waktu, baru: _, lama: _, peranPelaku: _) =
        perubahan;

    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Jarak.xs,
        children: [
          Text(
            '“$alasan”',
            style: Huruf.bodyLg.copyWith(color: Warna.onSurface),
          ),
          Keterangan('$pelaku · ${formatTanggal(waktu.toLocal())}'),
        ],
      ),
    );
  }
}

class _JudulBagian extends StatelessWidget {
  const _JudulBagian(this.judul);

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Semantics(header: true, child: Text(judul, style: Huruf.titleMd));
  }
}

class _Formulir extends ConsumerStatefulWidget {
  const _Formulir({
    super.key,
    required this.pelayaran,
    required this.onKembali,
  });

  final Pelayaran pelayaran;
  final VoidCallback onKembali;

  @override
  ConsumerState<_Formulir> createState() => _FormulirState();
}

class _FormulirState extends ConsumerState<_Formulir>
    with PenyimpanCatatan<_Formulir> {
  final _alasan = TextEditingController();
  DateTime? _estimasi;
  String? _galatEstimasi;
  String? _galatAlasan;

  /// Data di server lebih baru daripada yang tampil.
  bool _perluMuatUlang = false;
  bool _memuatUlang = false;

  @override
  void dispose() {
    _alasan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final estimasi = _estimasi;
    final alasan = _alasan.text.trim();
    setState(() {
      galatUmum = null;
      _perluMuatUlang = false;
      _galatEstimasi = estimasi == null
          ? 'Estimasi pulang baru wajib diisi.'
          : null;
      _galatAlasan = alasan.isEmpty ? 'Alasan perubahan wajib diisi.' : null;
    });
    if (estimasi == null || alasan.isEmpty) return;

    final pelayaran = widget.pelayaran;
    final id = pelayaran.id;
    final IsianEstimasi isian = (
      estimasiBaru: estimasi.toUtc(),
      alasan: alasan,
      waktuPerubahan: ref.read(sekarangProvider)().toUtc(),
      versi: pelayaran.versi,
    );
    var kasusDireset = false;
    GalatEstimasi? penolakan;
    final berhasil = await simpanCatatan((wadah) async {
      try {
        kasusDireset = await wadah
            .read(layananEstimasiProvider)
            .perbarui(id, isian);
      } on GalatEstimasi catch (galat) {
        penolakan = galat;
        rethrow;
      }
      wadah
        ..invalidate(detailPelayaranProvider(id))
        ..invalidate(riwayatEstimasiProvider(id))
        ..invalidate(daftarPelayaranProvider(pelayaran.idKapal))
        ..invalidate(berandaPengelolaProvider(pelayaran.idKapal))
        // Tanda terlambat kapalnya ikut direset.
        ..invalidate(daftarKapalProvider);
    });
    if (!mounted) return;
    if (!berhasil) {
      // Isian sengaja dibiarkan supaya tidak perlu diketik ulang.
      setState(() {
        _galatEstimasi = penolakan?.galatEstimasi;
        _galatAlasan = penolakan?.galatAlasan;
        _perluMuatUlang = penolakan?.perluMuatUlang ?? false;
      });
      return;
    }
    if (!masihTerbuka) return;
    tampilkanPesanSingkat(
      context,
      kasusDireset
          ? 'Estimasi diperbarui. Hitungan keterlambatan direset.'
          : 'Estimasi diperbarui.',
    );
    widget.onKembali();
  }

  Future<void> _muatUlang() async {
    final id = widget.pelayaran.id;
    setState(() => _memuatUlang = true);
    String? galat;
    try {
      ref
        ..invalidate(riwayatEstimasiProvider(id))
        ..invalidate(detailPelayaranProvider(id));
      await ref.read(detailPelayaranProvider(id).future);
    } catch (penyebab) {
      galat = bacaGalat(penyebab);
    }
    if (!mounted) return;
    setState(() {
      _memuatUlang = false;
      _perluMuatUlang = galat != null;
      galatUmum = galat;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sibuk = menyimpan || _memuatUlang;
    final terhubung = ref.watch(adaKoneksiProvider);
    final galat = galatUmum;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        IsianTanggal(
          label: 'Estimasi pulang baru',
          wajib: true,
          denganJam: true,
          petunjuk: 'Pilih tanggal dan jam',
          nilai: _estimasi,
          // Tanggal yang sudah lewat tetap diterima, dan lama pelayaran tidak
          // dibatasi (D08).
          palingAwal: DateTime(2000),
          palingAkhir: DateTime(DateTime.now().year + 10, 12, 31),
          galat: _galatEstimasi,
          aktif: !sibuk,
          onPilih: (baru) => setState(() {
            _estimasi = baru;
            _galatEstimasi = null;
          }),
        ),
        IsianTeks(
          label: 'Alasan perubahan',
          wajib: true,
          controller: _alasan,
          petunjuk: 'mis. sudah dihubungi lewat radio, kapal menuju Tual',
          baris: 3,
          galat: _galatAlasan,
          aktif: !sibuk,
          onBerubah: (_) => setState(() => _galatAlasan = null),
        ),
        const Keterangan(
          'Perbarui hanya bila Anda sudah mendapat kabar dari kapal.',
        ),
        if (!terhubung) const BannerPesan('Perlu koneksi untuk menyimpan.'),
        if (galat != null)
          Semantics(
            liveRegion: true,
            child: BannerPesan(
              galat,
              nada: NadaBanner.galat,
              aksi: _perluMuatUlang ? 'Muat ulang' : null,
              onAksi: _perluMuatUlang ? _muatUlang : null,
            ),
          ),
        Tombol(
          label: 'Simpan',
          memuat: sibuk,
          onTekan: terhubung ? _simpan : null,
        ),
      ],
    );
  }
}
