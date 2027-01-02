import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/pengirim_antrean.dart';
import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../../data/sesi.dart';
import '../../data/tabel_antrean_sinkron.dart';
import '../catatan/catatan.dart' show bacaGalat;
import '../catatan/kerangka_catatan.dart';
import '../nelayan/halaman_nelayan.dart';

/// Status Sinkronisasi (NEL-16).
class HalamanStatusSinkronisasi extends ConsumerWidget {
  const HalamanStatusSinkronisasi({
    super.key,
    required this.onPilihTab,
    required this.onUbah,
  });

  final ValueChanged<int> onPilihTab;

  /// Aksi saat baris "Perlu diperbaiki" ditekan. Bila hasilnya `null`, baris
  /// itu tidak bisa ditekan.
  final VoidCallback? Function(ItemAntreanSinkron item) onUbah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keadaan = ref.watch(pengirimAntreanProvider);
    final hasil = ref.watch(isiSinkronProvider);
    // Bukan `hasil.value`, karena bisa masih memuat data akun sebelumnya.
    final isi = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final terakhir = keadaan.terakhirSinkron;
    final bolehKirim = keadaan.serverTerjangkau != false && !keadaan.perluLogin;

    return HalamanNelayan(
      judul: 'Sinkron',
      tabAktif: 4,
      onPilihTab: onPilihTab,
      isi: ListView(
        padding: const EdgeInsets.all(Jarak.tepiLayar),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Jarak.lg,
            children: [
              KartuDaftar(
                baris: [
                  BarisDaftar(
                    ikon: Ikon.sync,
                    judul: terakhir == null
                        ? 'Belum pernah sinkron'
                        : 'Sinkron terakhir: '
                              '${formatTanggalJam(terakhir.toLocal())}',
                    keterangan: 'Data terkirim otomatis saat tersambung',
                  ),
                ],
              ),
              ?_banner(ref, keadaan, isi),
              if (isi == null)
                KeadaanBelumDimuat(
                  hasil,
                  onCobaLagi: () => ref.invalidate(isiSinkronProvider),
                )
              else
                ..._daftar(
                  context,
                  ref,
                  ref.read(databaseLokalProvider),
                  ref.read(sesiProvider),
                  isi,
                ),
              Tombol(
                label: 'Sinkron sekarang',
                memuat: keadaan.mengirim,
                onTekan: bolehKirim
                    ? () => ref
                          .read(pengirimAntreanProvider.notifier)
                          .sinkronkan(ulangTurunan: true)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Satu pesan keadaan, dari yang paling perlu ditangani pengguna.
  Widget? _banner(WidgetRef ref, KeadaanPengirim keadaan, IsiSinkron? isi) {
    if (keadaan.perluLogin) {
      return BannerPesan(
        'Sesi habis. Login lagi untuk mengirim data. '
        'Data tetap tersimpan di HP.',
        nada: NadaBanner.peringatan,
        aksi: 'Login lagi',
        onAksi: () => ref.read(sesiProvider.notifier).keluar(),
      );
    }
    if (keadaan.serverTerjangkau == false) {
      return const BannerPesan('Tidak ada sinyal', ikon: Ikon.cloudOff);
    }
    if (keadaan.mengirim) {
      return const BannerPesan('Sedang mengirim data', ikon: Ikon.sync);
    }
    if (isi == null) return null;
    if (keadaan.kirimanGagal && isi.belumTerkirim.isNotEmpty) {
      return const BannerPesan(
        'Server belum dapat menerima data. Data tetap tersimpan di HP dan '
        'dikirim lagi otomatis.',
        nada: NadaBanner.galat,
        ikon: Ikon.syncProblem,
      );
    }
    if (isi.belumTerkirim.isEmpty && isi.perluDiperbaiki.isEmpty) {
      return const BannerPesan(
        'Semua data sudah terkirim.',
        nada: NadaBanner.sukses,
        ikon: Ikon.cloudDone,
      );
    }
    return null;
  }

  List<Widget> _daftar(
    BuildContext context,
    WidgetRef ref,
    DatabaseLokal db,
    Sesi? sesi,
    IsiSinkron isi,
  ) => [
    if (isi.belumTerkirim.isNotEmpty) ...[
      _judul('Data menunggu'),
      KartuDaftar(
        baris: [
          for (final MapEntry(key: jenis, value: jumlah)
              in isi.belumTerkirim.entries)
            BarisDaftar(judul: _namaJenis(jenis), nilai: '$jumlah'),
        ],
      ),
    ],
    if (isi.perluDiperbaiki.isNotEmpty) ...[
      _judul('Perlu diperbaiki'),
      KartuDaftar(
        baris: [
          for (final item in isi.perluDiperbaiki)
            _barisDitolak(
              context,
              ref,
              db,
              sesi,
              item,
              bisaDibuang: isi.bisaDibuang.contains(item.idOperasi),
            ),
        ],
      ),
    ],
  ];

  /// "Hapus" dan pelayaran tidak punya layar ubah, jadi diberi tombol.
  /// Data dari pelayaran yang sudah ditutup hanya bisa dibuang.
  Widget _barisDitolak(
    BuildContext context,
    WidgetRef ref,
    DatabaseLokal db,
    Sesi? sesi,
    ItemAntreanSinkron item, {
    required bool bisaDibuang,
  }) {
    final id = item.idOperasi;
    String? label;
    VoidCallback? aksi;
    if (item.operasi == OperasiSinkron.hapus) {
      label = 'Batalkan hapus';
      aksi = () => _jalankan(context, () async {
        if (sesi != null) await db.batalkanHapus(id, sesi: sesi);
      });
    } else if (item.entitas == EntitasSinkron.pelayaran) {
      label = 'Kirim ulang';
      aksi = () => _jalankan(context, () async {
        if (sesi != null) await db.kirimUlangPelayaran(id, sesi: sesi);
      });
    } else if (bisaDibuang) {
      label = 'Buang data ini';
      aksi = () =>
          _jalankan(context, () => _buang(context, ref, db, sesi, item));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        BarisDaftar(
          ikon: Ikon.error,
          judul: _namaJenis(item.entitas),
          keterangan: item.pesanPenolakan ?? 'Data ditolak server.',
          onTekan: bisaDibuang ? null : onUbah(item),
        ),
        if (label != null)
          Tombol(
            label: label,
            gaya: GayaTombol.teks,
            ukuran: UkuranTombol.sedang,
            onTekan: aksi,
          ),
      ],
    );
  }

  Future<void> _buang(
    BuildContext context,
    WidgetRef ref,
    DatabaseLokal db,
    Sesi? sesi,
    ItemAntreanSinkron item,
  ) async {
    final idPenggunaAwal = ref.read(sesiProvider)?.idPengguna;
    if (idPenggunaAwal == null) return;
    final setuju = await tanyaKonfirmasi(
      context,
      judul: 'Buang data ini?',
      isi:
          '${_sebutData(item)} akan dihapus dari HP dan tidak dikirim ke '
          'server. Tindakan ini tidak bisa dibatalkan.',
      labelSetuju: 'Buang',
      bahaya: true,
    );
    if (!setuju || !context.mounted) return;
    if (sesi == null || ref.read(sesiProvider)?.idPengguna != idPenggunaAwal) {
      return;
    }
    await db.buangDataDitolak(item.idOperasi, sesi: sesi);
  }

  /// Contoh: `Tangkapan (21 Des 2026, 400 kg)`.
  String _sebutData(ItemAntreanSinkron item) {
    Map<String, dynamic> data = const {};
    if (item.data case final teks?) {
      try {
        final isi = jsonDecode(teks);
        if (isi is Map<String, dynamic>) data = isi;
      } on FormatException {
        // Abaikan JSON rusak agar dialog konfirmasi tetap aman ditampilkan.
      }
    }
    final tanggal = switch (data['tanggal'] ?? data['tgl_tiba']) {
      final String t => DateTime.tryParse(t),
      _ => null,
    };
    final estimasi = switch (data['estimasi_baru']) {
      final String e => DateTime.tryParse(e)?.toLocal(),
      _ => null,
    };
    final rincian = [
      if (data['nama_item'] ?? data['lokasi'] case final String nama) nama,
      if (tanggal != null)
        formatTanggal(tanggal)
      else if (estimasi != null)
        formatTanggal(estimasi),
      if (data['berat_x100'] ?? data['jumlah_x100'] case final int berat)
        '${formatAngka(berat, desimal: 2)} kg',
      if (data['kuantitas_x100'] case final int kuantitas)
        'jumlah ${formatAngka(kuantitas, desimal: 2)}',
      if (data['jumlah'] ?? data['biaya'] case final int rupiah)
        formatRupiah(rupiah),
    ];
    // Penjualan di persinggahan ikut dibuang bersama persinggahannya.
    final turunan = item.entitas == EntitasSinkron.persinggahan
        ? ' beserta penjualannya'
        : '';
    final detail = rincian.isEmpty ? '' : ' (${rincian.join(', ')})';
    return '${_namaJenis(item.entitas)}$detail$turunan';
  }

  /// Penolakan ditampilkan sebagai pesan singkat.
  Future<void> _jalankan(
    BuildContext context,
    Future<void> Function() aksi,
  ) async {
    try {
      await aksi();
    } catch (galat) {
      if (context.mounted) tampilkanPesanSingkat(context, bacaGalat(galat));
    }
  }

  Widget _judul(String teks) =>
      Semantics(header: true, child: Text(teks, style: Huruf.titleMd));

  /// `jenis_ikan` menjadi `Jenis ikan`.
  String _namaJenis(EntitasSinkron jenis) {
    final nama = jenis.nilai.replaceAll('_', ' ');
    return nama[0].toUpperCase() + nama.substring(1);
  }
}
