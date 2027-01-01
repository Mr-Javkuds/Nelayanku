import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/koneksi_provider.dart'
    show adaKoneksiProvider, statusKoneksiProvider;
import '../../app/sesi_provider.dart';
import '../catatan/kerangka_catatan.dart';
import '../laba_rugi/rekap_keuangan.dart';
import '../pantauan/kartu_kabar.dart';
import '../pantauan/kartu_pelayaran.dart';
import '../pantauan/menu_pengelola.dart';
import '../pantauan/pantauan.dart';
import '../pantauan/pilih_kapal.dart';
import 'beranda_pengelola.dart';

/// Ringkasan pelayaran aktif di kapal yang dipantau Pengelola (PGL-02).
class HalamanBerandaPengelola extends ConsumerStatefulWidget {
  const HalamanBerandaPengelola({
    super.key,
    this.notifikasiDitolak = false,
    required this.onPilihTab,
    required this.onIsiProfilKapal,
    required this.onBukaPelayaran,
    required this.onPerbaruiEstimasi,
    required this.onBukaKeterlambatan,
    required this.onBukaAkun,
    required this.onBukaTentang,
  });

  static const _tabBeranda = 0;

  /// Pengguna menolak izin notifikasi di HP.
  final bool notifikasiDitolak;
  final ValueChanged<int> onPilihTab;
  final VoidCallback onIsiProfilKapal;

  /// Dipanggil dengan id pelayaran.
  final ValueChanged<String> onBukaPelayaran;

  /// Dipanggil dengan id pelayaran.
  final ValueChanged<String> onPerbaruiEstimasi;

  /// Dipanggil dengan id kasus keterlambatan (PGL-08).
  final ValueChanged<String> onBukaKeterlambatan;
  final VoidCallback onBukaAkun;
  final VoidCallback onBukaTentang;

  @override
  ConsumerState<HalamanBerandaPengelola> createState() =>
      _HalamanBerandaPengelolaState();
}

