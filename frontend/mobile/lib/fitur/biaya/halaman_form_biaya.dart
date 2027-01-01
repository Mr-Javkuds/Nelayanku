import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../catatan/kerangka_catatan.dart';
import '../perbekalan/perbekalan.dart';
import 'biaya.dart';

/// Mencatat biaya, atau mengubah biaya [id] (NEL-14).
class HalamanFormBiaya extends ConsumerStatefulWidget {
  const HalamanFormBiaya({super.key, this.id, required this.onKembali});

  /// Id lokal biaya. Kosong berarti mencatat yang baru.
  final String? id;

  /// Kembali ke daftar biaya.
  final VoidCallback onKembali;

  @override
  ConsumerState<HalamanFormBiaya> createState() => _HalamanFormBiayaState();
}

class _HalamanFormBiayaState extends ConsumerState<HalamanFormBiaya> {
  /// Catatan yang terakhir tampil. Setelah dihapus formulirnya tetap tampil
  /// sampai layar tertutup, supaya "Data tidak ditemukan." tidak berkedip.
  CatatanBiaya? _terakhir;

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final judul = id == null ? 'Catat biaya' : 'Ubah biaya';
    final hasil = ref.watch(isiBiayaProvider);
    final isi = hasil.value;

    for (final satu in isi?.catatan ?? const <CatatanBiaya>[]) {
      if (satu.idLokal == id && !satu.pembelian) _terakhir = satu;
    }
    final catatan = _terakhir?.idLokal == id ? _terakhir : null;
    if (isi != null && (id == null || catatan != null)) {
      return _Formulir(
        key: ValueKey(id),
        judul: judul,
        pelayaranAktif: isi.pelayaranAktif,
        catatan: catatan,
        onKembali: widget.onKembali,
      );
    }
    return KerangkaFormulir(
      judul: judul,
      onKembali: widget.onKembali,
      kanan: const [LencanaAntrean()],
      child: KeadaanBelumDimuat(
        hasil,
        onCobaLagi: () => ref
          ..invalidate(isiPerbekalanProvider)
          ..invalidate(isiBiayaProvider),
      ),
    );
  }
}

class _Formulir extends ConsumerStatefulWidget {
  const _Formulir({
    super.key,
    required this.judul,
    required this.pelayaranAktif,
    required this.catatan,
    required this.onKembali,
  });

  final String judul;
  final PelayaranCatatan? pelayaranAktif;

  /// Kosong berarti mencatat yang baru.
  final CatatanBiaya? catatan;
  final VoidCallback onKembali;

  @override
  ConsumerState<_Formulir> createState() => _FormulirState();
}

