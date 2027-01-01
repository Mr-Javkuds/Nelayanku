import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import 'kerangka_perbekalan.dart';
import 'perbekalan.dart';

/// Menambah perbekalan, atau mengubah item [id] (NEL-09).
class HalamanItemPerbekalan extends ConsumerStatefulWidget {
  const HalamanItemPerbekalan({super.key, this.id, required this.onKembali});

  /// Id lokal item. Kosong berarti menambah.
  final String? id;

  /// Kembali ke daftar perbekalan.
  final VoidCallback onKembali;

  @override
  ConsumerState<HalamanItemPerbekalan> createState() =>
      _HalamanItemPerbekalanState();
}

class _HalamanItemPerbekalanState extends ConsumerState<HalamanItemPerbekalan> {
  /// Item yang terakhir tampil. Setelah dihapus formulirnya tetap tampil
  /// sampai layar tertutup, supaya "Data tidak ditemukan." tidak berkedip.
  ItemPerbekalan? _terakhir;

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    if (id == null) return _Formulir(onKembali: widget.onKembali);

    final semua = ref.watch(isiPerbekalanProvider).value?.item ?? const [];
    for (final item in semua) {
      if (item.idLokal == id) _terakhir = item;
    }
    final item = _terakhir;
    if (item != null && item.idLokal == id) {
      return _Formulir(
        key: ValueKey(id),
        item: item,
        onKembali: widget.onKembali,
      );
    }
    return KerangkaFormulir(
      judul: 'Ubah perbekalan',
      onKembali: widget.onKembali,
      kanan: const [LencanaAntrean()],
      child: const BelumDimuat(),
    );
  }
}

class _Formulir extends ConsumerStatefulWidget {
  const _Formulir({super.key, this.item, required this.onKembali});

  /// Kosong berarti menambah.
  final ItemPerbekalan? item;
  final VoidCallback onKembali;

  @override
  ConsumerState<_Formulir> createState() => _FormulirState();
}

class _FormulirState extends ConsumerState<_Formulir>
    with PenyimpanCatatan<_Formulir>, PenyimpanPerbekalan<_Formulir> {
  late final _nama = TextEditingController(text: widget.item?.isian.nama);
  late final _satuan = TextEditingController(text: widget.item?.isian.satuan);
  late final _minimum = TextEditingController(
    text: switch (widget.item) {
      final item? => formatAngka(item.isian.minimumX100, desimal: 2),
      null => null,
    },
  );
  final _stokAwal = TextEditingController();
  late String? _kategori = widget.item?.isian.kategori;

  String? _galatNama;
  String? _galatKategori;
  String? _galatSatuan;

  @override
  void dispose() {
    _nama.dispose();
    _satuan.dispose();
    _minimum.dispose();
    _stokAwal.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final nama = _nama.text.trim();
    final kategori = _kategori;
    final satuan = _satuan.text.trim();
    setState(() {
      galatUmum = null;
      _galatNama = nama.isEmpty ? 'Nama item wajib diisi.' : null;
      _galatKategori = kategori == null ? 'Kategori wajib dipilih.' : null;
      _galatSatuan = satuan.isEmpty ? 'Satuan wajib diisi.' : null;
    });
    if (nama.isEmpty || kategori == null || satuan.isEmpty) return;

    final IsianItem isian = (
      nama: nama,
      kategori: kategori,
      satuan: satuan,
      minimumX100: bacaAngka(_minimum.text, desimal: 2) ?? 0,
    );
    final lama = widget.item;
    final berhasil = await simpan(
      (layanan) => lama == null
          ? layanan.tambahItem(
              isian,
              stokAwalX100: bacaAngka(_stokAwal.text, desimal: 2) ?? 0,
            )
          : layanan.ubahItem(lama.idLokal, isian),
    );
    if (!berhasil || !mounted || !masihTerbuka) return;
    tampilkanPesanSingkat(context, 'Tersimpan');
    widget.onKembali();
  }

  Future<void> _hapus(ItemPerbekalan item) async {
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Hapus ${item.isian.nama}?',
      isi: 'Item ini tidak akan tampil lagi di daftar perbekalan.',
      labelSetuju: 'Hapus',
      bahaya: true,
    );
    if (!setuju || !mounted) return;
    final berhasil = await simpan((layanan) => layanan.hapusItem(item.idLokal));
    if (!berhasil || !mounted || !masihTerbuka) return;
    tampilkanPesanSingkat(context, 'Terhapus');
    widget.onKembali();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final satuan = _satuan.text.trim();
    final minimum = IsianAngka(
      label: 'Stok minimum',
      controller: _minimum,
      desimal: 2,
      satuan: satuan,
      aktif: !menyimpan,
    );

    return KerangkaFormulir(
      judul: item == null ? 'Tambah perbekalan' : 'Ubah perbekalan',
      onKembali: widget.onKembali,
      kanan: const [LencanaAntrean()],
      galat: galatUmum,
      aksi: Tombol(
        label: item == null ? 'Tambah perbekalan' : 'Simpan',
        memuat: menyimpan,
        onTekan: _simpan,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          IsianTeks(
            label: 'Nama item',
            wajib: true,
            controller: _nama,
            petunjuk: 'mis. Oli mesin',
            galat: _galatNama,
            aktif: !menyimpan,
            onBerubah: (_) => setState(() => _galatNama = null),
          ),
          IsianPilihan<String>(
            label: 'Kategori',
            wajib: true,
            nilai: _kategori,
            pilihan: {
              for (final kategori in kategoriPerbekalan) kategori: kategori,
              // Kategori lama yang tidak ada di daftar tetap bisa disimpan.
              if (item != null) item.isian.kategori: item.isian.kategori,
            },
            petunjuk: 'Pilih kategori',
            galat: _galatKategori,
            aktif: !menyimpan,
            onPilih: (kategori) => setState(() {
              _kategori = kategori;
              _galatKategori = null;
            }),
          ),
          IsianTeks(
            label: 'Satuan',
            wajib: true,
            controller: _satuan,
            petunjuk: 'mis. liter',
            galat: _galatSatuan,
            aktif: !menyimpan,
            // Satuan juga tampil di kolom stok.
            onBerubah: (_) => setState(() => _galatSatuan = null),
          ),
          if (item == null)
            DuaIsian(
              kiri: IsianAngka(
                label: 'Stok awal',
                controller: _stokAwal,
                desimal: 2,
                satuan: satuan,
                aktif: !menyimpan,
              ),
              kanan: minimum,
            )
          else
            minimum,
          const Keterangan(
            'Tanda "stok rendah" muncul bila stok sama dengan atau di bawah '
            'minimum.',
          ),
          if (item != null)
            Tombol(
              label: 'Hapus item',
              gaya: GayaTombol.kedua,
              ikon: Ikon.delete,
              onTekan: menyimpan ? null : () => _hapus(item),
            ),
        ],
      ),
    );
  }
}
