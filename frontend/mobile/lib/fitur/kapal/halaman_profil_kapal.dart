import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'kapal.dart';
import 'kerangka_kapal.dart';

/// Menambah kapal, atau mengubah profil kapal [id] (PGL-03).
class HalamanProfilKapal extends ConsumerWidget {
  const HalamanProfilKapal({
    super.key,
    this.id,
    required this.onPilihTab,
    required this.onKembali,
  });

  /// Kosong berarti menambah kapal.
  final String? id;
  final ValueChanged<int> onPilihTab;

  /// Kembali ke daftar kapal.
  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return KerangkaKapal(
      judul: id == null ? 'Tambah kapal' : 'Profil kapal',
      onPilihTab: onPilihTab,
      onKembali: onKembali,
      child: id == null
          ? _Formulir(onDitambah: onKembali)
          : _profil(ref.watch(daftarKapalProvider), ref),
    );
  }

  /// Kontrak tidak punya `GET /kapal/{id}`, jadi diambil dari daftar.
  Widget _profil(AsyncValue<DaftarKapal> hasil, WidgetRef ref) {
    final semua = kapalAkunIni(ref, hasil);
    if (semua == null && hasil.isLoading) {
      return const KeadaanMemuat(jumlah: 4, tinggi: 76);
    }
    for (final kapal in semua ?? const <KapalSaya>[]) {
      if (kapal.id == id) {
        return _Formulir(
          key: ValueKey(id),
          kapal: kapal,
          onDitambah: onKembali,
        );
      }
    }
    return KeadaanGalat(
      isi: semua == null
          ? bacaGalat(hasil.error).pesan
          : 'Data tidak ditemukan.',
      onCobaLagi: () => ref.invalidate(daftarKapalProvider),
    );
  }
}

class _Formulir extends ConsumerStatefulWidget {
  const _Formulir({super.key, this.kapal, required this.onDitambah});

  /// Kosong berarti menambah kapal.
  final KapalSaya? kapal;

  /// Dipanggil setelah kapal baru tersimpan, supaya tidak tersimpan dua kali.
  final VoidCallback onDitambah;

  @override
  ConsumerState<_Formulir> createState() => _FormulirState();
}

class _FormulirState extends ConsumerState<_Formulir> {
  static const _kolom = {
    KolomKapal.nama,
    KolomKapal.nomorRegistrasi,
    KolomKapal.pangkalan,
    KolomKapal.catatan,
  };

  /// Isi terakhir di server, pembanding untuk mencari kolom yang berubah.
  late KapalSaya? _tersimpan = widget.kapal;

  late final _nama = TextEditingController(text: _tersimpan?.profil.namaKapal);
  late final _registrasi = TextEditingController(
    text: _tersimpan?.profil.nomorRegistrasi,
  );
  late final _pangkalan = TextEditingController(
    text: _tersimpan?.profil.pangkalan ?? pangkalanBawaan,
  );
  late final _catatan = TextEditingController(text: _tersimpan?.profil.catatan);

  Map<String, String> _galatKolom = const {};

  /// Penolakan yang tidak menunjuk salah satu kolom.
  String? _galatUmum;
  bool _memuat = false;

  @override
  void dispose() {
    _nama.dispose();
    _registrasi.dispose();
    _pangkalan.dispose();
    _catatan.dispose();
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

  ProfilKapal _bacaIsian() {
    String? isiAtauNull(TextEditingController isian) {
      final isi = isian.text.trim();
      return isi.isEmpty ? null : isi;
    }

    return (
      namaKapal: _nama.text.trim(),
      nomorRegistrasi: isiAtauNull(_registrasi),
      pangkalan: isiAtauNull(_pangkalan) ?? pangkalanBawaan,
      catatan: isiAtauNull(_catatan),
    );
  }

  Future<void> _simpan() async {
    final profil = _bacaIsian();
    final namaKosong = profil.namaKapal.isEmpty;
    setState(() {
      _galatUmum = null;
      _galatKolom = {
        if (namaKosong) KolomKapal.nama: 'Nama kapal wajib diisi.',
      };
      _memuat = !namaKosong;
    });
    if (namaKosong) return;

    final layanan = ref.read(layananKapalProvider);
    final lama = _tersimpan;
    try {
      final KapalSaya baru;
      if (lama == null) {
        baru = await layanan.buat(profil);
      } else {
        final perubahan = perubahanProfil(lama.profil, profil);
        baru = perubahan.isEmpty
            ? lama
            : await layanan.ubah(lama.id, perubahan);
      }
      if (!mounted) return;
      ref.invalidate(daftarKapalProvider);
      if (lama == null) {
        tampilkanPesanSingkat(
          context,
          'Kapal tersimpan. Hubungi Admin untuk membuat akun nakhoda.',
        );
        widget.onDitambah();
        return;
      }
      tampilkanPesanSingkat(context, 'Tersimpan');
      _pangkalan.text = baru.profil.pangkalan;
      setState(() {
        _tersimpan = baru;
        _memuat = false;
      });
    } on Exception catch (ditolak) {
      if (!mounted) return;
      // Kapal baru mungkin sudah tersimpan walau jawabannya tidak sampai.
      if (lama == null) ref.invalidate(daftarKapalProvider);
      final galat = bacaGalat(ditolak);
      setState(() {
        _galatKolom = galat.kolom;
        _galatUmum = _kolom.any(galat.kolom.containsKey) ? null : galat.pesan;
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final galatUmum = _galatUmum;
    final nakhoda = _tersimpan?.namaNakhoda ?? 'Belum ada nakhoda';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        IsianTeks(
          label: 'Nama kapal',
          wajib: true,
          controller: _nama,
          petunjuk: 'mis. KM Sinar Laut Jaya',
          batasHuruf: 100,
          galat: _galatKolom[KolomKapal.nama],
          aktif: !_memuat,
          onBerubah: (_) => _hapusGalat(KolomKapal.nama),
        ),
        IsianTeks(
          label: 'Nomor registrasi',
          controller: _registrasi,
          petunjuk: 'mis. GT.120 No. 4521/Ba',
          batasHuruf: 50,
          galat: _galatKolom[KolomKapal.nomorRegistrasi],
          aktif: !_memuat,
          onBerubah: (_) => _hapusGalat(KolomKapal.nomorRegistrasi),
        ),
        IsianTeks(
          label: 'Pangkalan',
          controller: _pangkalan,
          petunjuk: pangkalanBawaan,
          ikonKanan: Ikon.locationOn,
          galat: _galatKolom[KolomKapal.pangkalan],
          aktif: !_memuat,
          onBerubah: (_) => _hapusGalat(KolomKapal.pangkalan),
        ),
        IsianTeks(
          label: 'Catatan',
          controller: _catatan,
          petunjuk: 'Catatan tentang kapal (opsional)',
          baris: 3,
          galat: _galatKolom[KolomKapal.catatan],
          aktif: !_memuat,
          onBerubah: (_) => _hapusGalat(KolomKapal.catatan),
        ),
        KartuDaftar(
          baris: [
            BarisDaftar(
              ikon: Ikon.person,
              judul: 'Nakhoda tertaut',
              keterangan: '$nakhoda · Penautan diatur Admin.',
            ),
          ],
        ),
        if (galatUmum != null)
          Semantics(
            liveRegion: true,
            child: BannerPesan(galatUmum, nada: NadaBanner.galat),
          ),
        Tombol(label: 'Simpan', memuat: _memuat, onTekan: _simpan),
      ],
    );
  }
}
