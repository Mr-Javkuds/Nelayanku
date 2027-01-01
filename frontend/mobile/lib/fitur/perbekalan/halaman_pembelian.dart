import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import 'kerangka_perbekalan.dart';
import 'perbekalan.dart';

/// Mencatat pembelian, atau mengubah pembelian [id] (NEL-09).
class HalamanPembelian extends ConsumerStatefulWidget {
  const HalamanPembelian({
    super.key,
    this.id,
    required this.onKembali,
    required this.onTambahItem,
  });

  /// Id lokal pembelian. Kosong berarti mencatat pembelian baru.
  final String? id;

  /// Kembali ke daftar perbekalan.
  final VoidCallback onKembali;

  /// Pembelian butuh minimal satu item perbekalan.
  final VoidCallback onTambahItem;

  @override
  ConsumerState<HalamanPembelian> createState() => _HalamanPembelianState();
}

class _HalamanPembelianState extends ConsumerState<HalamanPembelian> {
  /// Pembelian yang terakhir tampil. Setelah dihapus formulirnya tetap tampil
  /// sampai layar tertutup, supaya "Data tidak ditemukan." tidak berkedip.
  Pembelian? _terakhir;

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final judul = id == null ? 'Catat pembelian' : 'Ubah pembelian';
    final isi = ref.watch(isiPerbekalanProvider).value;

    if (isi != null && id == null) {
      if (isi.item.isNotEmpty) {
        return _Formulir(judul: judul, isi: isi, onKembali: widget.onKembali);
      }
      return KerangkaFormulir(
        judul: judul,
        onKembali: widget.onKembali,
        kanan: const [LencanaAntrean()],
        child: KeadaanKosong(
          judul: 'Belum ada perbekalan',
          isi: 'Tambah itemnya dulu, lalu catat pembeliannya.',
          labelAksi: 'Tambah perbekalan',
          onAksi: widget.onTambahItem,
        ),
      );
    }
    for (final satu in isi?.pembelian ?? const <Pembelian>[]) {
      if (satu.idLokal == id) _terakhir = satu;
    }
    final pembelian = _terakhir;
    if (isi != null && pembelian != null && pembelian.idLokal == id) {
      return _Formulir(
        key: ValueKey(id),
        judul: judul,
        isi: isi,
        pembelian: pembelian,
        onKembali: widget.onKembali,
      );
    }
    return KerangkaFormulir(
      judul: judul,
      onKembali: widget.onKembali,
      kanan: const [LencanaAntrean()],
      child: const BelumDimuat(),
    );
  }
}

class _Formulir extends ConsumerStatefulWidget {
  const _Formulir({
    super.key,
    required this.judul,
    required this.isi,
    this.pembelian,
    required this.onKembali,
  });

  final String judul;
  final IsiPerbekalan isi;

  /// Kosong berarti mencatat pembelian baru.
  final Pembelian? pembelian;
  final VoidCallback onKembali;

  @override
  ConsumerState<_Formulir> createState() => _FormulirState();
}

