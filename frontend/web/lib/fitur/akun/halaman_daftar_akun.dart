import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/alamat.dart';
import '../../app/kerangka_web.dart';
import '../../data/akun.dart';
import 'tampilan_akun.dart';

/// Daftar akun dengan pencarian nama pengguna (ADM-03).
class HalamanDaftarAkun extends ConsumerStatefulWidget {
  const HalamanDaftarAkun({super.key});

  @override
  ConsumerState<HalamanDaftarAkun> createState() => _HalamanDaftarAkunState();
}

class _HalamanDaftarAkunState extends ConsumerState<HalamanDaftarAkun> {
  static const _halamanPertama = (kursor: null, mulai: 1);

  final _isianCari = TextEditingController();
  Timer? _tundaCari;
  String _cari = '';

  /// Halaman yang sudah dilewati, supaya bisa kembali. Kontrak hanya memberi
  /// kursor ke halaman berikutnya.
  List<({String? kursor, int mulai})> _halaman = const [_halamanPertama];

  @override
  void dispose() {
    _tundaCari?.cancel();
    _isianCari.dispose();
    super.dispose();
  }

  /// Menunggu pengguna selesai mengetik supaya server tidak dipanggil di
  /// setiap huruf.
  void _saatMengetik(String teks) {
    _tundaCari?.cancel();
    _tundaCari = Timer(
      const Duration(milliseconds: 300),
      () => _mulaiCari(teks),
    );
  }

  void _mulaiCari(String teks) {
    _tundaCari?.cancel();
    final cari = teks.trim();
    if (cari == _cari) return;
    setState(() {
      _cari = cari;
      _halaman = const [_halamanPertama];
    });
  }

  void _berikutnya(HalamanAkun isi) {
    setState(() {
      _halaman = [
        ..._halaman,
        (
          kursor: isi.kursorBerikutnya,
          mulai: _halaman.last.mulai + isi.akun.length,
        ),
      ];
    });
  }

  void _sebelumnya() {
    setState(() => _halaman = _halaman.sublist(0, _halaman.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final (:kursor, :mulai) = _halaman.last;
    final sumber = daftarAkunProvider((cari: _cari, kursor: kursor));
    final hasil = ref.watch(sumber);
    final isi = hasil.value;

    return IsiHalaman(
      children: [
        Row(
          spacing: Jarak.lg,
          children: [
            const Expanded(child: Text('Akun', style: Huruf.headlineLg)),
            Tombol(
              label: 'Buat akun',
              ukuran: UkuranTombol.sedang,
              ikon: Ikon.add,
              onTekan: () => context.go(ruteBuatAkun),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: IsianTeks(
              label: 'Cari',
              petunjuk: 'Cari nama pengguna',
              ikonKanan: Ikon.search,
              controller: _isianCari,
              onBerubah: _saatMengetik,
              onSelesai: _mulaiCari,
            ),
          ),
        ),
        if (isi != null) ...[
          _TabelAkun(isi.akun, sedangMencari: _cari.isNotEmpty),
          _Paginasi(
            mulai: mulai,
            jumlah: isi.akun.length,
            onSebelumnya: _halaman.length > 1 ? _sebelumnya : null,
            onBerikutnya: isi.kursorBerikutnya == null
                ? null
                : () => _berikutnya(isi),
          ),
        ] else if (hasil.isLoading)
          const KeadaanMemuat(jumlah: 6, tinggi: 48)
        else
          KeadaanGalat(
            isi: pesanGalat(hasil.error),
            onCobaLagi: () => ref.invalidate(sumber),
          ),
      ],
    );
  }
}

class _TabelAkun extends StatelessWidget {
  const _TabelAkun(this.akun, {required this.sedangMencari});

  final List<Akun> akun;
  final bool sedangMencari;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Warna.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sudut.md),
        side: const BorderSide(color: Warna.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _KepalaTabel(),
          if (akun.isEmpty)
            KeadaanKosong(
              judul: sedangMencari
                  ? 'Tidak ada akun yang cocok.'
                  : 'Belum ada akun.',
              isi: sedangMencari
                  ? 'Periksa ejaan nama pengguna.'
                  : 'Buat akun dengan tombol + Buat akun.',
            ),
          for (final satu in akun) _BarisAkun(satu),
        ],
      ),
    );
  }
}

class _KepalaTabel extends StatelessWidget {
  const _KepalaTabel();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      color: Warna.surfaceContainerLow,
      child: _SusunanKolom([
        for (final judul in const [
          'Nama pengguna / nama lengkap',
          'Peran',
          'Kapal',
          'Status',
          'Aksi',
        ])
          Text(
            judul,
            style: Huruf.labelSm.copyWith(color: Warna.onSurfaceVariant),
          ),
      ]),
    );
  }
}

class _BarisAkun extends StatelessWidget {
  const _BarisAkun(this.akun);

  final Akun akun;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          hoverColor: Warna.surfaceContainerHigh,
          onTap: () => context.go(ruteDetailAkun(akun.id)),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Warna.outlineVariant)),
            ),
            child: _SusunanKolom([
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(akun.namaPengguna, style: Huruf.bodyMd),
                  Text(
                    akun.namaLengkap,
                    style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
                  ),
                ],
              ),
              Text(akun.peran.label, style: Huruf.bodyMd),
              Text(akun.kapal?.nama ?? '–', style: Huruf.bodyMd),
              ChipStatusAkun(
                akun.status,
                tulisan: akun.status == StatusAkun.terkunci
                    ? tulisTerkunci(akun)
                    : null,
              ),
              Text(
                'Lihat ›',
                style: Huruf.labelLg.copyWith(color: Warna.primary),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Lima kolom sama lebar, dipakai kepala dan baris tabel supaya sejajar.
class _SusunanKolom extends StatelessWidget {
  const _SusunanKolom(this.isi);

  final List<Widget> isi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Jarak.lg,
        vertical: Jarak.sm,
      ),
      child: Row(
        spacing: Jarak.lg,
        children: [
          for (final kolom in isi)
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                heightFactor: 1,
                child: kolom,
              ),
            ),
        ],
      ),
    );
  }
}

class _Paginasi extends StatelessWidget {
  const _Paginasi({
    required this.mulai,
    required this.jumlah,
    required this.onSebelumnya,
    required this.onBerikutnya,
  });

  final int mulai;
  final int jumlah;
  final VoidCallback? onSebelumnya;
  final VoidCallback? onBerikutnya;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: Jarak.sm,
      children: [
        Expanded(
          child: Text(
            jumlah == 0
                ? 'Menampilkan 0 akun'
                : 'Menampilkan $mulai–${mulai + jumlah - 1}',
            style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
          ),
        ),
        Tombol(
          label: 'Sebelumnya',
          gaya: GayaTombol.kedua,
          ukuran: UkuranTombol.sedang,
          onTekan: onSebelumnya,
        ),
        Tombol(
          label: 'Berikutnya',
          gaya: GayaTombol.kedua,
          ukuran: UkuranTombol.sedang,
          onTekan: onBerikutnya,
        ),
      ],
    );
  }
}
