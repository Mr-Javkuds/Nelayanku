import 'package:api_client/api_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/koneksi_provider.dart'
    show adaKoneksiProvider, statusKoneksiProvider;
import '../../app/peran.dart';
import '../../app/sesi_provider.dart';
import '../../data/sesi.dart';

/// Layar Akun saya untuk Nelayan (NEL-18) dan Pengelola (PGL-11).
class HalamanAkunSaya extends ConsumerStatefulWidget {
  const HalamanAkunSaya({
    super.key,
    required this.onKembali,
    this.peranHarapan,
  });

  final VoidCallback onKembali;

  /// Bila diisi, sesi dengan peran berbeda dianggap tidak aktif.
  final Peran? peranHarapan;

  @override
  ConsumerState<HalamanAkunSaya> createState() => _HalamanAkunSayaState();
}

class _HalamanAkunSayaState extends ConsumerState<HalamanAkunSaya> {
  final _nama = TextEditingController();
  final _sandiLama = TextEditingController();
  final _sandiBaru = TextEditingController();
  final _konfirmasi = TextEditingController();

  bool _ubahNama = false;
  bool _memuatNama = false;
  bool _memuatSandi = false;
  String? _idPemilikNama, _namaTerbaru, _galatNama;
  String? _galatLama, _galatBaru, _galatKonfirmasi, _galatSandi;

