import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/koneksi_provider.dart' show adaKoneksiProvider;
import '../../app/sesi_provider.dart' show idPengelolaAktifProvider;
import '../catatan/kerangka_catatan.dart';
import 'keterlambatan.dart';

/// Mencatat hasil menghubungi kapal yang terlambat (PGL-09).
class HalamanTindakLanjut extends ConsumerStatefulWidget {
  const HalamanTindakLanjut({
    super.key,
    required this.id,
    required this.onKembali,
    required this.onPerbaruiEstimasi,
  });

  /// Id kasus.
  final String id;
  final VoidCallback onKembali;

  /// Membuka PGL-06 dengan id pelayarannya, menggantikan layar ini.
  final ValueChanged<String> onPerbaruiEstimasi;

  @override
  ConsumerState<HalamanTindakLanjut> createState() =>
      _HalamanTindakLanjutState();
}

class _HalamanTindakLanjutState extends ConsumerState<HalamanTindakLanjut>
    with PenyimpanCatatan {
  final _hasil = TextEditingController();
  final _catatan = TextEditingController();
  CaraKontak? _caraKontak;
  String? _galatCaraKontak;
  String? _galatHasil;

  /// Tombolnya tetap mati sampai layar ditutup, supaya tidak tercatat dua kali.
  bool _tersimpan = false;

  @override
  void dispose() {
    _hasil.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _simpan(Kasus kasus) async {
    final caraKontak = _caraKontak;
    final hasil = _hasil.text.trim();
    final catatan = _catatan.text.trim();
    setState(() {
      galatUmum = null;
      _galatCaraKontak = caraKontak == null
          ? 'Cara kontak wajib dipilih.'
          : null;
      _galatHasil = hasil.isEmpty ? 'Hasil wajib diisi.' : null;
    });
    if (caraKontak == null || hasil.isEmpty) return;

    final akun = ref.read(idPengelolaAktifProvider);
    GalatTindakLanjut? penolakan;
    final berhasil = await simpanCatatan((wadah) async {
      try {
        await wadah.read(layananKeterlambatanProvider).catatTindakLanjut(
          kasus.id,
          (
            caraKontak: caraKontak,
            hasil: hasil,
            catatan: catatan.isEmpty ? null : catatan,
          ),
        );
      } on GalatTindakLanjut catch (galat) {
        penolakan = galat;
        rethrow;
      }
      wadah
        ..invalidate(daftarKasusProvider)
        ..invalidate(detailKasusProvider(kasus.id));
    });
    if (!mounted) return;
    if (!berhasil) {
      // Isian sengaja dibiarkan supaya tidak perlu diketik ulang.
      setState(() {
        _galatCaraKontak = penolakan?.galatCaraKontak;
        _galatHasil = penolakan?.galatHasil;
      });
      return;
    }
    setState(() {
      menyimpan = false;
      _tersimpan = true;
    });
    if (!masihTerbuka || !_akunMasih(akun)) return;

    // Kasus yang sudah ditutup tidak perlu estimasi baru.
    if (kasus.status != StatusKasus.aktif) {
      tampilkanPesanSingkat(context, 'Tindak lanjut tersimpan.');
      widget.onKembali();
      return;
    }
    final perbarui = await tanyaKonfirmasi(
      context,
      judul: 'Tindak lanjut tersimpan',
      isi: 'Perbarui estimasi pulang?',
      labelSetuju: 'Perbarui',
      labelBatal: 'Nanti',
    );
    if (!mounted || !_akunMasih(akun)) return;
    if (perbarui) {
      widget.onPerbaruiEstimasi(kasus.idPelayaran);
    } else {
      widget.onKembali();
    }
  }

  /// Akun bisa berganti selama menyimpan atau saat dialognya terbuka.
  bool _akunMasih(String? akun) => ref.read(idPengelolaAktifProvider) == akun;

  @override
  Widget build(BuildContext context) {
    final hasil = ref.watch(detailKasusProvider(widget.id));
    // Bukan `.value`, yang masih memuat data akun lama saat akun berganti.
    final kasus = switch (hasil) {
      AsyncData(:final value) => value.kasus,
      _ => null,
    };
    final terhubung = ref.watch(adaKoneksiProvider);

    return KerangkaFormulir(
      judul: 'Catat tindak lanjut',
      onKembali: widget.onKembali,
      galat: galatUmum,
      aksi: kasus == null
          ? null
          : Tombol(
              label: 'Catat tindak lanjut',
              memuat: menyimpan,
              onTekan: terhubung && !_tersimpan ? () => _simpan(kasus) : null,
            ),
      child: kasus == null
          ? KeadaanBelumDimuat(
              hasil,
              onCobaLagi: () => ref.invalidate(detailKasusProvider(widget.id)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Jarak.lg,
              children: [
                _pilihanCaraKontak(),
                IsianTeks(
                  label: 'Hasil',
                  wajib: true,
                  controller: _hasil,
                  petunjuk: 'mis. Terhubung, kapal di Ambon',
                  galat: _galatHasil,
                  aktif: !menyimpan,
                  onBerubah: (_) => setState(() => _galatHasil = null),
                ),
                IsianTeks(
                  label: 'Catatan',
                  controller: _catatan,
                  baris: 3,
                  aktif: !menyimpan,
                ),
                const Keterangan(
                  'Catatan tidak dapat diubah setelah disimpan.',
                ),
                if (!terhubung)
                  const BannerPesan('Perlu koneksi untuk menyimpan.'),
              ],
            ),
    );
  }

  Widget _pilihanCaraKontak() {
    final galat = _galatCaraKontak;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Jarak.xs,
      children: [
        Text(
          'Cara kontak*',
          style: Huruf.labelLg.copyWith(color: Warna.onSurfaceVariant),
        ),
        Wrap(
          spacing: Jarak.xl,
          children: [
            for (final cara in CaraKontak.values)
              PilihanBulat(
                label: cara.nilai,
                terpilih: cara == _caraKontak,
                onTekan: menyimpan
                    ? null
                    : () => setState(() {
                        _caraKontak = cara;
                        _galatCaraKontak = null;
                      }),
              ),
          ],
        ),
        if (galat != null)
          Semantics(
            liveRegion: true,
            child: Text(
              galat,
              style: Huruf.bodySm.copyWith(color: Warna.error),
            ),
          ),
      ],
    );
  }
}
