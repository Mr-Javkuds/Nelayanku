import 'package:domain/domain.dart'
    show
        batasHargaPerKg,
        hitungTotalPenjualan,
        periksaBerat,
        periksaTanggalHasil;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import '../pantauan/pantauan.dart' show tulisBerat;
import 'bagian_form_hasil.dart';
import 'hasil.dart';

/// Mencatat penjualan, atau mengubah [lama] (NEL-11).
class FormPenjualan extends ConsumerStatefulWidget {
  const FormPenjualan({super.key, this.lama, this.onJenisBaru});

  final CatatanPenjualan? lama;
  final BukaJenisBaru? onJenisBaru;

  @override
  ConsumerState<FormPenjualan> createState() => _FormPenjualanState();
}

class _FormPenjualanState extends ConsumerState<FormPenjualan>
    with PenyimpanCatatan, PenyimpanHasil {
  late final _lama = widget.lama?.isian;
  late final _lokasi = TextEditingController(text: _lama?.lokasi);
  late final _jumlah = TextEditingController(
    text: _lama == null ? null : formatAngka(_lama.jumlahX100, desimal: 2),
  );
  late final _harga = TextEditingController(
    text: _lama == null ? null : formatAngka(_lama.hargaPerKg),
  );
  late final _pembeli = TextEditingController(text: _lama?.pembeli);
  late String? _idJenis = _lama?.idJenis;
  late String? _idPersinggahan = _lama?.idPersinggahan;
  late DateTime _tanggal = _lama?.tanggal ?? DateTime.now();
  String? _galatJenis;
  String? _galatLokasi;
  String? _galatJumlah;
  String? _galatHarga;

  /// Stok saat penjualan ditolak karena melebihinya (D03).
  int? _stokKurang;

  @override
  void dispose() {
    _lokasi.dispose();
    _jumlah.dispose();
    _harga.dispose();
    _pembeli.dispose();
    super.dispose();
  }

  int get _isiJumlah => bacaAngka(_jumlah.text, desimal: 2) ?? 0;
  int get _isiHarga => bacaAngka(_harga.text) ?? 0;

  /// Kosong selama jumlah atau harganya belum diisi atau belum sah.
  int? get _total =>
      periksaBerat(_isiJumlah) != null ||
          _isiHarga == 0 ||
          _isiHarga > batasHargaPerKg
      ? null
      : hitungTotalPenjualan(jumlahX100: _isiJumlah, hargaPerKg: _isiHarga);

  Future<void> _simpan() async {
    final hasil = ref.read(isiHasilProvider);
    final isi = hasil.value!;
    final lama = widget.lama;
    final idJenis = hasil.isLoading ? _idJenis : idJenisMasihAda(isi, _idJenis);
    final lokasi = _lokasi.text.trim();
    final jumlah = _isiJumlah;
    final harga = _isiHarga;
    final stok = idJenis == null
        ? 0
        : stokX100(isi, idJenis, tanpaPenjualan: lama?.idLokal);
    final melebihi = idJenis != null && jumlah > stok;
    setState(() {
      _idJenis = idJenis;
      galatUmum = null;
      _stokKurang = melebihi ? stok : null;
      _galatJenis = idJenis == null ? 'Jenis ikan wajib dipilih.' : null;
      _galatLokasi = lokasi.isEmpty ? 'Lokasi wajib diisi.' : null;
      _galatJumlah =
          galatBerat(jumlah) ?? (melebihi ? 'Melebihi stok tersedia.' : null);
      _galatHarga = harga == 0
          ? 'Harus lebih dari 0.'
          : harga > batasHargaPerKg
          ? 'Maksimal ${formatRupiah(batasHargaPerKg)}.'
          : null;
    });
    if (idJenis == null ||
        _galatLokasi != null ||
        _galatJumlah != null ||
        _galatHarga != null) {
      return;
    }

    final berangkat = isi.waktuBerangkat;
    final perluKonfirmasi =
        berangkat != null &&
        periksaTanggalHasil(
              tanggal: _tanggal,
              waktuBerangkat: berangkat.toLocal(),
              sekarang: DateTime.now(),
              dikonfirmasi: false,
            ) !=
            null;
    if (perluKonfirmasi) {
      final setuju = await tanyaKonfirmasi(
        context,
        judul: 'Tanggal di luar rentang',
        isi: 'Tanggal di luar rentang pelayaran. Tetap simpan?',
        labelSetuju: 'Tetap simpan',
        labelBatal: 'Batal',
      );
      if (!setuju || !mounted) return;
    }

    final pembeli = _pembeli.text.trim();
    final IsianPenjualan isian = (
      idJenis: idJenis,
      idPersinggahan: _idPersinggahan,
      tanggal: DateUtils.dateOnly(_tanggal),
      lokasi: lokasi,
      jumlahX100: jumlah,
      hargaPerKg: harga,
      pembeli: pembeli.isEmpty ? null : pembeli,
    );
    final berhasil = await simpanHasil(
      (layanan) => lama == null
          ? layanan.catatPenjualan(isian, tanggalDikonfirmasi: perluKonfirmasi)
          : layanan.ubahPenjualan(
              lama.idLokal,
              isian,
              tanggalDikonfirmasi: perluKonfirmasi,
            ),
      tutup: lama != null,
    );
    if (!berhasil || !mounted || lama != null) return;
    // Jenis, tanggal, dan lokasi dibiarkan untuk catatan berikutnya.
    setState(() {
      _jumlah.clear();
      _harga.clear();
      _pembeli.clear();
    });
  }

  void _hapusGalatStok() {
    _stokKurang = null;
    _galatJumlah = null;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isiHasilProvider, (_, berikutnya) {
      if (berikutnya case AsyncData(:final value)
          when !berikutnya.isLoading &&
              _idJenis != null &&
              idJenisMasihAda(value, _idJenis) == null) {
        setState(() {
          _idJenis = null;
          _hapusGalatStok();
        });
      }
    });
    final lama = widget.lama;
    final isi = ref.watch(isiHasilProvider).value!;
    final galat = galatUmum;
    final stokKurang = _stokKurang;
    final total = _total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        JenisDanStok(
          isi: isi,
          idJenis: idJenisMasihAda(isi, _idJenis),
          tanpaPenjualan: lama?.idLokal,
          galat: _galatJenis,
          aktif: !menyimpan,
          onPilih: (id) => setState(() {
            _idJenis = id;
            _galatJenis = null;
            _hapusGalatStok();
          }),
          onJenisBaru: widget.onJenisBaru,
        ),
        IsianTanggal(
          label: 'Tanggal',
          wajib: true,
          nilai: _tanggal,
          palingAwal: DateTime(2000),
          palingAkhir: DateUtils.dateOnly(DateTime.now()),
          aktif: !menyimpan,
          onPilih: (tanggal) => setState(() => _tanggal = tanggal),
        ),
        if (isi.persinggahan.isNotEmpty)
          IsianPilihan<String>(
            label: 'Persinggahan',
            nilai: _idPersinggahan ?? '',
            pilihan: {
              '': 'Tanpa persinggahan',
              for (final satu in isi.persinggahan) satu.idLokal: satu.lokasi,
            },
            petunjuk: 'Pilih persinggahan',
            aktif: !menyimpan,
            onPilih: (id) => setState(() {
              _idPersinggahan = id.isEmpty ? null : id;
            }),
          ),
        IsianTeks(
          label: 'Lokasi/pelabuhan',
          wajib: true,
          controller: _lokasi,
          ikonKanan: Ikon.locationOn,
          galat: _galatLokasi,
          aktif: !menyimpan,
          onBerubah: (_) => setState(() => _galatLokasi = null),
        ),
        DuaIsian(
          kiri: IsianAngka(
            label: 'Jumlah (kg)',
            wajib: true,
            controller: _jumlah,
            desimal: 2,
            satuan: 'kg',
            galat: _galatJumlah,
            aktif: !menyimpan,
            onBerubah: (_) => setState(_hapusGalatStok),
          ),
          kanan: IsianAngka(
            label: 'Harga/kg (Rp)',
            wajib: true,
            controller: _harga,
            galat: _galatHarga,
            aktif: !menyimpan,
            onBerubah: (_) => setState(() => _galatHarga = null),
          ),
        ),
        IsianTeks(label: 'Pembeli', controller: _pembeli, aktif: !menyimpan),
        Container(
          padding: const EdgeInsets.all(Jarak.lg),
          decoration: BoxDecoration(
            color: Warna.surfaceContainerLow,
            borderRadius: BorderRadius.circular(Sudut.dasar),
          ),
          child: Text(
            'Total: ${total == null ? '-' : formatRupiah(total)}',
            style: Huruf.titleMd,
          ),
        ),
        if (stokKurang != null)
          Semantics(
            liveRegion: true,
            child: BannerPesan(
              'Ditolak: melebihi stok (tersedia ${tulisBerat(stokKurang)})',
              nada: NadaBanner.peringatan,
            ),
          ),
        if (galat != null) PesanGalat(galat),
        Tombol(
          label: lama == null ? 'Catat penjualan' : 'Simpan',
          memuat: menyimpan,
          onTekan: _simpan,
        ),
        if (lama != null)
          Tombol(
            label: 'Hapus penjualan',
            gaya: GayaTombol.kedua,
            ikon: Ikon.delete,
            onTekan: menyimpan
                ? null
                : () => hapusHasil(
                    'penjualan',
                    (layanan) => layanan.hapusPenjualan(lama.idLokal),
                  ),
          ),
      ],
    );
  }
}