class _FormulirState extends ConsumerState<_Formulir>
    with PenyimpanCatatan<_Formulir> {
  static const _tanpaPelayaran = '';

  late final IsianBiaya? _lama = widget.catatan?.isian;

  /// Pilihan pelayaran, dengan kunci id lokalnya. Yang sudah ditutup hanya ada
  /// bila catatan ini memang tertaut ke sana.
  late final Map<String, PelayaranCatatan> _pelayaran = {
    for (final satu in [?widget.pelayaranAktif, ?_lama?.pelayaran])
      satu.idLokal: satu,
  };

  late final _jumlah = TextEditingController(
    text: switch (_lama) {
      final lama? => formatAngka(lama.jumlah),
      null => null,
    },
  );
  late final _keterangan = TextEditingController(text: _lama?.keterangan);
  late KategoriBiaya? _kategori = _lama?.kategori;
  late DateTime _tanggal = _lama?.tanggal ?? DateUtils.dateOnly(DateTime.now());
  late String _idPelayaran =
      (widget.catatan == null ? widget.pelayaranAktif : _lama?.pelayaran)
          ?.idLokal ??
      _tanpaPelayaran;

  String? _galatKategori;
  String? _galatJumlah;

  @override
  void dispose() {
    _jumlah.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  Future<bool> _jalankan(Future<void> Function(LayananBiaya) aksi) =>
      simpanCatatan((wadah) async {
        await aksi(wadah.read(layananBiayaProvider));
        wadah.invalidate(isiBiayaProvider);
      });

  Future<void> _simpan() async {
    final kategori = _kategori;
    final jumlah = bacaAngka(_jumlah.text) ?? 0;
    setState(() {
      galatUmum = null;
      _galatKategori = kategori == null ? 'Kategori wajib dipilih.' : null;
      _galatJumlah = jumlah == 0 ? 'Jumlah harus lebih dari 0.' : null;
    });
    if (kategori == null || jumlah == 0) return;

    final keterangan = _keterangan.text.trim();
    final IsianBiaya isian = (
      kategori: kategori,
      tanggal: _tanggal,
      jumlah: jumlah,
      keterangan: keterangan.isEmpty ? null : keterangan,
      pelayaran: _pelayaran[_idPelayaran],
    );
    final lama = widget.catatan;
    final berhasil = await _jalankan(
      (layanan) => lama == null
          ? layanan.catat(isian)
          : layanan.ubah(lama.idLokal, isian),
    );
    if (!berhasil || !mounted || !masihTerbuka) return;
    tampilkanPesanSingkat(context, 'Tersimpan');
    widget.onKembali();
  }

  Future<void> _hapus(CatatanBiaya catatan) async {
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Hapus biaya ini?',
      isi: 'Biaya yang dihapus tidak bisa dikembalikan.',
      labelSetuju: 'Hapus',
      bahaya: true,
    );
    if (!setuju || !mounted) return;
    final berhasil = await _jalankan(
      (layanan) => layanan.hapus(catatan.idLokal),
    );
    if (!berhasil || !mounted || !masihTerbuka) return;
    tampilkanPesanSingkat(context, 'Terhapus');
    widget.onKembali();
  }

  @override
  Widget build(BuildContext context) {
    final catatan = widget.catatan;
    final ditutup = _lama?.pelayaran?.ditutup ?? false;
    final aktif = !menyimpan && !ditutup;

    return KerangkaFormulir(
      judul: widget.judul,
      onKembali: widget.onKembali,
      kanan: const [LencanaAntrean()],
      galat: galatUmum,
      aksi: ditutup
          ? null
          : Tombol(
              label: catatan == null ? 'Catat biaya' : 'Simpan',
              memuat: menyimpan,
              onTekan: _simpan,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          if (ditutup) const BannerPesan(pesanPelayaranDitutup),
          IsianPilihan<KategoriBiaya>(
            label: 'Kategori',
            wajib: true,
            nilai: _kategori,
            pilihan: {
              for (final kategori in KategoriBiaya.values)
                kategori: kategori.nilai,
            },
            petunjuk: 'Pilih kategori',
            bantuan: _kategori == KategoriBiaya.perbekalan
                ? 'Stok tidak ikut bertambah. Untuk membeli barang, catat '
                      'pembelian di Perbekalan.'
                : null,
            galat: _galatKategori,
            aktif: aktif,
            onPilih: (kategori) => setState(() {
              _kategori = kategori;
              _galatKategori = null;
            }),
          ),
          IsianTanggal(
            label: 'Tanggal',
            wajib: true,
            nilai: _tanggal,
            palingAwal: DateTime(2000),
            palingAkhir: DateUtils.dateOnly(DateTime.now()),
            aktif: aktif,
            onPilih: (tanggal) => setState(() => _tanggal = tanggal),
          ),
          IsianAngka(
            label: 'Jumlah (Rp)',
            wajib: true,
            controller: _jumlah,
            galat: _galatJumlah,
            aktif: aktif,
            onBerubah: (_) => setState(() => _galatJumlah = null),
          ),
          IsianTeks(
            label: 'Keterangan',
            controller: _keterangan,
            petunjuk: 'mis. Retribusi tambat Pelabuhan Ambon',
            aktif: aktif,
          ),
          IsianPilihan<String>(
            label: 'Pelayaran',
            nilai: _idPelayaran,
            pilihan: {
              for (final satu in _pelayaran.values)
                satu.idLokal: tulisPelayaran(satu),
              _tanpaPelayaran: 'Tanpa pelayaran (biaya umum)',
            },
            aktif: aktif,
            onPilih: (id) => setState(() => _idPelayaran = id),
          ),
          const Keterangan(
            'Pilih "Tanpa pelayaran (biaya umum)" untuk biaya yang tidak '
            'terkait satu pelayaran.',
          ),
          if (catatan != null && !ditutup)
            Tombol(
              label: 'Hapus biaya',
              gaya: GayaTombol.kedua,
              ikon: Ikon.delete,
              onTekan: menyimpan ? null : () => _hapus(catatan),
            ),
        ],
      ),
    );
  }
}
