import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../../data/database_lokal.dart';
import '../../data/tabel_pelayaran.dart';
import '../catatan/kerangka_catatan.dart';
import '../checklist/checklist.dart';
import '../persinggahan/persinggahan.dart';
import 'dialog_batalkan_pelayaran.dart';
import 'dialog_mulai_berlayar.dart';
import 'halaman_pelayaran.dart' show bacaStatus;
import 'hasil_pelayaran.dart';

/// Detail pelayaran dan tombol ubah status (NEL-05).
class HalamanDetailPelayaran extends ConsumerWidget {
  const HalamanDetailPelayaran({
    super.key,
    required this.idLokal,
    required this.onKembali,
    required this.onBukaChecklist,
    required this.onBukaHasil,
    this.onBukaPersinggahan,
    this.onPerbaruiEstimasi,
    this.onTutup,
  });

  /// `id_lokal` pelayaran, karena pelayaran baru belum punya id server.
  final String idLokal;
  final VoidCallback onKembali;

  /// Membuka layar checklist kesiapan (NEL-08).
  final VoidCallback onBukaChecklist;

  /// Membuka layar tangkapan dan penjualan (NEL-11).
  final VoidCallback onBukaHasil;

  /// Membuka layar persinggahan (NEL-13).
  final VoidCallback? onBukaPersinggahan;

  /// Bila kosong, tombolnya mati dan bertuliskan "Belum tersedia". Begitu juga
  /// [onTutup].
  final VoidCallback? onPerbaruiEstimasi;
  final VoidCallback? onTutup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(pelayaranChecklistProvider(idLokal));
    // Bukan `hasil.value`, yang masih memuat data akun lama saat akun berganti.
    final pelayaran = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };

    return Scaffold(
      appBar: BarAtas(
        judul: pelayaran == null
            ? 'Detail pelayaran'
            : pelayaran.kode ?? 'Pelayaran baru (belum sinkron)',
        onKembali: onKembali,
        kanan: const [LencanaAntrean()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        child: pelayaran == null
            // Bila datanya `null`, tulisannya "Data tidak ditemukan."
            ? KeadaanBelumDimuat(
                hasil,
                onCobaLagi: () =>
                    ref.invalidate(pelayaranChecklistProvider(idLokal)),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Jarak.lg,
                children: [
                  ..._ringkasan(pelayaran),
                  ..._aksi(context, bacaStatus(pelayaran)),
                  _TabDetail(
                    idLokal,
                    onBukaChecklist: onBukaChecklist,
                    onBukaPersinggahan: onBukaPersinggahan,
                    onBukaHasil:
                        bacaStatus(pelayaran) == StatusPelayaran.berlayar
                        ? onBukaHasil
                        : null,
                  ),
                ],
              ),
      ),
    );
  }

  /// Status dan informasi pelayaran.
  List<Widget> _ringkasan(DataPelayaran pelayaran) => [
    Wrap(
      spacing: Jarak.sm,
      runSpacing: Jarak.xs,
      children: [
        // Nama nilai TandaStatus sama dengan StatusPelayaran.
        ChipStatus(TandaStatus.values.byName(bacaStatus(pelayaran).name)),
        if (pelayaran.denganPengecualian)
          const ChipLabel('dengan pengecualian', nada: NadaLabel.peringatan),
      ],
    ),
    KartuRekap(
      judul: 'Informasi pelayaran',
      baris: [
        (
          label: 'Rencana berangkat',
          nilai: formatTanggal(DateTime.parse(pelayaran.tglRencanaBerangkat)),
        ),
        (label: 'Waktu berangkat', nilai: _waktu(pelayaran.waktuBerangkat)),
        (label: 'Estimasi pulang', nilai: _waktu(pelayaran.estimasiPulang)),
        (
          label: 'Waktu pulang aktual',
          nilai: _waktu(pelayaran.waktuPulangAktual),
        ),
        (label: 'Catatan', nilai: pelayaran.catatan ?? '–'),
      ],
    ),
  ];

  static String _waktu(DateTime? waktu) =>
      waktu == null ? '–' : formatTanggalJam(waktu.toLocal());

  /// Tombol sesuai status, atau pesan hanya-baca bila sudah ditutup.
  List<Widget> _aksi(
    BuildContext context,
    StatusPelayaran status,
  ) => switch (status) {
    StatusPelayaran.persiapan => [
      Tombol(label: 'Mulai berlayar', onTekan: () => _mulaiBerlayar(context)),
      Tombol(
        label: 'Batalkan',
        gaya: GayaTombol.teks,
        onTekan: () => showDialog<void>(
          context: context,
          builder: (context) => DialogBatalkanPelayaran(idLokal: idLokal),
        ),
      ),
    ],
    StatusPelayaran.berlayar => [
      if (hurufBesar(context)) ...[
        _tombolLuar('Perbarui estimasi', onPerbaruiEstimasi, GayaTombol.kedua),
        _tombolLuar('Tutup pelayaran', onTutup, GayaTombol.utama),
      ] else
        Row(
          spacing: Jarak.md,
          children: [
            Expanded(
              child: _tombolLuar(
                'Perbarui estimasi',
                onPerbaruiEstimasi,
                GayaTombol.kedua,
              ),
            ),
            Expanded(
              child: _tombolLuar('Tutup pelayaran', onTutup, GayaTombol.utama),
            ),
          ],
        ),
    ],
    StatusPelayaran.selesai || StatusPelayaran.dibatalkan => [
      BannerPesan('Pelayaran sudah ${status.teks} dan hanya dapat dibaca.'),
    ],
  };

  /// Tombol yang aksinya dikirim dari luar layar ini.
  Widget _tombolLuar(String label, VoidCallback? aksi, GayaTombol gaya) =>
      Tombol(
        label: aksi == null ? '$label\nBelum tersedia' : label,
        gaya: gaya,
        onTekan: aksi,
      );

  Future<void> _mulaiBerlayar(BuildContext context) async {
    // Berisi penolakan hanya bila checklist belum siap (D04).
    final ditolak = await showDialog<Penolakan>(
      context: context,
      builder: (context) => DialogMulaiBerlayar(idLokal: idLokal),
    );
    if (ditolak == null || !context.mounted) return;
    final buka = await tanyaKonfirmasi(
      context,
      judul: 'Belum bisa berlayar',
      isi: ditolak.pesan,
      labelSetuju: 'Buka checklist',
    );
    if (buka) onBukaChecklist();
  }
}

