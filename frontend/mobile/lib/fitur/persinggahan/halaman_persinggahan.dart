import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';

/// Satu data persinggahan untuk layar NEL-13.
class DataPersinggahanTampilan {
  const DataPersinggahanTampilan({
    required this.idLokal,
    required this.lokasi,
    required this.tglTiba,
    this.tglBerangkat,
    this.catatan,
  });

  final String idLokal;
  final String lokasi;
  final DateTime tglTiba;
  final DateTime? tglBerangkat;
  final String? catatan;
}

/// Isian form catat/ubah persinggahan (NEL-13).
class IsianPersinggahan {
  const IsianPersinggahan({
    required this.lokasi,
    required this.tglTiba,
    this.tglBerangkat,
    this.catatan,
    this.konfirmasiTanggal = false,
  });

  final String lokasi;
  final DateTime tglTiba;
  final DateTime? tglBerangkat;
  final String? catatan;
  final bool konfirmasiTanggal;
}

/// Simpan persinggahan baru (`idLokal == null`) atau ubah yang sudah ada.
/// Mengembalikan `null` bila berhasil, atau pesan galat bila ditolak.
typedef SimpanPersinggahan =
    Future<String?> Function(String? idLokal, IsianPersinggahan isian);

/// Hapus persinggahan. Mengembalikan `null` bila berhasil, atau pesan galat
/// bila ditolak (mis. masih dipakai penjualan).
typedef HapusPersinggahan = Future<String?> Function(String idLokal);

DateTime _hanyaTanggal(DateTime waktu) {
  final lokal = waktu.toLocal();
  return DateTime(lokal.year, lokal.month, lokal.day);
}

String _rentangTanggal(DataPersinggahanTampilan item) {
  final tiba = 'tiba ${formatTanggal(item.tglTiba.toLocal())}';
  final berangkat = item.tglBerangkat;
  if (berangkat == null) return tiba;
  return '$tiba – berangkat ${formatTanggal(berangkat.toLocal())}';
}

/// Daftar persinggahan satu pelayaran (NEL-13, SRS-F05).
/// Data dan aksi simpan/hapus diterima dari luar supaya mudah disambung ke
/// database lokal.
class HalamanPersinggahan extends StatelessWidget {
  const HalamanPersinggahan({
    super.key,
    required this.daftar,
    required this.onKembali,
    required this.onSimpan,
    required this.onHapus,
    this.bisaDiubah = true,
    this.awalRentang,
    this.akhirRentang,
  });

  final List<DataPersinggahanTampilan> daftar;
  final VoidCallback onKembali;
  final SimpanPersinggahan onSimpan;
  final HapusPersinggahan onHapus;
  final bool bisaDiubah;
  final DateTime? awalRentang;
  final DateTime? akhirRentang;

  void _bukaForm(BuildContext context, [DataPersinggahanTampilan? awal]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HalamanFormPersinggahan(
          awal: awal,
          bisaDiubah: bisaDiubah,
          awalRentang: awalRentang,
          akhirRentang: akhirRentang,
          onKembali: () => Navigator.of(context).pop(),
          onSimpan: onSimpan,
          onHapus: onHapus,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final urut = [...daftar]..sort((a, b) => a.tglTiba.compareTo(b.tglTiba));

    return Scaffold(
      appBar: BarAtas(judul: 'Persinggahan', onKembali: onKembali),
      floatingActionButton: bisaDiubah
          ? TombolTambah(
              label: 'Catat persinggahan',
              onTekan: () => _bukaForm(context),
            )
          : null,
      body: urut.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(Jarak.tepiLayar),
                child: KeadaanKosong(
                  judul: 'Belum ada persinggahan.',
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                Jarak.tepiLayar,
                Jarak.sm,
                Jarak.tepiLayar,
                Jarak.xl * 2,
              ),
              itemCount: urut.length,
              separatorBuilder: (_, _) => const SizedBox(height: Jarak.sm),
              itemBuilder: (context, index) {
                final item = urut[index];
                final catatan = item.catatan;
                return BarisDaftar(
                  ikon: Ikon.anchor,
                  judul: item.lokasi,
                  keterangan: catatan == null || catatan.isEmpty
                      ? _rentangTanggal(item)
                      : '${_rentangTanggal(item)}\n$catatan',
                  onTekan: bisaDiubah ? () => _bukaForm(context, item) : null,
                );
              },
            ),
    );
  }
}

/// Form catat atau ubah persinggahan dengan hapus (NEL-13, SRS-F05, D02).
class HalamanFormPersinggahan extends StatefulWidget {
  const HalamanFormPersinggahan({
    super.key,
    required this.onKembali,
    required this.onSimpan,
    required this.onHapus,
    this.awal,
    this.bisaDiubah = true,
    this.awalRentang,
    this.akhirRentang,
  });

  final DataPersinggahanTampilan? awal;
  final VoidCallback onKembali;
  final SimpanPersinggahan onSimpan;
  final HapusPersinggahan onHapus;
  final bool bisaDiubah;
  final DateTime? awalRentang;
  final DateTime? akhirRentang;

  @override
  State<HalamanFormPersinggahan> createState() =>
      _HalamanFormPersinggahanState();
}

class _HalamanFormPersinggahanState extends State<HalamanFormPersinggahan> {
  static final _tanggalAwalKalender = DateTime(2020);
  static final _tanggalAkhirKalender = DateTime(2100);