class _HalamanBerandaPengelolaState
    extends ConsumerState<HalamanBerandaPengelola>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(statusKoneksiProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftar = ref.watch(daftarKapalProvider);
    // Hanya AsyncData selesai muat, agar data akun lama tidak tampil.
    final semua = switch (daftar) {
      AsyncData(:final value) when !daftar.isLoading => value,
      _ => null,
    };
    final kapal = kapalTerpilih(
      semua ?? const [],
      ref.watch(idKapalPilihanProvider),
    );
    final belumAdaKapal = semua != null && kapal == null;
    final beranda = kapal == null
        ? null
        : ref.watch(berandaPengelolaProvider(kapal.id));
    final AsyncValue<Object?> hasil = beranda ?? daftar;
    final isi = switch (beranda) {
      AsyncData(:final value) when !beranda.isLoading => value,
      _ => null,
    };

    final sekarang = ref.watch(sekarangProvider)();
    final terhubung = ref.watch(adaKoneksiProvider);
    final nama = ref.watch(
      sesiProvider.select(
        (sesi) => sesi?.peran == Peran.pengelola ? sesi!.namaLengkap : null,
      ),
    );

    return Scaffold(
      appBar: BarPilihKapal(
        judul: kapal?.profil.namaKapal ?? 'Beranda',
        kanan: [
          IconButton(
            tooltip: 'Menu',
            onPressed: () => _bukaMenu(context),
            constraints: const BoxConstraints(
              minWidth: Sentuh.minimal,
              minHeight: Sentuh.minimal,
            ),
            icon: const Icon(Ikon.moreVert),
          ),
        ],
      ),
      bottomNavigationBar: MenuPengelola(
        aktif: HalamanBerandaPengelola._tabBeranda,
        onPilih: widget.onPilihTab,
      ),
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
            Semantics(
              header: true,
              child: Text(
                [
                  tulisSapaan(sekarang, nama),
                  if (belumAdaKapal)
                    'lengkapi profil kapal'
                  else if (isi != null)
                    tulisRingkasan(
                      isi,
                      sekarang: sekarang,
                      terhubung: terhubung,
                    ),
                ].join(' · '),
                style: Huruf.titleMd,
              ),
            ),
            if (isi?.kasus case final kasus?)
              BannerPesan(
                'Terlambat ${kasus.hariTerlambat} hari dari estimasi '
                '(${formatTanggal(kasus.estimasiAcuan.toLocal())}).',
                nada: NadaBanner.peringatan,
                aksi: 'Lihat detail',
                onAksi: () => widget.onBukaKeterlambatan(kasus.id),
              ),
            if (isi != null && kapalLainTerlambat(isi) > 0)
              BannerPesan(
                '${kapalLainTerlambat(isi)} kapal lain terlambat',
                nada: NadaBanner.peringatan,
                aksi: 'Lihat',
                onAksi: () => widget.onPilihTab(MenuPengelola.tabTerlambat),
              ),
            if (!terhubung)
              BannerPesan(
                'Tidak ada koneksi. Menampilkan data terakhir yang tersimpan.',
                aksi: 'Coba lagi',
                onAksi: () => ref.invalidate(statusKoneksiProvider),
              ),
            if (widget.notifikasiDitolak)
              const BannerPesan(
                'Aktifkan notifikasi untuk menerima kabar keterlambatan.',
              ),
            // Wajib tampil di semua keadaan (D05).
            const BannerBatasFungsi(),
            if (belumAdaKapal)
              KeadaanKosong(
                judul: 'Isi profil kapal untuk mulai',
                isi: 'Belum ada kapal yang terdaftar.',
                labelAksi: 'Isi profil kapal',
                onAksi: widget.onIsiProfilKapal,
              )
            else if (isi == null)
              KeadaanBelumDimuat(
                hasil,
                jumlah: 3,
                tinggi: 154,
                onCobaLagi: () => kapal == null
                    ? ref.invalidate(daftarKapalProvider)
                    : ref.invalidate(berandaPengelolaProvider(kapal.id)),
              )
            else
              ..._isiPelayaran(isi, kapal?.namaNakhoda, sekarang),
          ],
        ),
      ),
    );
  }

  List<Widget> _isiPelayaran(
    IsiBeranda isi,
    String? namaNakhoda,
    DateTime sekarang,
  ) {
    final pelayaran = isi.pelayaran;
    if (pelayaran == null) {
      return const [
        KeadaanKosong(
          judul: 'Belum ada pelayaran aktif',
          isi: 'Pelayaran dibuka oleh nelayan.',
        ),
      ];
    }

    final diterima = isi.sinkronTerakhir;
    return [
      KartuPelayaran(
        pelayaran,
        sekarang: sekarang,
        namaNakhoda: namaNakhoda,
        onTekan: () => widget.onBukaPelayaran(pelayaran.id),
      ),
      KartuKabar(
        isi.catatanTerbaru,
        sinkronTerakhir: diterima,
        hariTanpaData: isi.kasus == null || diterima == null
            ? 0
            : -sisaHari(diterima.toLocal(), sekarang),
      ),
      if (isi.persinggahanTerakhir case final singgah?)
        KartuDaftar(
          baris: [
            BarisDaftar(
              ikon: Ikon.anchor,
              judul: 'Persinggahan terakhir',
              keterangan:
                  '${singgah.lokasi}, tiba ${formatTanggal(singgah.tiba)}',
              onTekan: () => widget.onBukaPelayaran(pelayaran.id),
            ),
          ],
        ),
      if (isi.keuangan case final keuangan?) ...[
        if (keuangan.perluDicek) const PeringatanDicek(),
        // Pelayarannya masih aktif, jadi angkanya belum final.
        KartuKeuangan(keuangan, judul: 'Keuangan · sementara'),
      ],
      Tombol(
        label: 'Perbarui estimasi',
        gaya: GayaTombol.kedua,
        onTekan: () => widget.onPerbaruiEstimasi(pelayaran.id),
      ),
    ];
  }

  Future<void> _bukaMenu(BuildContext context) async {
    final tujuan = await showModalBottomSheet<VoidCallback>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Warna.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Sudut.xl)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: Jarak.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (ikon, judul, aksi) in [
              (Ikon.person, 'Akun saya', widget.onBukaAkun),
              (Ikon.info, 'Tentang', widget.onBukaTentang),
            ])
              BarisDaftar(
                ikon: ikon,
                judul: judul,
                onTekan: () => Navigator.pop(context, aksi),
              ),
          ],
        ),
      ),
    );
    tujuan?.call();
  }
}