/// Enam tab detail. Checklist, Persinggahan, serta Tangkapan & Penjualan
/// sudah ada isinya.
class _TabDetail extends StatefulWidget {
  const _TabDetail(
    this.idLokal, {
    required this.onBukaChecklist,
    required this.onBukaPersinggahan,
    required this.onBukaHasil,
  });

  final String idLokal;
  final VoidCallback onBukaChecklist;
  final VoidCallback? onBukaPersinggahan;

  /// Kosong bila tidak sedang Berlayar.
  final VoidCallback? onBukaHasil;

  @override
  State<_TabDetail> createState() => _TabDetailState();
}

class _TabDetailState extends State<_TabDetail> {
  static const _label = [
    'Checklist',
    'Persinggahan',
    'Tangkapan & Penjualan',
    'Biaya',
    'Perawatan',
    'Riwayat estimasi',
  ];

  int _aktif = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        TabKapsul(
          label: _label,
          aktif: _aktif,
          onPilih: (urutan) => setState(() => _aktif = urutan),
        ),
        if (_aktif == 0) ...[
          _DaftarChecklist(widget.idLokal),
          Tombol(
            label: 'Buka checklist',
            gaya: GayaTombol.kedua,
            onTekan: widget.onBukaChecklist,
          ),
        ] else if (_aktif == 1) ...[
          DaftarPersinggahan(widget.idLokal),
          if (widget.onBukaPersinggahan != null)
            Tombol(
              label: 'Buka persinggahan',
              gaya: GayaTombol.kedua,
              onTekan: widget.onBukaPersinggahan,
            ),
        ] else if (_aktif == 2) ...[
          DaftarHasil(widget.idLokal),
          if (widget.onBukaHasil != null)
            Tombol(
              label: 'Catat tangkapan & penjualan',
              gaya: GayaTombol.kedua,
              onTekan: widget.onBukaHasil,
            ),
        ] else
          const KeadaanKosong(judul: 'Belum tersedia'),
      ],
    );
  }
}

/// Daftar checklist, hanya baca.
class _DaftarChecklist extends ConsumerWidget {
  const _DaftarChecklist(this.idLokal);

  final String idLokal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(itemChecklistProvider(idLokal));
    if (hasil is! AsyncData<List<DataChecklist>>) {
      return KeadaanBelumDimuat(
        hasil,
        onCobaLagi: () => ref.invalidate(itemChecklistProvider(idLokal)),
      );
    }
    if (hasil.value.isEmpty) {
      return const KeadaanKosong(judul: 'Belum ada checklist');
    }
    final tandaDiBawah = hurufBesar(context);
    return KartuDaftar(
      baris: [
        for (final item in hasil.value)
          BarisDaftar(
            judul: item.namaItem,
            keterangan: [
              item.kategori,
              ?item.alasanPengecualian,
              if (tandaDiBawah) item.status,
            ].join('\n'),
            kanan: tandaDiBawah
                ? null
                : ChipLabel(
                    item.status,
                    nada: switch (item.status) {
                      NilaiStatusChecklist.siap => NadaLabel.sukses,
                      NilaiStatusChecklist.belumSiap => NadaLabel.peringatan,
                      _ => NadaLabel.netral,
                    },
                  ),
          ),
      ],
    );
  }
}
