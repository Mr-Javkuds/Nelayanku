import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../data/akun.dart';
import '../../data/galat.dart';
import 'tampilan_akun.dart';

/// Membuka dialog reset sandi. Hasilnya `true` bila sandi sudah diganti.
Future<bool> bukaResetSandi(BuildContext context, Akun akun) {
  return _bukaDialog(context, _DialogResetSandi(akun));
}

/// Membuka dialog ubah tautan kapal. Hasilnya `true` bila tautan sudah diganti.
Future<bool> bukaUbahKapal(BuildContext context, Akun akun) {
  return _bukaDialog(context, _DialogUbahKapal(akun));
}

Future<bool> _bukaDialog(BuildContext context, Widget dialog) async {
  final tersimpan = await showDialog<bool>(
    context: context,
    // Isian tidak hilang karena salah tekan di luar dialog.
    barrierDismissible: false,
    builder: (_) => dialog,
  );
  return tersimpan ?? false;
}

class _DialogResetSandi extends ConsumerStatefulWidget {
  const _DialogResetSandi(this.akun);

  final Akun akun;

  @override
  ConsumerState<_DialogResetSandi> createState() => _DialogResetSandiState();
}

class _DialogResetSandiState extends ConsumerState<_DialogResetSandi> {
  final _sandi = TextEditingController();
  final _ulangi = TextEditingController();

  String? _galat;
  String? _galatSandi;
  String? _galatUlangi;
  bool _memuat = false;

  @override
  void dispose() {
    _sandi.dispose();
    _ulangi.dispose();
    super.dispose();
  }

  void _hapusGalat() {
    if (_galat == null && _galatSandi == null && _galatUlangi == null) return;
    setState(() {
      _galat = null;
      _galatSandi = null;
      _galatUlangi = null;
    });
  }