class _FormulirState extends ConsumerState<_Formulir>
    with PenyimpanCatatan<_Formulir>, PenyimpanPerbekalan<_Formulir> {
  static const _tanpaPelayaran = '';

  late final IsianPembelian? _lama = widget.pembelian?.isian;

  /// Pilihan pelayaran, dengan kunci id lokalnya. Yang sudah ditutup hanya ada
  /// bila pembelian ini memang tertaut ke sana.
  late final Map<String, PelayaranPembelian> _pelayaran = {
    for (final satu in [?widget.isi.pelayaranAktif, ?_lama?.pelayaran])
      satu.idLokal: satu,
  };

  late final _pemasok = TextEditingController(text: _lama?.pemasok);
  late final _jumlah = TextEditingController(
    text: switch (_lama) {
      final lama? => formatAngka(lama.kuantitasX100, desimal: 2),
      null => null,
    },
  );
  late final _harga = TextEditingController(
    text: switch (_lama) {
      final lama? => formatAngka(lama.hargaSatuan),
      null => null,
    },
  );
  late String? _idItem = _lama?.idItem;
  late DateTime _tanggal = _lama?.tanggal ?? DateUtils.dateOnly(DateTime.now());
  late String _idPelayaran =
      (widget.pembelian == null ? widget.isi.pelayaranAktif : _lama?.pelayaran)
          ?.idLokal ??
      _tanpaPelayaran;

  String? _galatItem;
  String? _galatJumlah;
  String? _galatHarga;

  @override
  void dispose() {
    _pemasok.dispose();
    _jumlah.dispose();
    _harga.dispose();
    super.dispose();
  }

  String _satuan(String? idItem) {
    for (final item in widget.isi.item) {
      if (item.idLokal == idItem) return item.isian.satuan;
    }
    return '';
  }

  int? _hitungTotal() => totalPembelian(
    kuantitasX100: bacaAngka(_jumlah.text, desimal: 2) ?? 0,
    hargaSatuan: bacaAngka(_harga.text) ?? 0,
  );

  Future<void> _simpan() async {
    final idItem = _idItem;
    final jumlah = bacaAngka(_jumlah.text, desimal: 2) ?? 0;
    final harga = bacaAngka(_harga.text) ?? 0;
    final total = _hitungTotal();
    final galatItem = idItem == null ? 'Item wajib dipilih.' : null;
    final galatJumlah = switch (jumlah) {
      0 => 'Jumlah harus lebih dari 0.',
      _ when total == null => 'Jumlah atau harga terlalu besar.',
      _ => null,
    };
    final galatHarga = switch (harga) {
      0 => 'Harga satuan harus lebih dari 0.',
      _ when jumlah > 0 && total == 0 => 'Total pembelian minimal Rp1.',
      _ => null,
    };
    setState(() {
      galatUmum = null;
      _galatItem = galatItem;
      _galatJumlah = galatJumlah;
      _galatHarga = galatHarga;
    });
    if (idItem == null || galatJumlah != null || galatHarga != null) return;

    final pemasok = _pemasok.text.trim();
    final IsianPembelian isian = (
      idItem: idItem,
      pemasok: pemasok.isEmpty ? null : pemasok,
      kuantitasX100: jumlah,
      hargaSatuan: harga,
      tanggal: _tanggal,
      pelayaran: _pelayaran[_idPelayaran],
    );
    final lama = widget.pembelian;
    final berhasil = await simpan(
      (layanan) => lama == null
          ? layanan.catatPembelian(isian)
          : layanan.ubahPembelian(lama.idLokal, isian),
    );
    if (!berhasil || !mounted || !masihTerbuka) return;
    tampilkanPesanSingkat(context, 'Tersimpan');
    widget.onKembali();
  }

  Future<void> _hapus(Pembelian pembelian) async {
    final jumlah = tulisJumlah(
      pembelian.isian.kuantitasX100,
      _satuan(pembelian.isian.idItem),
    );
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Hapus pembelian ini?',
      isi: 'Biayanya ikut terhapus dan stok berkurang $jumlah.',
      labelSetuju: 'Hapus',
      bahaya: true,
    );
    if (!setuju || !mounted) return;
    final berhasil = await simpan(
      (layanan) => layanan.hapusPembelian(pembelian.idLokal),
    );
    if (!berhasil || !mounted || !masihTerbuka) return;
    tampilkanPesanSingkat(context, 'Terhapus');
    widget.onKembali();
  }

  @override
  Widget build(BuildContext context) {
    final pembelian = widget.pembelian;
    final ditutup = _lama?.pelayaran?.ditutup ?? false;
    final aktif = !menyimpan && !ditutup;
    final hariIni = DateUtils.dateOnly(DateTime.now());

    return KerangkaFormulir(
      judul: widget.judul,
      onKembali: widget.onKembali,
      kanan: const [LencanaAntrean()],
      galat: galatUmum,
      aksi: ditutup
          ? null
          : Tombol(
              label: pembelian == null ? 'Catat pembelian' : 'Simpan',
              memuat: menyimpan,
              onTekan: _simpan,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          if (ditutup) const BannerPesan(pesanPelayaranDitutup),
          IsianPilihan<String>(
            label: 'Item',
            wajib: true,
            nilai: _idItem,
            pilihan: {
              for (final item in widget.isi.item) item.idLokal: item.isian.nama,
            },
            petunjuk: 'Pilih item',
            galat: _galatItem,
            aktif: aktif,
            onPilih: (id) => setState(() {
              _idItem = id;
              _galatItem = null;
            }),
          ),
          IsianTeks(
            label: 'Pemasok',
            controller: _pemasok,
            petunjuk: 'mis. CV Es Kristal Ambon',
            aktif: aktif,
          ),
          DuaIsian(
            kiri: IsianAngka(
              label: 'Jumlah',
              wajib: true,
              controller: _jumlah,
              desimal: 2,
              satuan: _satuan(_idItem),
              galat: _galatJumlah,
              aktif: aktif,
              // Totalnya ikut dihitung ulang.
              onBerubah: (_) => setState(() => _galatJumlah = null),
            ),
            kanan: IsianAngka(
              label: 'Harga satuan (Rp)',
              wajib: true,
              controller: _harga,
              galat: _galatHarga,
              aktif: aktif,
              onBerubah: (_) => setState(() => _galatHarga = null),
            ),
          ),
          IsianTanggal(
            label: 'Tanggal',
            wajib: true,
            nilai: _tanggal,
            palingAwal: DateTime(2000),
            palingAkhir: hariIni,
            aktif: aktif,
            onPilih: (tanggal) => setState(() => _tanggal = tanggal),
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
          _Total(_hitungTotal()),
          const Keterangan(
            'Pembelian dicatat sebagai biaya kategori Perbekalan dan menambah '
            'stok.',
          ),
          if (pembelian != null && !ditutup)
            Tombol(
              label: 'Hapus pembelian',
              gaya: GayaTombol.kedua,
              ikon: Ikon.delete,
              onTekan: menyimpan ? null : () => _hapus(pembelian),
            ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.total);

  /// Kosong bila terlalu besar untuk dihitung.
  final int? total;

  @override
  Widget build(BuildContext context) {
    final total = this.total;

    return Container(
      padding: const EdgeInsets.all(Jarak.lg),
      decoration: BoxDecoration(
        color: Warna.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Sudut.dasar),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Jarak.sm,
        children: [
          Text(
            'Total (otomatis)',
            style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
          ),
          Text(total == null ? '-' : formatRupiah(total), style: Huruf.titleMd),
        ],
      ),
    );
  }
}
