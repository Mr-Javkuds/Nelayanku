import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/alamat.dart';
import '../../app/kerangka_web.dart';
import '../../data/akun.dart';
import '../../data/galat.dart';
import 'isian_kapal.dart';
import 'tampilan_akun.dart';

/// Membuat akun Nelayan atau Pengelola (ADM-04).
class HalamanBuatAkun extends StatelessWidget {
  const HalamanBuatAkun({super.key});

  @override
  Widget build(BuildContext context) {
    return IsiHalaman(
      children: [
        const JejakHalaman('Buat akun'),
        const Text('Buat akun', style: Huruf.headlineLg),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: const Kartu(
              jarakDalam: EdgeInsets.all(Jarak.xl),
              child: _Formulir(),
            ),
          ),
        ),
      ],
    );
  }
}

class _Formulir extends ConsumerStatefulWidget {
  const _Formulir();

  @override
  ConsumerState<_Formulir> createState() => _FormulirState();
}

class _FormulirState extends ConsumerState<_Formulir> {
  // Nama kolom di kontrak API, dipakai untuk menempatkan pesan galat.
  static const _kolomPengguna = 'nama_pengguna';
  static const _kolomLengkap = 'nama_lengkap';
  static const _kolomSandi = 'sandi_awal';
  static const _kolomKapal = 'id_kapal';

  /// Peran Admin tidak ditawarkan, mengikuti desain.
  static const _pilihanPeran = [Peran.nelayan, Peran.pengelola];

  final _namaPengguna = TextEditingController();
  final _namaLengkap = TextEditingController();
  final _sandi = TextEditingController();
  Peran _peran = Peran.nelayan;
  String? _idKapal;

  Map<String, String> _galatKolom = const {};

  /// Penolakan yang tidak menunjuk salah satu kolom.
  String? _galatUmum;
  bool _memuat = false;

  bool get _perluKapal => _peran == Peran.nelayan;

  @override
  void dispose() {
    _namaPengguna.dispose();
    _namaLengkap.dispose();
    _sandi.dispose();
    super.dispose();
  }

  /// Pesan di kolom lain tetap tampil sampai kolom itu sendiri diubah.
  void _hapusGalat(String kolom) {
    if (_galatUmum == null && !_galatKolom.containsKey(kolom)) return;
    setState(() {
      _galatUmum = null;
      _galatKolom = {..._galatKolom}..remove(kolom);
    });
  }

  void _pilihPeran(Peran peran) {
    _hapusGalat(_kolomKapal);
    setState(() => _peran = peran);
  }

  Future<void> _simpan() async {
    // Tombol Enter tetap bisa ditekan walaupun tombol Simpan sedang mati.
    if (_memuat) return;
    if (_perluKapal && ref.read(pilihanKapalProvider).value == null) return;

    final akun = (
      namaPengguna: _namaPengguna.text.trim(),
      namaLengkap: _namaLengkap.text.trim(),
      sandiAwal: _sandi.text,
      peran: _peran,
      idKapal: _perluKapal ? _idKapal : null,
    );
    final galatPengguna = periksaNamaPengguna(akun.namaPengguna);
    final galatLengkap = periksaNamaLengkap(akun.namaLengkap);
    final galatSandi = periksaSandiBaru(akun.sandiAwal);
    final galatKolom = {
      _kolomPengguna: ?galatPengguna,
      _kolomLengkap: ?galatLengkap,
      _kolomSandi: ?galatSandi,
      if (_perluKapal && akun.idKapal == null)
        _kolomKapal: 'Pilih kapal untuk akun nelayan.',
    };
    setState(() {
      _galatUmum = null;
      _galatKolom = galatKolom;
      _memuat = galatKolom.isEmpty;
    });
    if (galatKolom.isNotEmpty) return;

    try {
      final layanan = ref.read(layananAkunProvider);
      await kirim(() => layanan.buat(akun));
      if (!mounted) return;
      tampilkanPesanSingkat(context, 'Akun ${akun.namaPengguna} dibuat.');
      context.go(ruteAkun);
    } on GalatLayanan catch (galat) {
      if (!mounted) return;
      final adaKolomnya = {
        _kolomPengguna,
        _kolomLengkap,
        _kolomSandi,
        if (_perluKapal) _kolomKapal,
      }.any(galat.kolom.containsKey);
      setState(() {
        _galatKolom = galat.kolom;
        _galatUmum = adaKolomnya ? null : galat.pesan;
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final galatUmum = _galatUmum;
    // Akun Nelayan tidak bisa disimpan sebelum daftar kapalnya tersedia.
    final kapalBelumAda =
        _perluKapal && ref.watch(pilihanKapalProvider).value == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        IsianTeks(
          label: 'Nama pengguna',
          wajib: true,
          controller: _namaPengguna,
          galat: _galatKolom[_kolomPengguna],
          aktif: !_memuat,
          onBerubah: (_) => _hapusGalat(_kolomPengguna),
          onSelesai: (_) => _simpan(),
        ),
        IsianTeks(
          label: 'Nama lengkap',
          wajib: true,
          controller: _namaLengkap,
          galat: _galatKolom[_kolomLengkap],
          aktif: !_memuat,
          onBerubah: (_) => _hapusGalat(_kolomLengkap),
          onSelesai: (_) => _simpan(),
        ),
        IsianSandi(
          label: 'Kata sandi awal',
          wajib: true,
          controller: _sandi,
          bantuan: 'Minimal 8 karakter',
          galat: _galatKolom[_kolomSandi],
          aktif: !_memuat,
          onBerubah: (_) => _hapusGalat(_kolomSandi),
          onSelesai: (_) => _simpan(),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Jarak.xs,
          children: [
            Text(
              'Peran*',
              style: Huruf.labelLg.copyWith(color: Warna.onSurfaceVariant),
            ),
            Wrap(
              spacing: Jarak.xl,
              children: [
                for (final peran in _pilihanPeran)
                  PilihanBulat(
                    label: peran.label,
                    terpilih: peran == _peran,
                    onTekan: _memuat ? null : () => _pilihPeran(peran),
                  ),
              ],
            ),
          ],
        ),
        if (_perluKapal)
          IsianKapal(
            nilai: _idKapal,
            bantuan: 'Satu kapal satu akun nelayan aktif.',
            galat: _galatKolom[_kolomKapal],
            aktif: !_memuat,
            onPilih: (id) {
              _hapusGalat(_kolomKapal);
              setState(() => _idKapal = id);
            },
          ),
        Text(
          'Hanya nama pengguna dan nama lengkap yang disimpan.',
          style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
        ),
        if (galatUmum != null)
          Semantics(
            liveRegion: true,
            child: BannerPesan(galatUmum, nada: NadaBanner.galat),
          ),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: Jarak.md,
          runSpacing: Jarak.sm,
          children: [
            Tombol(
              label: 'Batal',
              gaya: GayaTombol.kedua,
              ukuran: UkuranTombol.sedang,
              onTekan: _memuat ? null : () => context.go(ruteAkun),
            ),
            Tombol(
              label: 'Simpan',
              ukuran: UkuranTombol.sedang,
              memuat: _memuat,
              onTekan: kapalBelumAda ? null : _simpan,
            ),
          ],
        ),
      ],
    );
  }
}