  late final TextEditingController _lokasi;
  late final TextEditingController _catatan;
  DateTime? _tglTiba;
  DateTime? _tglBerangkat;
  String? _galatLokasi;
  String? _galatTiba;
  String? _galatBerangkat;
  String? _galatUmum;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final awal = widget.awal;
    _lokasi = TextEditingController(text: awal?.lokasi ?? '');
    _catatan = TextEditingController(text: awal?.catatan ?? '');
    _tglTiba = awal?.tglTiba.toLocal();
    _tglBerangkat = awal?.tglBerangkat?.toLocal();
  }

  @override
  void dispose() {
    _lokasi.dispose();
    _catatan.dispose();
    super.dispose();
  }

  bool _diLuarRentang(DateTime tanggal) {
    final tgl = _hanyaTanggal(tanggal);
    final awal = widget.awalRentang;
    final akhir = widget.akhirRentang;
    if (awal != null && tgl.isBefore(_hanyaTanggal(awal))) return true;
    if (akhir != null && tgl.isAfter(_hanyaTanggal(akhir))) return true;
    return false;
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    final lokasi = _lokasi.text.trim();
    final tglTiba = _tglTiba;
    final tglBerangkat = _tglBerangkat;

    final galatLokasi = lokasi.isEmpty
        ? 'Lokasi pelabuhan wajib diisi.'
        : lokasi.length > 100
        ? 'Lokasi pelabuhan maksimal 100 karakter.'
        : null;
    final galatTiba = tglTiba == null ? 'Tanggal tiba wajib diisi.' : null;
    final galatBerangkat =
        tglTiba != null &&
            tglBerangkat != null &&
            _hanyaTanggal(tglBerangkat).isBefore(_hanyaTanggal(tglTiba))
        ? 'Tanggal berangkat tidak boleh sebelum tanggal tiba.'
        : null;

    setState(() {
      _galatLokasi = galatLokasi;
      _galatTiba = galatTiba;
      _galatBerangkat = galatBerangkat;
      _galatUmum = null;
    });
    if (galatLokasi != null || galatTiba != null || galatBerangkat != null) {
      return;
    }

    final diLuar =
        _diLuarRentang(tglTiba!) ||
        (tglBerangkat != null && _diLuarRentang(tglBerangkat));
    if (diLuar) {
      final lanjut = await tanyaKonfirmasi(
        context,
        judul: 'Di luar rentang pelayaran',
        isi: 'Tanggal di luar rentang pelayaran. Tetap simpan?',
        labelSetuju: 'Tetap simpan',
      );
      if (!lanjut || !mounted) return;
    }

    setState(() => _menyimpan = true);
    final catatan = _catatan.text.trim();
    final galat = await widget.onSimpan(
      widget.awal?.idLokal,
      IsianPersinggahan(
        lokasi: lokasi,
        tglTiba: tglTiba,
        tglBerangkat: tglBerangkat,
        catatan: catatan.isEmpty ? null : catatan,
        konfirmasiTanggal: diLuar,
      ),
    );
    if (!mounted) return;
    if (galat != null) {
      setState(() {
        _menyimpan = false;
        _galatUmum = galat;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _hapus() async {
    final awal = widget.awal;
    if (awal == null || _menyimpan) return;
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Hapus persinggahan?',
      isi: 'Hapus ${awal.lokasi}?',
      labelSetuju: 'Hapus',
      bahaya: true,
    );
    if (!setuju || !mounted) return;

    setState(() {
      _menyimpan = true;
      _galatUmum = null;
    });
    final galat = await widget.onHapus(awal.idLokal);
    if (!mounted) return;
    if (galat != null) {
      setState(() {
        _menyimpan = false;
        _galatUmum = galat;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ubah = widget.awal != null;
    final aktif = widget.bisaDiubah && !_menyimpan;

    return KerangkaFormulir(
      judul: ubah ? 'Ubah persinggahan' : 'Catat persinggahan',
      onKembali: widget.onKembali,
      galat: _galatUmum,
      aksi: widget.bisaDiubah
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Jarak.sm,
              children: [
                Tombol(
                  label: ubah ? 'Simpan perubahan' : 'Catat persinggahan',
                  onTekan: aktif ? _simpan : null,
                ),
                if (ubah)
                  Tombol(
                    label: 'Hapus',
                    gaya: GayaTombol.bahaya,
                    onTekan: aktif ? _hapus : null,
                  ),
              ],
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          IsianTeks(
            label: 'Lokasi pelabuhan',
            wajib: true,
            controller: _lokasi,
            batasHuruf: 100,
            galat: _galatLokasi,
            aktif: aktif,
          ),
          IsianTanggal(
            label: 'Tanggal tiba',
            wajib: true,
            nilai: _tglTiba,
            palingAwal: _tanggalAwalKalender,
            palingAkhir: _tanggalAkhirKalender,
            galat: _galatTiba,
            aktif: aktif,
            onPilih: (tgl) => setState(() {
              _tglTiba = tgl;
              _galatTiba = null;
            }),
          ),
          IsianTanggal(
            label: 'Tanggal berangkat',
            nilai: _tglBerangkat,
            palingAwal: _tanggalAwalKalender,
            palingAkhir: _tanggalAkhirKalender,
            galat: _galatBerangkat,
            aktif: aktif,
            onPilih: (tgl) => setState(() {
              _tglBerangkat = tgl;
              _galatBerangkat = null;
            }),
            onKosongkan: () => setState(() {
              _tglBerangkat = null;
              _galatBerangkat = null;
            }),
          ),
          IsianTeks(
            label: 'Catatan',
            controller: _catatan,
            baris: 3,
            aktif: aktif,
          ),
        ],
      ),
    );
  }
}