  @override
  void dispose() {
    _nama.dispose();
    _sandiLama.dispose();
    _sandiBaru.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  String _pesanGalat(Object g, String bawaan) => switch (g) {
    api.GalatServer(:final pesan) => pesan,
    api.GalatKomunikasi(:final pesan) => pesan,
    api.GalatPermintaan(:final pesan) => pesan,
    _ => bawaan,
  };

  Future<void> _simpanNama(Sesi sesi) async {
    if (_memuatNama) return;
    if (!ref.read(adaKoneksiProvider)) {
      return setState(() => _galatNama = 'Perlu koneksi untuk mengubah nama.');
    }
    final nama = _nama.text.trim();
    if (nama.isEmpty) {
      return setState(() => _galatNama = 'Nama lengkap wajib diisi.');
    }
    setState(() {
      _memuatNama = true;
      _galatNama = null;
    });
    final idAwal = sesi.idPengguna;
    final tokenAwal = sesi.token;
    final sesiNotifier = ref.read(sesiProvider.notifier);
    try {
      final hasil = await ref
          .read(klienLoginProvider)
          .ubahAkunSaya(namaLengkap: nama, token: tokenAwal);
      if (mounted) {
        final kini = ref.read(sesiProvider);
        if (kini?.idPengguna != idAwal || kini?.token != tokenAwal) return;
      }
      await sesiNotifier.perbaruiNama(
        hasil.namaLengkap,
        idPengguna: idAwal,
        token: tokenAwal,
      );
      if (!mounted) return;
      final kini = ref.read(sesiProvider);
      if (kini?.idPengguna != idAwal || kini?.token != tokenAwal) return;
      setState(() {
        _idPemilikNama = idAwal;
        _namaTerbaru = hasil.namaLengkap;
        _ubahNama = _memuatNama = false;
      });
      tampilkanPesanSingkat(context, 'Nama lengkap diperbarui.');
    } catch (g) {
      if (!mounted) return;
      final kini = ref.read(sesiProvider);
      if (kini?.idPengguna != idAwal || kini?.token != tokenAwal) return;
      final kolom = g is api.GalatServer ? g.kolom['nama_lengkap'] : null;
      setState(() {
        _galatNama = kolom ?? _pesanGalat(g, 'Gagal mengubah nama. Coba lagi.');
        _memuatNama = false;
      });
    }
  }

  Future<void> _gantiSandi(Sesi sesi) async {
    if (_memuatSandi) return;
    setState(
      () => _galatLama = _galatBaru = _galatKonfirmasi = _galatSandi = null,
    );
    if (!ref.read(adaKoneksiProvider)) {
      return setState(
        () => _galatSandi = 'Perlu koneksi untuk mengganti kata sandi.',
      );
    }
    final galatLama = _sandiLama.text.isEmpty
        ? 'Sandi lama wajib diisi.'
        : null;
    final galatBaru = _sandiBaru.text.isEmpty
        ? 'Sandi baru wajib diisi.'
        : _sandiBaru.text.length < 8
        ? 'Kata sandi minimal 8 karakter.'
        : null;
    final galatKonfirmasi = _sandiBaru.text != _konfirmasi.text
        ? 'Konfirmasi sandi baru tidak sama.'
        : null;
    if (galatLama != null || galatBaru != null || galatKonfirmasi != null) {
      return setState(() {
        _galatLama = galatLama;
        _galatBaru = galatBaru;
        _galatKonfirmasi = galatKonfirmasi;
      });
    }
    setState(() => _memuatSandi = true);
    final idAwal = sesi.idPengguna;
    final tokenAwal = sesi.token;
    final sesiNotifier = ref.read(sesiProvider.notifier);
    var berhasil = false;
    try {
      await ref
          .read(klienLoginProvider)
          .gantiSandi(
            sandiLama: _sandiLama.text,
            sandiBaru: _sandiBaru.text,
            token: tokenAwal,
          );
      berhasil = true;
    } catch (g) {
      if (!mounted) return;
      final kini = ref.read(sesiProvider);
      if (kini?.idPengguna != idAwal || kini?.token != tokenAwal) return;
      setState(() {
        if (g is api.GalatServer) {
          _galatLama = g.kolom['sandi_lama'];
          _galatBaru = g.kolom['sandi_baru'];
        }
        if (_galatLama == null && _galatBaru == null) {
          _galatSandi = _pesanGalat(g, 'Gagal mengganti kata sandi.');
        }
        _memuatSandi = false;
      });
    }
    if (!berhasil) return;
    if (mounted) {
      final kini = ref.read(sesiProvider);
      if (kini?.idPengguna != idAwal || kini?.token != tokenAwal) return;
      _sandiLama.clear();
      _sandiBaru.clear();
      _konfirmasi.clear();
      tampilkanPesanSingkat(
        context,
        'Kata sandi diganti. Silakan masuk kembali.',
      );
    }
    try {
      await sesiNotifier.keluar(idPengguna: idAwal, token: tokenAwal);
    } catch (_) {
      if (mounted) {
        setState(() {
          _galatSandi =
              'Kata sandi sudah diganti. Gagal menghapus sesi, silakan keluar.';
          _memuatSandi = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(sesiProvider);
    final sesi = widget.peranHarapan == null || s?.peran == widget.peranHarapan
        ? s
        : null;
    final terhubung = sesi == null ? true : ref.watch(adaKoneksiProvider);
    final namaTampil = sesi == null
        ? '-'
        : (sesi.idPengguna == _idPemilikNama
              ? (_namaTerbaru ?? sesi.namaLengkap)
              : sesi.namaLengkap);
    final peran = switch (sesi?.peran) {
      Peran.nelayan => 'Nelayan',
      Peran.pengelola => 'Pengelola',
      null => '-',
    };

    return Scaffold(
      appBar: BarAtas(judul: 'Akun saya', onKembali: widget.onKembali),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.lg,
          children: [
            if (sesi != null && !terhubung)
              BannerPesan(
                'Tidak ada koneksi. Menampilkan data dari sesi tersimpan.',
                aksi: 'Coba lagi',
                onAksi: () => ref.invalidate(statusKoneksiProvider),
              ),
            KartuDaftar(
              baris: [
                if (sesi != null)
                  BarisDaftar(
                    ikon: Ikon.person,
                    judul: 'Nama pengguna',
                    keterangan: sesi.namaPengguna ?? '-',
                  ),
                BarisDaftar(
                  ikon: Ikon.person,
                  judul: 'Nama lengkap',
                  keterangan: namaTampil,
                ),
                BarisDaftar(
                  ikon: Ikon.manageAccounts,
                  judul: 'Peran',
                  keterangan: peran,
                ),
                if (sesi?.peran == Peran.nelayan)
                  BarisDaftar(
                    ikon: Ikon.directionsBoat,
                    judul: 'Kapal',
                    keterangan: sesi!.namaKapal ?? '-',
                  ),
              ],
            ),
            if (sesi?.peran == Peran.pengelola)
              _bagianUbahNama(sesi!, namaTampil),
            if (sesi != null) _bagianGantiSandi(sesi),
          ],
        ),
      ),
    );
  }

  Widget _bagianUbahNama(Sesi sesi, String namaTampil) {
    if (!_ubahNama) {
      return Tombol(
        label: 'Ubah nama',
        gaya: GayaTombol.kedua,
        ukuran: UkuranTombol.sedang,
        ikon: Ikon.edit,
        onTekan: () => setState(() {
          _nama.text = namaTampil;
          _galatNama = null;
          _ubahNama = true;
        }),
      );
    }
    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.md,
        children: [
          IsianTeks(
            label: 'Nama lengkap',
            controller: _nama,
            wajib: true,
            galat: _galatNama,
          ),
          Tombol(
            label: 'Simpan nama',
            memuat: _memuatNama,
            onTekan: () => _simpanNama(sesi),
          ),
          Tombol(
            label: 'Batal',
            gaya: GayaTombol.teks,
            onTekan: _memuatNama
                ? null
                : () => setState(() => _ubahNama = false),
          ),
        ],
      ),
    );
  }

  Widget _bagianGantiSandi(Sesi sesi) => Kartu(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.md,
      children: [
        Text('Ganti kata sandi', style: Huruf.titleMd),
        IsianSandi(
          label: 'Sandi lama',
          controller: _sandiLama,
          wajib: true,
          galat: _galatLama,
        ),
        IsianSandi(
          label: 'Sandi baru',
          controller: _sandiBaru,
          wajib: true,
          bantuan: 'Minimal 8 karakter',
          galat: _galatBaru,
        ),
        IsianSandi(
          label: 'Konfirmasi sandi baru',
          controller: _konfirmasi,
          wajib: true,
          galat: _galatKonfirmasi,
          onSelesai: (_) => _gantiSandi(sesi),
        ),
        if (_galatSandi != null)
          Semantics(
            liveRegion: true,
            child: BannerPesan(_galatSandi!, nada: NadaBanner.galat),
          ),
        Tombol(
          label: 'Ganti sandi',
          memuat: _memuatSandi,
          onTekan: () => _gantiSandi(sesi),
        ),
        Text(
          'Lupa kata sandi? Hubungi Admin.',
          style: Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant),
        ),
      ],
    ),
  );
}
