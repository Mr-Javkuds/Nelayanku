import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../../data/database_lokal.dart';
import '../../data/database_provider.dart';
import '../../data/layanan_checklist_lokal.dart';
import '../../data/tabel_pelayaran.dart';
import '../catatan/kerangka_catatan.dart';
import 'dialog_batalkan_pelayaran.dart';
import 'dialog_mulai_berlayar.dart';
import 'halaman_pelayaran.dart' show bacaStatus;

// `retry` dimatikan di kedua penyedia supaya galat langsung tampil.

/// Satu pelayaran milik kapal di sesi. `null` bila tidak ada atau milik kapal
/// lain.
final _pelayaranProvider = StreamProvider.autoDispose
    .family<PelayaranDanRiwayat?, String>((ref, idLokal) {
      final idKapal = ref.watch(sesiProvider.select((s) => s?.idKapal));
      if (idKapal == null) return const Stream.empty();
      return ref
          .watch(databaseLokalProvider)
          .pantauPelayaran(idLokal: idLokal, idKapal: idKapal);
    }, retry: (_, _) => null);

/// Item checklist satu pelayaran.
final _checklistProvider = StreamProvider.autoDispose
    .family<List<DataChecklist>, String>((ref, idLokal) {
      final idKapal = ref.watch(sesiProvider.select((s) => s?.idKapal));
      if (idKapal == null) return const Stream.empty();
      final db = ref.watch(databaseLokalProvider);
      return LayananChecklistLokal(db, idKapal).pantau(idLokal);
    }, retry: (_, _) => null);

/// Detail pelayaran dan tombol ubah status (NEL-05).
class HalamanDetailPelayaran extends ConsumerWidget {
  const HalamanDetailPelayaran({
    super.key,
    required this.idLokal,
    required this.onKembali,
    required this.onBukaChecklist,
    this.onPerbaruiEstimasi,
    this.onTutup,
  });

  /// `id_lokal` pelayaran, karena pelayaran baru belum punya id server.
  final String idLokal;
  final VoidCallback onKembali;

  /// Membuka layar checklist kesiapan (NEL-08).
  final VoidCallback onBukaChecklist;

  /// Bila kosong, tombolnya mati dan bertuliskan "Belum tersedia". Begitu juga
  /// [onTutup].
  final VoidCallback? onPerbaruiEstimasi;
  final VoidCallback? onTutup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(_pelayaranProvider(idLokal));
    // Bukan `hasil.value`, yang masih memuat data akun lama saat akun berganti.
    final pelayaran = switch (hasil) {
      AsyncData(:final value) => value?.pelayaran,
      _ => null,
    };

    return Scaffold(
      appBar: BarAtas(
        judul: pelayaran == null
            ? 'Detail pelayaran'
            : pelayaran.kode ?? 'Pelayaran baru (belum sinkron)',
        onKembali: onKembali,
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
                onCobaLagi: () => ref.invalidate(_pelayaranProvider(idLokal)),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Jarak.lg,
                children: [
                  _Ringkasan(pelayaran),
                  ..._aksi(context, bacaStatus(pelayaran)),
                  _TabDetail(idLokal),
                ],
              ),
      ),
    );
  }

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
      _tombolLuar('Perbarui estimasi', onPerbaruiEstimasi, GayaTombol.kedua),
      _tombolLuar('Tutup pelayaran', onTutup, GayaTombol.utama),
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

/// Status dan informasi pelayaran.
class _Ringkasan extends StatelessWidget {
  const _Ringkasan(this.pelayaran);

  final DataPelayaran pelayaran;

  @override
  Widget build(BuildContext context) {
    final rencana = DateTime.parse(pelayaran.tglRencanaBerangkat);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        Wrap(
          spacing: Jarak.sm,
          runSpacing: Jarak.xs,
          children: [
            // Nama nilai TandaStatus sama dengan StatusPelayaran.
            ChipStatus(TandaStatus.values.byName(bacaStatus(pelayaran).name)),
            if (pelayaran.denganPengecualian)
              const ChipLabel(
                'dengan pengecualian',
                nada: NadaLabel.peringatan,
              ),
          ],
        ),
        KartuRekap(
          judul: 'Informasi pelayaran',
          baris: [
            (label: 'Rencana berangkat', nilai: formatTanggal(rencana)),
            (label: 'Waktu berangkat', nilai: _waktu(pelayaran.waktuBerangkat)),
            (label: 'Estimasi pulang', nilai: _waktu(pelayaran.estimasiPulang)),
            (
              label: 'Waktu pulang aktual',
              nilai: _waktu(pelayaran.waktuPulangAktual),
            ),
            (label: 'Catatan', nilai: pelayaran.catatan ?? '–'),
          ],
        ),
      ],
    );
  }

  static String _waktu(DateTime? waktu) =>
      waktu == null ? '–' : formatTanggalJam(waktu.toLocal());
}

/// Enam tab detail. Baru tab Checklist yang ada isinya.
class _TabDetail extends StatefulWidget {
  const _TabDetail(this.idLokal);

  final String idLokal;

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
        if (_aktif == 0)
          _DaftarChecklist(widget.idLokal)
        else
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
    final hasil = ref.watch(_checklistProvider(idLokal));
    if (hasil is! AsyncData<List<DataChecklist>>) {
      return KeadaanBelumDimuat(
        hasil,
        onCobaLagi: () => ref.invalidate(_checklistProvider(idLokal)),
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
