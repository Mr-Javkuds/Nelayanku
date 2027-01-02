import 'package:domain/domain.dart' show periksaNamaJenisIkan;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/sesi.dart';
import '../catatan/kerangka_catatan.dart';
import '../pelayaran/hasil_pelayaran.dart' show hasilPelayaranProvider;
import 'hasil.dart';

/// Lembar bawah untuk menambah, mengubah, dan menghapus jenis ikan (NEL-12).
/// Hasilnya id lokal jenis yang baru atau diubah, atau `null` bila batal.
Future<String?> tampilkanJenisIkanBaru(
  BuildContext context, {
  String? idUbah,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Padding(
    // Naik mengikuti papan ketik.
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: _LembarJenisIkan(idUbah: idUbah),
  ),
);

class _LembarJenisIkan extends ConsumerStatefulWidget {
  const _LembarJenisIkan({this.idUbah});

  final String? idUbah;

  @override
  ConsumerState<_LembarJenisIkan> createState() => _LembarJenisIkanState();
}

class _LembarJenisIkanState extends ConsumerState<_LembarJenisIkan>
    with PenyimpanCatatan {
  final _nama = TextEditingController();
  final _keterangan = TextEditingController();
  late final Sesi? _sesiAwal;
  String? _idDiubah;
  String? _galatNama;
  bool _sudahIsiAwal = false;

  @override
  void initState() {
    super.initState();
    _sesiAwal = ref.read(sesiProvider);
  }

  @override
  void dispose() {
    _nama.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  bool _sesiMasihSama(Sesi? sekarang) => identical(sekarang, _sesiAwal);

  void _tutupBilaTerbuka() {
    if (mounted && masihTerbuka) Navigator.pop(context);
  }

  void _pilih(JenisIkanKapal? item) {
    _nama.text = item?.namaIkan ?? '';
    _keterangan.text = item?.keterangan ?? '';
    setState(() {
      _idDiubah = item?.idLokal;
      _galatNama = null;
      galatUmum = null;
    });
  }

  void _muatUlang(ProviderContainer wadah) => wadah
    ..invalidate(isiHasilProvider)
    ..invalidate(hasilPelayaranProvider);

  Future<void> _simpan(List<JenisIkanKapal> jenis) async {
    if (!_sesiMasihSama(ref.read(sesiProvider))) {
      _tutupBilaTerbuka();
      return;
    }
    final idDiubah = _idDiubah;
    final ditolak = periksaNamaJenisIkan(
      _nama.text,
      jenis.where((satu) => satu.idLokal != idDiubah).map((s) => s.namaIkan),
    );
    setState(() => _galatNama = ditolak?.pesan);
    if (ditolak != null) return;

    String? id = idDiubah;
    var tersimpan = false;
    final berhasil = await simpanCatatan((wadah) async {
      if (!_sesiMasihSama(wadah.read(sesiProvider))) return;
      final layanan = wadah.read(layananHasilProvider);
      if (idDiubah == null) {
        id = await layanan.tambahJenis(
          nama: _nama.text,
          keterangan: _keterangan.text,
        );
      } else {
        await layanan.ubahJenis(
          idDiubah,
          nama: _nama.text,
          keterangan: _keterangan.text,
        );
      }
      tersimpan = true;
      // Di sini supaya daftarnya tetap dimuat ulang walau lembar sudah ditutup.
      if (_sesiMasihSama(wadah.read(sesiProvider))) _muatUlang(wadah);
    });
    if (!berhasil || !tersimpan || !mounted) return;
    if (idDiubah == null || widget.idUbah != null) {
      if (masihTerbuka) Navigator.pop(context, id);
      return;
    }
    menyimpan = false;
    _pilih(null);
  }

  Future<void> _hapus(JenisIkanKapal item) async {
    if (!_sesiMasihSama(ref.read(sesiProvider))) {
      _tutupBilaTerbuka();
      return;
    }
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Hapus jenis ikan?',
      isi: '${item.namaIkan} akan dihapus dari daftar jenis ikan.',
      labelSetuju: 'Hapus',
      bahaya: true,
    );
    if (!mounted) return;
    if (!_sesiMasihSama(ref.read(sesiProvider))) {
      _tutupBilaTerbuka();
      return;
    }
    if (!setuju) return;

    var terhapus = false;
    final berhasil = await simpanCatatan((wadah) async {
      if (!_sesiMasihSama(wadah.read(sesiProvider))) return;
      await wadah.read(layananHasilProvider).hapusJenis(item.idLokal);
      terhapus = true;
      if (_sesiMasihSama(wadah.read(sesiProvider))) _muatUlang(wadah);
    });
    if (!berhasil || !terhapus || !mounted) return;
    menyimpan = false;
    if (_idDiubah == item.idLokal) {
      _pilih(null);
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Sesi?>(sesiProvider, (_, baru) {
      if (baru?.idPengguna == _sesiAwal?.idPengguna) return;
      _pilih(null);
      _tutupBilaTerbuka();
    });
    final galat = galatUmum;
    final hasil = ref.watch(isiHasilProvider);
    final jenis = switch (hasil) {
      AsyncData(:final value) => value.jenis,
      _ => const <JenisIkanKapal>[],
    };
    if (!_sudahIsiAwal && widget.idUbah != null && hasil is AsyncData) {
      _sudahIsiAwal = true;
      final awal = jenis.where((s) => s.idLokal == widget.idUbah).firstOrNull;
      if (awal != null) {
        _idDiubah = awal.idLokal;
        _nama.text = awal.namaIkan;
        _keterangan.text = awal.keterangan ?? '';
      }
    }
    final mengubah = _idDiubah != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Jarak.tepiLayar),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          Semantics(
            header: true,
            child: Text(
              mengubah ? 'Ubah jenis ikan' : 'Jenis ikan baru',
              style: Huruf.headlineMd,
            ),
          ),
          IsianTeks(
            label: 'Nama ikan',
            wajib: true,
            controller: _nama,
            galat: _galatNama,
            aktif: !menyimpan,
            onBerubah: (_) => setState(() => _galatNama = null),
          ),
          IsianTeks(
            label: 'Keterangan',
            controller: _keterangan,
            baris: 3,
            aktif: !menyimpan,
          ),
          if (galat != null) PesanGalat(galat),
          Tombol(
            label: mengubah ? 'Simpan' : 'Tambah jenis ikan',
            memuat: menyimpan,
            onTekan: () => _simpan(jenis),
          ),
          if (mengubah && widget.idUbah == null)
            Tombol(
              label: 'Batal ubah',
              gaya: GayaTombol.teks,
              onTekan: menyimpan ? null : () => _pilih(null),
            ),
          if (jenis.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text('Daftar jenis ikan', style: Huruf.titleMd),
            ),
            KartuDaftar(
              baris: [
                for (final satu in jenis)
                  BarisDaftar(
                    judul: satu.namaIkan,
                    keterangan: satu.keterangan,
                    kanan: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Ubah ${satu.namaIkan}',
                          icon: const Icon(Ikon.edit),
                          onPressed: menyimpan ? null : () => _pilih(satu),
                        ),
                        IconButton(
                          tooltip: 'Hapus ${satu.namaIkan}',
                          icon: const Icon(Ikon.delete),
                          onPressed: menyimpan ? null : () => _hapus(satu),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