  Future<void> _simpan() async {
    if (_memuat) return;
    final sandi = _sandi.text;
    final galatSandi = sandi.characters.length < 8
        ? 'Kata sandi minimal 8 karakter.'
        : null;
    final galatUlangi = _ulangi.text == sandi
        ? null
        : 'Isinya belum sama dengan sandi baru.';
    final sah = galatSandi == null && galatUlangi == null;
    setState(() {
      _galat = null;
      _galatSandi = galatSandi;
      _galatUlangi = galatUlangi;
      _memuat = sah;
    });
    if (!sah) return;

    try {
      final layanan = ref.read(layananAkunProvider);
      await kirim(() => layanan.resetSandi(widget.akun.id, sandiBaru: sandi));
      if (mounted) Navigator.pop(context, true);
    } on GalatLayanan catch (galat) {
      if (!mounted) return;
      setState(() {
        _galatSandi = galat.kolom['sandi_baru'];
        _galat = _galatSandi == null ? galat.pesan : null;
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _RangkaDialog(
      judul: 'Reset kata sandi',
      keterangan: 'Akun ${widget.akun.namaPengguna}',
      galat: _galat,
      memuat: _memuat,
      onSimpan: _simpan,
      isian: [
        IsianSandi(
          label: 'Sandi baru',
          wajib: true,
          controller: _sandi,
          bantuan: 'Minimal 8 karakter',
          galat: _galatSandi,
          aktif: !_memuat,
          onBerubah: (_) => _hapusGalat(),
          onSelesai: (_) => _simpan(),
        ),
        IsianSandi(
          label: 'Ulangi sandi baru',
          wajib: true,
          controller: _ulangi,
          galat: _galatUlangi,
          aktif: !_memuat,
          onBerubah: (_) => _hapusGalat(),
          onSelesai: (_) => _simpan(),
        ),
      ],
    );
  }
}

class _DialogUbahKapal extends ConsumerStatefulWidget {
  const _DialogUbahKapal(this.akun);

  final Akun akun;

  @override
  ConsumerState<_DialogUbahKapal> createState() => _DialogUbahKapalState();
}

class _DialogUbahKapalState extends ConsumerState<_DialogUbahKapal> {
  String? _idKapal;
  String? _galat;
  String? _galatKapal;
  bool _memuat = false;

  Future<void> _simpan() async {
    final idKapal = _idKapal;
    setState(() {
      _galat = null;
      _galatKapal = idKapal == null ? 'Pilih kapal untuk akun nelayan.' : null;
      _memuat = idKapal != null;
    });
    if (idKapal == null) return;

    try {
      final layanan = ref.read(layananAkunProvider);
      await kirim(() => layanan.ubahKapal(widget.akun.id, idKapal: idKapal));
      if (mounted) Navigator.pop(context, true);
    } on GalatLayanan catch (galat) {
      if (!mounted) return;
      setState(() {
        _galatKapal = galat.kolom['id_kapal'];
        _galat = _galatKapal == null ? galat.pesan : null;
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final akun = widget.akun;
    final sekarang = akun.kapal;
    final hasil = ref.watch(pilihanKapalProvider);
    final semua = hasil.value;

    return _RangkaDialog(
      judul: 'Ubah tautan kapal',
      keterangan: [
        'Akun ${akun.namaPengguna}',
        if (sekarang != null) 'saat ini ${sekarang.nama}',
      ].join(' · '),
      galat: _galat,
      memuat: _memuat,
      onSimpan: semua == null ? null : _simpan,
      isian: [
        if (semua != null)
          IsianPilihan<String>(
            label: 'Kapal',
            wajib: true,
            petunjuk: 'Pilih kapal',
            nilai: _idKapal,
            pilihan: {
              for (final kapal in semua)
                if (kapal.id != sekarang?.id)
                  kapal.id: '${kapal.nama} – ${kapal.namaPengelola}',
            },
            bantuan:
                semua.any(
                  (kapal) => kapal.id == _idKapal && !kapal.punyaNelayanAktif,
                )
                ? 'Kapal ini belum punya akun nelayan aktif.'
                : null,
            galat: _galatKapal,
            aktif: !_memuat,
            onPilih: (id) => setState(() {
              _idKapal = id;
              _galat = null;
              _galatKapal = null;
            }),
          )
        else if (hasil.isLoading)
          const KeadaanMemuat(jumlah: 1, tinggi: 78)
        else
          BannerPesan(
            pesanGalat(hasil.error),
            nada: NadaBanner.galat,
            aksi: 'Coba lagi',
            onAksi: () => ref.invalidate(pilihanKapalProvider),
          ),
      ],
    );
  }
}

/// Susunan yang sama untuk dialog berisian: judul, isian, lalu Batal dan Simpan.
class _RangkaDialog extends StatelessWidget {
  const _RangkaDialog({
    required this.judul,
    required this.keterangan,
    required this.isian,
    required this.galat,
    required this.memuat,
    required this.onSimpan,
  });

  final String judul;
  final String keterangan;
  final List<Widget> isian;
  final String? galat;
  final bool memuat;
  final VoidCallback? onSimpan;

  @override
  Widget build(BuildContext context) {
    final galat = this.galat;

    return Dialog(
      backgroundColor: Warna.surfaceContainerLowest,
      insetPadding: const EdgeInsets.all(Jarak.xl),
      constraints: const BoxConstraints(maxWidth: 480),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sudut.lg),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Jarak.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.lg,
          children: [
            Text(judul, style: Huruf.headlineMd),
            Text(
              keterangan,
              style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
            ),
            ...isian,
            if (galat != null)
              Semantics(
                liveRegion: true,
                child: BannerPesan(galat, nada: NadaBanner.galat),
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
                  onTekan: memuat ? null : () => Navigator.pop(context, false),
                ),
                Tombol(
                  label: 'Simpan',
                  ukuran: UkuranTombol.sedang,
                  memuat: memuat,
                  onTekan: onSimpan,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
