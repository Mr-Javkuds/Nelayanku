import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../catatan/kerangka_catatan.dart';
import 'perawatan.dart';

/// Mencatat perawatan, atau mengubah perawatan [id] (NEL-10).
class HalamanFormPerawatan extends ConsumerStatefulWidget {
  const HalamanFormPerawatan({super.key, this.id, required this.onKembali});

  /// Id lokal perawatan. Kosong berarti mencatat yang baru.
  final String? id;

  /// Kembali ke daftar perawatan.
  final VoidCallback onKembali;

  @override
  ConsumerState<HalamanFormPerawatan> createState() =>
      _HalamanFormPerawatanState();
}

class _HalamanFormPerawatanState extends ConsumerState<HalamanFormPerawatan> {
  /// Catatan yang terakhir tampil. Setelah dihapus formulirnya tetap tampil
  /// sampai layar tertutup, supaya "Data tidak ditemukan." tidak berkedip.
  CatatanPerawatan? _terakhir;

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final judul = id == null ? 'Catat perawatan' : 'Ubah perawatan';
    final hasil = ref.watch(isiPerawatanProvider);
    final isi = hasil.value;

    for (final satu in isi?.catatan ?? const <CatatanPerawatan>[]) {
      if (satu.idLokal == id) _terakhir = satu;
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
        onCobaLagi: () => ref.invalidate(isiPerawatanProvider),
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
  final CatatanPerawatan? catatan;
  final VoidCallback onKembali;

  @override
  ConsumerState<_Formulir> createState() => _FormulirState();
}

class _FormulirState extends ConsumerState<_Formulir>
    with PenyimpanCatatan<_Formulir> {
  static const _tanpaPelayaran = '';

  late final IsianPerawatan? _lama = widget.catatan?.isian;

  /// Pilihan pelayaran, dengan kunci id lokalnya. Yang sudah ditutup hanya ada
  /// bila catatan ini memang tertaut ke sana.
  late final Map<String, PelayaranCatatan> _pelayaran = {
    for (final satu in [?widget.pelayaranAktif, ?_lama?.pelayaran])
      satu.idLokal: satu,
  };

  late final _deskripsi = TextEditingController(text: _lama?.deskripsi);
  late final _biaya = TextEditingController(
    text: switch (_lama) {
      final lama? => formatAngka(lama.biaya),
      null => null,
    },
  );
  late JenisPerawatan _jenis = _lama?.jenis ?? JenisPerawatan.rutin;
  late StatusPerawatan _status = _lama?.status ?? StatusPerawatan.terjadwal;
  late DateTime? _tanggal = _lama?.tanggal;
  late DateTime? _jadwal = _lama?.jadwalBerikutnya;
  late String _idPelayaran =
      (widget.catatan == null ? widget.pelayaranAktif : _lama?.pelayaran)
          ?.idLokal ??
      _tanpaPelayaran;

  String? _galatTanggal;
  String? _galatDeskripsi;
  String? _galatJadwal;

  @override
  void dispose() {
    _deskripsi.dispose();
    _biaya.dispose();
    super.dispose();
  }

  Future<bool> _jalankan(Future<void> Function(LayananPerawatan) aksi) =>
      simpanCatatan((wadah) async {
        await aksi(wadah.read(layananPerawatanProvider));
        wadah.invalidate(isiPerawatanProvider);
      });

  Future<void> _simpan(StatusPerawatan status) async {
    final tanggal = _tanggal;
    final deskripsi = _deskripsi.text.trim();
    final galatJadwal = periksaJadwal(tanggal, _jadwal);
    setState(() {
      galatUmum = null;
      _galatTanggal = tanggal == null ? 'Tanggal wajib diisi.' : null;
      _galatDeskripsi = deskripsi.isEmpty ? 'Deskripsi wajib diisi.' : null;
      _galatJadwal = galatJadwal;
    });
    if (tanggal == null || deskripsi.isEmpty || galatJadwal != null) return;

    final IsianPerawatan isian = (
      jenis: _jenis,
      tanggal: tanggal,
      deskripsi: deskripsi,
      biaya: bacaAngka(_biaya.text) ?? 0,
      status: status,
      jadwalBerikutnya: _jadwal,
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

  Future<void> _hapus(CatatanPerawatan catatan) async {
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Hapus perawatan ini?',
      isi: 'Catatan dan biayanya ikut terhapus.',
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
    final tahunIni = DateTime.now().year;
    final tanggal = _tanggal;

    return KerangkaFormulir(
      judul: widget.judul,
      onKembali: widget.onKembali,
      kanan: const [LencanaAntrean()],
      galat: galatUmum,
      aksi: ditutup
          ? null
          : Tombol(
              label: catatan == null ? 'Catat perawatan' : 'Simpan',
              memuat: menyimpan,
              onTekan: () => _simpan(_status),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          if (ditutup) const BannerPesan(pesanPelayaranDitutup),
          _PilihanBerlabel(
            label: 'Jenis',
            pilihan: [
              for (final jenis in JenisPerawatan.values)
                PilihanBulat(
                  label: jenis.nilai,
                  terpilih: jenis == _jenis,
                  onTekan: aktif ? () => setState(() => _jenis = jenis) : null,
                ),
            ],
          ),
          IsianTanggal(
            label: 'Tanggal',
            wajib: true,
            nilai: tanggal,
            palingAwal: DateTime(2000),
            palingAkhir: DateTime(tahunIni + 5, 12, 31),
            galat: _galatTanggal,
            aktif: aktif,
            onPilih: (baru) => setState(() {
              _tanggal = baru;
              _galatTanggal = null;
              _galatJadwal = null;
            }),
          ),
          IsianTeks(
            label: 'Deskripsi',
            wajib: true,
            controller: _deskripsi,
            petunjuk: 'Tulis apa yang diperiksa atau diperbaiki',
            baris: 3,
            batasHuruf: batasDeskripsi,
            galat: _galatDeskripsi,
            aktif: aktif,
            onBerubah: (_) => setState(() => _galatDeskripsi = null),
          ),
          IsianAngka(label: 'Biaya (Rp)', controller: _biaya, aktif: aktif),
          IsianPilihan<String>(
            label: 'Pelayaran terkait',
            nilai: _idPelayaran,
            pilihan: {
              for (final satu in _pelayaran.values)
                satu.idLokal: tulisPelayaran(satu),
              _tanpaPelayaran: 'Tanpa pelayaran',
            },
            aktif: aktif,
            onPilih: (id) => setState(() => _idPelayaran = id),
          ),
          IsianTanggal(
            label: 'Jadwal berikutnya',
            nilai: _jadwal,
            palingAwal: DateUtils.addDaysToDate(
              tanggal ?? DateUtils.dateOnly(DateTime.now()),
              1,
            ),
            palingAkhir: DateTime(tahunIni + 10, 12, 31),
            galat: _galatJadwal,
            aktif: aktif,
            onPilih: (baru) => setState(() {
              _jadwal = baru;
              _galatJadwal = null;
            }),
            onKosongkan: () => setState(() {
              _jadwal = null;
              _galatJadwal = null;
            }),
          ),
          _PilihanBerlabel(
            label: 'Status',
            pilihan: [
              for (final status in StatusPerawatan.values)
                PilihanBulat(
                  label: status.nilai,
                  terpilih: status == _status,
                  onTekan: aktif
                      ? () => setState(() => _status = status)
                      : null,
                ),
            ],
          ),
          if (catatan != null && !ditutup) ...[
            if (_lama?.status == StatusPerawatan.terjadwal)
              Tombol(
                label: 'Tandai selesai',
                gaya: GayaTombol.kedua,
                ikon: Ikon.checkCircle,
                onTekan: menyimpan
                    ? null
                    : () => _simpan(StatusPerawatan.selesai),
              ),
            Tombol(
              label: 'Hapus perawatan',
              gaya: GayaTombol.kedua,
              ikon: Ikon.delete,
              onTekan: menyimpan ? null : () => _hapus(catatan),
            ),
          ],
        ],
      ),
    );
  }
}

/// Beberapa pilihan bulat untuk satu pertanyaan wajib.
class _PilihanBerlabel extends StatelessWidget {
  const _PilihanBerlabel({required this.label, required this.pilihan});

  final String label;
  final List<Widget> pilihan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label*',
          style: Huruf.labelLg.copyWith(color: Warna.onSurfaceVariant),
        ),
        Wrap(spacing: Jarak.xl, children: pilihan),
      ],
    );
  }
}
