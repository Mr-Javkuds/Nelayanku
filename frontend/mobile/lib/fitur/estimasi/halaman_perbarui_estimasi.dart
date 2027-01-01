import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import '../pantauan/pantauan.dart' show PerubahanEstimasi;
import '../pantauan/riwayat_estimasi.dart' show DaftarEstimasi;

/// Simpan estimasi pulang baru. Mengembalikan `null` bila berhasil, atau pesan
/// galat bila ditolak.
typedef SimpanEstimasi = Future<String?> Function(
  DateTime estimasiBaru,
  String alasan,
);

/// Layar Perbarui estimasi pulang untuk Nelayan (NEL-06, SRS-F04, D08).
/// Aksi simpan diterima dari luar lewat [onSimpan] supaya mudah disambung ke
/// database lokal.
class HalamanPerbaruiEstimasi extends StatefulWidget {
  const HalamanPerbaruiEstimasi({
    super.key,
    required this.idPelayaran,
    required this.estimasiSaatIni,
    required this.rencanaBerangkat,
    required this.onKembali,
    required this.onSimpan,
    this.riwayat = const [],
    this.sekarang,
  });

  final String idPelayaran;
  final DateTime estimasiSaatIni;

  /// Batas awal kalender (tanggal rencana berangkat).
  final DateTime rencanaBerangkat;
  final VoidCallback onKembali;
  final SimpanEstimasi onSimpan;
  final List<PerubahanEstimasi> riwayat;
  final DateTime? sekarang;

  @override
  State<HalamanPerbaruiEstimasi> createState() =>
      _HalamanPerbaruiEstimasiState();
}

class _HalamanPerbaruiEstimasiState extends State<HalamanPerbaruiEstimasi> {
  // Pemilih tanggal wajib punya batas. Dibuat sangat longgar karena durasi
  // pelayaran tidak dibatasi (D08).
  static final _palingAkhir = DateTime(2100, 12, 31);

  final _alasan = TextEditingController();
  DateTime? _estimasiBaru;
  String? _galatEstimasi;
  String? _galatAlasan;
  String? _galatUmum;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _estimasiBaru = widget.estimasiSaatIni.toLocal();
  }

  @override
  void dispose() {
    _alasan.dispose();
    super.dispose();
  }

  int _hariTerlambat() {
    final kini = (widget.sekarang ?? DateTime.now()).toLocal();
    final estimasi = widget.estimasiSaatIni.toLocal();
    final tglKini = DateTime(kini.year, kini.month, kini.day);
    final tglEst = DateTime(estimasi.year, estimasi.month, estimasi.day);
    final selisih = tglKini.difference(tglEst).inDays;
    return selisih > 0 ? selisih : 0;
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    final estimasiBaru = _estimasiBaru;
    final alasan = _alasan.text.trim();

    final galatEstimasi = estimasiBaru == null
        ? 'Estimasi pulang wajib diisi.'
        : null;
    final galatAlasan = alasan.isEmpty ? 'Alasan perubahan wajib diisi.' : null;
    setState(() {
      _galatEstimasi = galatEstimasi;
      _galatAlasan = galatAlasan;
      _galatUmum = null;
    });
    if (galatEstimasi != null || galatAlasan != null) return;

    setState(() => _menyimpan = true);
    final galat = await widget.onSimpan(estimasiBaru!.toUtc(), alasan);
    if (!mounted) return;
    if (galat != null) {
      setState(() {
        _menyimpan = false;
        _galatUmum = galat;
      });
      return;
    }
    tampilkanPesanSingkat(context, 'Tersimpan di HP · menunggu sinkron');
    widget.onKembali();
  }

  @override
  Widget build(BuildContext context) {
    final berangkat = widget.rencanaBerangkat.toLocal();
    final palingAwal = DateTime(berangkat.year, berangkat.month, berangkat.day);
    final terlambat = _hariTerlambat();

    return KerangkaFormulir(
      judul: 'Perbarui estimasi',
      onKembali: widget.onKembali,
      galat: _galatUmum,
      aksi: Tombol(label: 'Simpan', onTekan: _menyimpan ? null : _simpan),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Jarak.sm,
              children: [
                Text(
                  'Estimasi saat ini: '
                  '${formatTanggal(widget.estimasiSaatIni.toLocal())}',
                  style: Huruf.titleMd,
                ),
                if (terlambat > 0)
                  ChipLabel(
                    'Terlambat $terlambat hari',
                    nada: NadaLabel.peringatan,
                  ),
              ],
            ),
          ),
          IsianTanggal(
            label: 'Estimasi pulang baru',
            wajib: true,
            denganJam: true,
            nilai: _estimasiBaru,
            palingAwal: palingAwal,
            palingAkhir: _palingAkhir,
            galat: _galatEstimasi,
            aktif: !_menyimpan,
            onPilih: (tgl) => setState(() {
              _estimasiBaru = tgl;
              _galatEstimasi = null;
            }),
          ),
          IsianTeks(
            label: 'Alasan perubahan',
            wajib: true,
            baris: 3,
            petunjuk: 'mis. cuaca buruk, tangkapan belum cukup',
            controller: _alasan,
            galat: _galatAlasan,
            aktif: !_menyimpan,
          ),
          const Keterangan(
            'Perbarui estimasi saat transit atau ada sinyal, termasuk setelah '
            'tiba, agar pengelola mendapat kabar terbaru.',
          ),
          Semantics(
            header: true,
            child: Text('Riwayat estimasi', style: Huruf.titleMd),
          ),
          DaftarEstimasi(widget.riwayat),
        ],
      ),
    );
  }
}
