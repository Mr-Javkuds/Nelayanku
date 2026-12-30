import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/alamat.dart';
import '../../app/kerangka_web.dart';
import '../../data/akun.dart';
import '../../data/galat.dart';
import 'dialog_akun.dart';
import 'tampilan_akun.dart';

/// Detail akun beserta tindakannya (ADM-05).
class HalamanDetailAkun extends ConsumerWidget {
  const HalamanDetailAkun({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(akunProvider(id));
    final akun = hasil.value;

    return IsiHalaman(
      children: [
        _JejakHalaman(akun?.namaPengguna),
        if (akun != null) ...[
          Wrap(
            spacing: Jarak.md,
            runSpacing: Jarak.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(akun.namaPengguna, style: Huruf.headlineLg),
              ChipStatusAkun(akun.status),
            ],
          ),
          if (akun.status == StatusAkun.terkunci)
            BannerPesan(
              '${tulisTerkunci(akun)} setelah ${akun.gagalLogin} kali gagal '
              'login.',
              nada: NadaBanner.peringatan,
            ),
          if (akun.status == StatusAkun.nonaktif)
            const BannerPesan('Akun nonaktif. Akun tidak dapat login.'),
          _KartuInformasi(akun),
          // Akun Admin tidak boleh direset atau dinonaktifkan dari sini.
          if (akun.peran != Peran.admin) _KartuTindakan(akun),
        ] else if (hasil.isLoading)
          const KeadaanMemuat(jumlah: 2, tinggi: 200)
        else
          KeadaanGalat(
            isi: pesanGalat(hasil.error),
            onCobaLagi: () => ref.invalidate(akunProvider(id)),
          ),
      ],
    );
  }
}

/// Tulisan `Akun / nama.pengguna` untuk kembali ke daftar.
class _JejakHalaman extends StatelessWidget {
  const _JejakHalaman(this.namaPengguna);

  final String? namaPengguna;

  @override
  Widget build(BuildContext context) {
    final abu = Huruf.bodyMd.copyWith(color: Warna.onSurfaceVariant);

    return Row(
      children: [
        Semantics(
          link: true,
          child: InkWell(
            onTap: () => context.go(ruteAkun),
            child: Text(
              'Akun',
              style: Huruf.bodyMd.copyWith(color: Warna.primary),
            ),
          ),
        ),
        Expanded(child: Text('  /  ${namaPengguna ?? ''}', style: abu)),
      ],
    );
  }
}

class _KartuInformasi extends StatelessWidget {
  const _KartuInformasi(this.akun);

  final Akun akun;

  @override
  Widget build(BuildContext context) {
    final terkunciHingga = akun.terkunciHingga?.toLocal();

    return _KartuBagian(
      judul: 'Informasi akun',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Jarak.xl,
        children: [
          Expanded(
            child: _KolomInformasi({
              'Nama pengguna': akun.namaPengguna,
              'Nama lengkap': akun.namaLengkap,
              'Peran': akun.peran.label,
              'Kapal tertaut': akun.kapal?.nama ?? '–',
            }),
          ),
          Expanded(
            child: _KolomInformasi({
              'Status': akun.status.label,
              'Gagal login': '${akun.gagalLogin} kali',
              'Terkunci hingga': terkunciHingga == null
                  ? '–'
                  : formatTanggalJam(terkunciHingga),
            }),
          ),
        ],
      ),
    );
  }
}

class _KolomInformasi extends StatelessWidget {
  const _KolomInformasi(this.isi);

  final Map<String, String> isi;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Jarak.lg,
      children: [
        for (final MapEntry(key: label, value: nilai) in isi.entries)
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  label,
                  style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
                ),
                Text(nilai, style: Huruf.bodyLg),
              ],
            ),
          ),
      ],
    );
  }
}

class _KartuTindakan extends ConsumerStatefulWidget {
  const _KartuTindakan(this.akun);

  final Akun akun;

  @override
  ConsumerState<_KartuTindakan> createState() => _KartuTindakanState();
}

class _KartuTindakanState extends ConsumerState<_KartuTindakan> {
  bool _memuat = false;

  void _berhasil(String pesan) {
    ref.invalidate(akunProvider(widget.akun.id));
    tampilkanPesanSingkat(context, pesan);
  }

  Future<void> _resetSandi() async {
    final akun = widget.akun;
    final tersimpan = await bukaResetSandi(context, akun);
    if (!tersimpan || !mounted) return;
    _berhasil('Kata sandi ${akun.namaPengguna} direset.');
  }

  Future<void> _ubahKapal() async {
    final akun = widget.akun;
    final tersimpan = await bukaUbahKapal(context, akun);
    if (!tersimpan || !mounted) return;
    _berhasil('Tautan kapal ${akun.namaPengguna} diubah.');
  }

  Future<void> _nonaktifkan() async {
    final akun = widget.akun;
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Nonaktifkan ${akun.namaPengguna}?',
      isi: 'Akun tidak dapat login.',
      labelSetuju: 'Nonaktifkan',
      labelBatal: 'Batal',
      bahaya: true,
    );
    if (!setuju || !mounted) return;
    await _ubahAktif(false, 'Akun ${akun.namaPengguna} dinonaktifkan.');
  }

  Future<void> _ubahAktif(bool aktif, String pesanBerhasil) async {
    setState(() => _memuat = true);
    try {
      final layanan = ref.read(layananAkunProvider);
      await kirim(() => layanan.ubahAktif(widget.akun.id, aktif: aktif));
      if (mounted) _berhasil(pesanBerhasil);
    } on GalatLayanan catch (galat) {
      if (mounted) tampilkanPesanSingkat(context, galat.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final akun = widget.akun;
    final terkunci = akun.status == StatusAkun.terkunci;

    return _KartuBagian(
      judul: 'Tindakan',
      child: Wrap(
        spacing: Jarak.md,
        runSpacing: Jarak.md,
        children: [
          if (akun.status == StatusAkun.nonaktif)
            Tombol(
              label: 'Aktifkan akun',
              gaya: GayaTombol.kedua,
              ukuran: UkuranTombol.sedang,
              memuat: _memuat,
              onTekan: () =>
                  _ubahAktif(true, 'Akun ${akun.namaPengguna} diaktifkan.'),
            )
          else ...[
            Tombol(
              label: terkunci ? 'Buka kunci & reset sandi' : 'Reset kata sandi',
              gaya: terkunci ? GayaTombol.utama : GayaTombol.kedua,
              ukuran: UkuranTombol.sedang,
              ikon: Ikon.key,
              onTekan: _memuat ? null : _resetSandi,
            ),
            if (akun.peran == Peran.nelayan)
              Tombol(
                label: 'Ubah tautan kapal',
                gaya: GayaTombol.kedua,
                ukuran: UkuranTombol.sedang,
                ikon: Ikon.directionsBoat,
                onTekan: _memuat ? null : _ubahKapal,
              ),
            Tombol(
              label: 'Nonaktifkan akun',
              gaya: GayaTombol.bahaya,
              ukuran: UkuranTombol.sedang,
              ikon: Ikon.block,
              memuat: _memuat,
              onTekan: _nonaktifkan,
            ),
          ],
        ],
      ),
    );
  }
}

class _KartuBagian extends StatelessWidget {
  const _KartuBagian({required this.judul, required this.child});

  final String judul;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Kartu(
      jarakDalam: const EdgeInsets.all(Jarak.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          Text(judul, style: Huruf.titleMd),
          child,
        ],
      ),
    );
  }
}
