import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../../app/sesi_provider.dart';
import '../../data/database_provider.dart';
import '../catatan/kerangka_catatan.dart';

/// Formulir buka pelayaran (NEL-04).
class HalamanBukaPelayaran extends ConsumerStatefulWidget {
  const HalamanBukaPelayaran({super.key, required this.onKembali});

  /// Kembali ke daftar pelayaran.
  final VoidCallback onKembali;

  @override
  ConsumerState<HalamanBukaPelayaran> createState() =>
      _HalamanBukaPelayaranState();
}

class _HalamanBukaPelayaranState extends ConsumerState<HalamanBukaPelayaran>
    with PenyimpanCatatan {
  // Pemilih tanggal wajib punya batas. Dibuat sangat longgar karena durasi
  // pelayaran tidak dibatasi (D08).
  static final _palingAwal = DateTime(2000);
  static final _palingAkhir = DateTime(2100, 12, 31);

  final _catatan = TextEditingController();
  DateTime? _rencana;
  DateTime? _estimasi;
  String? _galatRencana;
  String? _galatEstimasi;

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final rencana = _rencana;
    final estimasi = _estimasi;
    setState(() {
      _galatRencana = rencana == null
          ? 'Tanggal rencana berangkat wajib diisi.'
          : null;
      _galatEstimasi = estimasi == null ? 'Estimasi pulang wajib diisi.' : null;
    });
    if (rencana == null || estimasi == null) return;

    final catatan = _catatan.text.trim();
    Penolakan? penolakan;
    // simpanCatatan mengabaikan ketukan kedua dan menampilkan gangguan.
    final selesai = await simpanCatatan((wadah) async {
      penolakan = await wadah
          .read(databaseLokalProvider)
          .bukaPelayaran(
            rencanaBerangkat: rencana,
            estimasiPulang: estimasi.toUtc(),
            waktuPerubahan: DateTime.now().toUtc(),
            sesi: wadah.read(sesiProvider)!,
            catatan: catatan.isEmpty ? null : catatan,
          );
    });
    if (!selesai || !mounted || !masihTerbuka) return;

    final ditolak = penolakan;
    if (ditolak == null) {
      tampilkanPesanSingkat(context, 'Tersimpan di HP · menunggu sinkron');
      widget.onKembali();
      return;
    }
    final adaYangAktif = ditolak.kode == 'PELAYARAN_AKTIF_ADA';
    setState(() {
      menyimpan = false;
      if (!adaYangAktif) _galatEstimasi = ditolak.pesan;
    });
    if (adaYangAktif) await _tampilkanDialog(ditolak.pesan);
  }

  Future<void> _tampilkanDialog(String pesan) => showDialog<void>(
    context: context,
    builder: (context) => DialogKonfirmasi(
      judul: 'Belum bisa membuka pelayaran',
      isi: pesan,
      labelSetuju: 'Mengerti',
      onSetuju: () => Navigator.pop(context),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Sudah masuk, tetapi akunnya belum ditautkan ke kapal.
    final tanpaKapal = ref.watch(
      sesiProvider.select((s) => s != null && s.idKapal == null),
    );
    if (tanpaKapal) {
      return KerangkaFormulir(
        judul: 'Buka pelayaran',
        onKembali: widget.onKembali,
        kanan: const [LencanaAntrean()],
        child: const KeadaanKosong(
          judul: 'Akun belum dapat digunakan. Hubungi Admin.',
        ),
      );
    }

    return KerangkaFormulir(
      judul: 'Buka pelayaran',
      onKembali: widget.onKembali,
      kanan: const [LencanaAntrean()],
      galat: galatUmum,
      aksi: Tombol(
        label: 'Buka pelayaran',
        memuat: menyimpan,
        onTekan: _simpan,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          IsianTanggal(
            label: 'Tanggal rencana berangkat',
            wajib: true,
            nilai: _rencana,
            palingAwal: _palingAwal,
            palingAkhir: _palingAkhir,
            galat: _galatRencana,
            aktif: !menyimpan,
            onPilih: (tanggal) => setState(() {
              _rencana = tanggal;
              _galatRencana = null;
              // Galat estimasi bergantung pada rencana, jadi ikut dihapus.
              _galatEstimasi = null;
            }),
          ),
          IsianTanggal(
            label: 'Estimasi pulang',
            wajib: true,
            denganJam: true,
            petunjuk: 'Pilih tanggal dan waktu',
            nilai: _estimasi,
            palingAwal: _palingAwal,
            palingAkhir: _palingAkhir,
            galat: _galatEstimasi,
            aktif: !menyimpan,
            onPilih: (waktu) => setState(() {
              _estimasi = waktu;
              _galatEstimasi = null;
            }),
          ),
          IsianTeks(
            label: 'Catatan',
            controller: _catatan,
            baris: 3,
            aktif: !menyimpan,
          ),
        ],
      ),
    );
  }
}
