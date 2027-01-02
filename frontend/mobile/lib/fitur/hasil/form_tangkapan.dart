import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import 'bagian_form_hasil.dart';
import 'hasil.dart';

/// Mencatat tangkapan, atau mengubah [lama] (NEL-11).
class FormTangkapan extends ConsumerStatefulWidget {
  const FormTangkapan({super.key, this.lama, this.onJenisBaru});

  final CatatanTangkapan? lama;
  final BukaJenisBaru? onJenisBaru;

  @override
  ConsumerState<FormTangkapan> createState() => _FormTangkapanState();
}

class _FormTangkapanState extends ConsumerState<FormTangkapan>
    with PenyimpanCatatan, PenyimpanHasil {
  late final _lama = widget.lama?.isian;
  late final _lokasi = TextEditingController(text: _lama?.lokasiPerairan);
  late final _berat = TextEditingController(
    text: _lama == null ? null : formatAngka(_lama.beratX100, desimal: 2),
  );
  late String? _idJenis = _lama?.idJenis;
  late DateTime _tanggal = _lama?.tanggal ?? DateTime.now();
  String? _galatJenis;
  String? _galatBerat;

  @override
  void dispose() {
    _lokasi.dispose();
    _berat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final hasil = ref.read(isiHasilProvider);
    final isi = hasil.value!;
    final idJenis = hasil.isLoading ? _idJenis : idJenisMasihAda(isi, _idJenis);
    final berat = bacaAngka(_berat.text, desimal: 2) ?? 0;
    setState(() {
      _idJenis = idJenis;
      galatUmum = null;
      _galatJenis = idJenis == null ? 'Jenis ikan wajib dipilih.' : null;
      _galatBerat = galatBerat(berat);
    });
    if (idJenis == null || _galatBerat != null) return;

    final lokasi = _lokasi.text.trim();
    final IsianTangkapan isian = (
      idJenis: idJenis,
      tanggal: DateUtils.dateOnly(_tanggal),
      lokasiPerairan: lokasi.isEmpty ? null : lokasi,
      beratX100: berat,
    );
    final lama = widget.lama;
    final berhasil = await simpanHasil(
      (layanan) => lama == null
          ? layanan.catatTangkapan(isian)
          : layanan.ubahTangkapan(lama.idLokal, isian),
      tutup: lama != null,
    );
    // Jenis, tanggal, dan lokasi dibiarkan untuk catatan berikutnya.
    if (berhasil && mounted && lama == null) _berat.clear();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isiHasilProvider, (_, berikutnya) {
      if (berikutnya case AsyncData(:final value)
          when !berikutnya.isLoading &&
              _idJenis != null &&
              idJenisMasihAda(value, _idJenis) == null) {
        setState(() => _idJenis = null);
      }
    });
    final isi = ref.watch(isiHasilProvider).value!;
    final lama = widget.lama;
    final galat = galatUmum;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        JenisDanStok(
          isi: isi,
          idJenis: idJenisMasihAda(isi, _idJenis),
          galat: _galatJenis,
          aktif: !menyimpan,
          onPilih: (id) => setState(() {
            _idJenis = id;
            _galatJenis = null;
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
        IsianTeks(
          label: 'Lokasi perairan',
          controller: _lokasi,
          ikonKanan: Ikon.locationOn,
          aktif: !menyimpan,
        ),
        IsianAngka(
          label: 'Berat (kg)',
          wajib: true,
          controller: _berat,
          desimal: 2,
          satuan: 'kg',
          galat: _galatBerat,
          aktif: !menyimpan,
          onBerubah: (_) => setState(() => _galatBerat = null),
        ),
        if (galat != null) PesanGalat(galat),
        Tombol(
          label: lama == null ? 'Catat tangkapan' : 'Simpan',
          memuat: menyimpan,
          onTekan: _simpan,
        ),
        if (lama != null)
          Tombol(
            label: 'Hapus tangkapan',
            gaya: GayaTombol.kedua,
            ikon: Ikon.delete,
            onTekan: menyimpan
                ? null
                : () => hapusHasil(
                    'tangkapan',
                    (layanan) => layanan.hapusTangkapan(lama.idLokal),
                  ),
          ),
      ],
    );
  }
}
