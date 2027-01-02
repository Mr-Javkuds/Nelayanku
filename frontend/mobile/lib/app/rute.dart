import 'dart:convert';

import 'package:domain/domain.dart' show StatusPelayaran;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../data/database_lokal.dart' show GalatDatabase, ItemAntreanSinkron;
import '../data/database_provider.dart';
import '../data/tabel_antrean_sinkron.dart';
import '../fitur/akun/halaman_akun_saya.dart';
import '../fitur/akun/halaman_masuk.dart';
import '../fitur/beranda_pengelola/halaman_beranda_pengelola.dart';
import '../fitur/biaya/halaman_biaya.dart';
import '../fitur/biaya/halaman_form_biaya.dart';
import '../fitur/catatan/kerangka_catatan.dart';
import '../fitur/checklist/halaman_checklist.dart';
import '../fitur/estimasi/estimasi.dart' show dataEstimasiLokalProvider;
import '../fitur/estimasi/halaman_perbarui_estimasi.dart';
import '../fitur/hasil/halaman_hasil.dart';
import '../fitur/hasil/lembar_jenis_ikan.dart';
import '../fitur/kapal/halaman_kapal.dart';
import '../fitur/kapal/halaman_profil_kapal.dart';
import '../fitur/laba_rugi/halaman_laba_rugi.dart';
import '../fitur/nelayan/halaman_nelayan.dart';
import '../fitur/nelayan/isi_beranda_nelayan.dart';
import '../fitur/nelayan/menu_catatan.dart';
import '../fitur/pelayaran/halaman_buka_pelayaran.dart';
import '../fitur/pelayaran/halaman_detail_pelayaran.dart';
import '../fitur/pelayaran/halaman_pelayaran.dart';
import '../fitur/pelayaran/halaman_tutup_pelayaran.dart';
import '../fitur/pengelola/halaman_pengelola.dart';
import '../fitur/perawatan/halaman_form_perawatan.dart';
import '../fitur/perawatan/halaman_perawatan.dart';
import '../fitur/perbekalan/halaman_item_perbekalan.dart';
import '../fitur/perbekalan/halaman_pembelian.dart';
import '../fitur/perbekalan/halaman_perbekalan.dart';
import '../fitur/persinggahan/persinggahan.dart';
import '../fitur/profil_kapal/halaman_profil_kapal.dart';
import '../fitur/sinkronisasi/halaman_status_sinkronisasi.dart';
import '../fitur/tentang/halaman_tentang.dart';
import 'lencana_antrean.dart';
import 'peran.dart';
import 'sesi_provider.dart';

const String ruteMasuk = '/masuk';
const String _ruteHasil = '/nelayan/tangkapan';
const String _ruteAkunNelayan = '/nelayan/akun';
const String _ruteProfilKapal = '/nelayan/profil-kapal';
const String _ruteTentangNelayan = '/nelayan/tentang';
const String _ruteBerandaPengelola = '/pengelola/beranda';
const String _ruteAkunPengelola = '/pengelola/akun';
const String _ruteTentangPengelola = '/pengelola/tentang';
const String _ruteKapal = '/pengelola/kapal';

/// Alamat dan judul halaman tiap tab. Urutannya sama dengan `TujuanMenu`.
const tabNelayan = [
  ('beranda', 'Beranda'),
  // Pelayaran, Tangkapan, dan Sinkron punya rute sendiri, tetap di sini karena
  // urutannya dipakai menu bawah.
  ('pelayaran', 'Pelayaran'),
  ('tangkapan', 'Tangkapan'),
  ('catatan', 'Catatan'),
  ('sinkron', 'Sinkron'),
];
const tabPengelola = [
  ('beranda', 'Beranda'),
  ('pelayaran', 'Pelayaran'),
  // Di tab bawah tertulis "Terlambat", judul halamannya "Keterlambatan".
  ('terlambat', 'Keterlambatan'),
  ('laporan', 'Laporan'),
  // Punya rute sendiri, tetap di sini karena urutannya dipakai menu bawah.
  ('kapal', 'Kapal Saya'),
];

/// Router aplikasi. Pengalihan dihitung ulang setiap kali peran berubah.
final ruterProvider = Provider<GoRouter>((ref) {
  void bukaTabPengelola(BuildContext context, int i) =>
      context.go('/pengelola/${tabPengelola[i].$1}');

  final ruter = GoRouter(
    initialLocation: ruteMasuk,
    redirect: (context, state) {
      // Alamat tidak dikenal dibiarkan agar errorBuilder yang menampilkannya.
      if (state.error != null) return null;
      return alihkan(ref.read(peranProvider), state.uri.path);
    },
    routes: [
      GoRoute(path: ruteMasuk, builder: (_, _) => const HalamanMasuk()),
      for (final (urutan, (tab, judul)) in tabNelayan.indexed)
        if (tab == 'beranda' || tab == 'catatan')
          GoRoute(
            path: '/nelayan/$tab',
            pageBuilder: (_, state) => _halamanTab(
              state,
              (context) => HalamanNelayan(
                judul: judul,
                tabAktif: urutan,
                onPilihTab: (i) => _bukaTabNelayan(context, i),
                isi: switch (tab) {
                  'beranda' => IsiBerandaNelayan(onBuka: context.push),
                  'catatan' => MenuCatatan(onBuka: context.push),
                  _ => null,
                },
                onProfilKapal: tab == 'beranda'
                    ? () => context.push(_ruteProfilKapal)
                    : null,
                onAkunSaya: tab == 'beranda'
                    ? () => context.push(_ruteAkunNelayan)
                    : null,
                onTentang: tab == 'beranda'
                    ? () => context.push(_ruteTentangNelayan)
                    : null,
              ),
            ),
          ),
      _rutePelayaran(),
      GoRoute(
        path: _ruteHasil,
        pageBuilder: (_, state) => _halamanTab(
          state,
          (context) => HalamanHasil(
            onPilihTab: (i) => _bukaTabNelayan(context, i),
            // Hanya ada bila dibuka dari detail pelayaran atau NEL-16.
            onKembali: context.canPop() ? context.pop : null,
            onJenisBaru: tampilkanJenisIkanBaru,
            idJenisDiubah: state.uri.queryParameters['jenis'],
          ),
        ),
      ),
      GoRoute(
        path: _ruteProfilKapal,
        builder: (context, _) => HalamanProfilKapalNelayan(
          onKembali: () => _kembali(context, '/nelayan/beranda'),
        ),
      ),
      GoRoute(
        path: _ruteTentangNelayan,
        builder: (context, _) => HalamanTentang(
          peran: Peran.nelayan,
          onKembali: () => _kembali(context, '/nelayan/beranda'),
        ),
      ),
      GoRoute(
        path: ruteSinkron,
        pageBuilder: (_, state) => _halamanTab(
          state,
          (context) => HalamanStatusSinkronisasi(
            onPilihTab: (i) => _bukaTabNelayan(context, i),
            onUbah: (item) => switch (ruteUbah(item)) {
              null => null,
              final alamat => () => context.push(alamat),
            },
          ),
        ),
      ),
      ..._ruteCatatan(),
      GoRoute(
        path: _ruteAkunNelayan,
        builder: (context, _) => HalamanAkunSaya(
          onKembali: () => _kembali(context, '/nelayan/beranda'),
          peranHarapan: Peran.nelayan,
        ),
      ),
      GoRoute(
        path: _ruteBerandaPengelola,
        pageBuilder: (_, state) => _halamanTab(
          state,
          (context) => HalamanBerandaPengelola(
            onPilihTab: (i) => bukaTabPengelola(context, i),
            onIsiProfilKapal: () => context.go('$_ruteKapal/tambah'),
            // Detail pelayaran, estimasi, dan keterlambatan belum disambungkan
            // pada tahap ini.
            onBukaPelayaran: (_) {},
            onPerbaruiEstimasi: (_) {},
            onBukaKeterlambatan: (_) {},
            onBukaAkun: () => context.push(_ruteAkunPengelola),
            onBukaTentang: () => context.push(_ruteTentangPengelola),
          ),
        ),
      ),
      GoRoute(
        path: _ruteAkunPengelola,
        builder: (context, _) => HalamanAkunSaya(
          onKembali: () => _kembali(context, _ruteBerandaPengelola),
          peranHarapan: Peran.pengelola,
        ),
      ),
      GoRoute(
        path: _ruteTentangPengelola,
        builder: (context, _) => HalamanTentang(
          peran: Peran.pengelola,
          jumlahAntrean: 0,
          onKembali: () => _kembali(context, _ruteBerandaPengelola),
        ),
      ),
      for (final (urutan, (tab, judul)) in tabPengelola.indexed)
        if (tab != 'beranda' && tab != 'kapal')
          GoRoute(
            path: '/pengelola/$tab',
            pageBuilder: (_, state) => _halamanTab(
              state,
              (context) => HalamanPengelola(
                judul: judul,
                tabAktif: urutan,
                onPilihTab: (i) => bukaTabPengelola(context, i),
              ),
            ),
          ),
      GoRoute(
        path: _ruteKapal,
        pageBuilder: (_, state) => _halamanTab(
          state,
          (context) => HalamanKapal(
            onPilihTab: (i) => bukaTabPengelola(context, i),
            onTambah: () => context.go('$_ruteKapal/tambah'),
            onBuka: (id) => context.go('$_ruteKapal/$id'),
          ),
        ),
        routes: [
          // Ditulis sebelum `:id` supaya "tambah" tidak dibaca sebagai id.
          GoRoute(
            path: 'tambah',
            builder: (context, _) => HalamanProfilKapal(
              onPilihTab: (i) => bukaTabPengelola(context, i),
              onKembali: () => context.go(_ruteKapal),
            ),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) => HalamanProfilKapal(
              id: state.pathParameters['id'],
              onPilihTab: (i) => bukaTabPengelola(context, i),
              onKembali: () => context.go(_ruteKapal),
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const HalamanTidakDitemukan(),
  );
  ref.listen(peranProvider, (_, _) => ruter.refresh());
  ref.onDispose(ruter.dispose);
  return ruter;
});

/// Halaman tab menu bawah tanpa animasi geser agar bilah navigasi tetap diam.
Page<void> _halamanTab(GoRouterState state, WidgetBuilder builder) =>
    NoTransitionPage<void>(
      key: state.pageKey,
      child: Builder(builder: builder),
    );

void _bukaTabNelayan(BuildContext context, int i) =>
    context.go('/nelayan/${tabNelayan[i].$1}');

/// Alamat layar untuk memperbaiki data yang ditolak server (NEL-16), atau
/// `null` bila datanya tidak punya layar ubah.
String? ruteUbah(ItemAntreanSinkron item) {
  final bisaDiubah =
      item.operasi == OperasiSinkron.buat ||
      item.operasi == OperasiSinkron.ubah;
  if (!bisaDiubah) return null;

  return switch (item.entitas) {
    EntitasSinkron.biaya ||
    EntitasSinkron.pembelian ||
    EntitasSinkron.perbekalan ||
    EntitasSinkron.perawatan =>
      '/nelayan/${item.entitas.nilai}/${item.idLokal}',
    EntitasSinkron.tangkapan || EntitasSinkron.penjualan => _ruteHasil,
    EntitasSinkron.jenisIkan => Uri(
      path: _ruteHasil,
      queryParameters: {'jenis': item.idLokal},
    ).toString(),
    // Item checklist dan persinggahan dibuka lewat pelayarannya.
    EntitasSinkron.checklist =>
      '/nelayan/pelayaran/'
          '${(jsonDecode(item.data!) as Map)['id_lokal_pelayaran']}/checklist',
    EntitasSinkron.persinggahan => switch (_idPelayaranDariData(item.data)) {
      null => null,
      final id => Uri(
        path: '/nelayan/pelayaran/$id/persinggahan',
        queryParameters: {'ubah': item.idLokal},
      ).toString(),
    },
    EntitasSinkron.estimasi => switch (_idPelayaranDariData(item.data)) {
      null => null,
      final id => Uri(
        path: '/nelayan/pelayaran/$id/estimasi',
        queryParameters: {'perbaiki': item.idOperasi},
      ).toString(),
    },
    EntitasSinkron.pelayaran => null,
  };
}

String? _idPelayaranDariData(String? data) {
  if (data == null) return null;
  try {
    final isi = jsonDecode(data);
    final id = isi is Map ? isi['id_lokal_pelayaran'] : null;
    return id is String && id.trim().isNotEmpty ? id : null;
  } on FormatException {
    return null;
  }
}

/// Kembali ke layar sebelumnya. [asal] hanya dipakai bila alamatnya dibuka
/// langsung, tanpa `push`.
void _kembali(BuildContext context, String asal) =>
    context.canPop() ? context.pop() : context.go(asal);

/// Tab Pelayaran Nelayan: daftar, buka pelayaran, detail, checklist, dan tutup
/// pelayaran.
/// `:id` berisi `id_lokal`, karena pelayaran baru belum punya id server.
RouteBase _rutePelayaran() {
  const pelayaran = '/nelayan/pelayaran';

  return GoRoute(
    path: pelayaran,
    pageBuilder: (_, state) => _halamanTab(
      state,
      (context) => HalamanPelayaran(
        onPilihTab: (i) => _bukaTabNelayan(context, i),
        onBukaPelayaran: () => context.push('$pelayaran/buka'),
        onBukaDetail: (id) => context.push('$pelayaran/$id'),
      ),
    ),
    routes: [
      // Ditulis sebelum `:id` supaya "buka" tidak dibaca sebagai id.
      GoRoute(
        path: 'buka',
        builder: (context, _) =>
            HalamanBukaPelayaran(onKembali: () => _kembali(context, pelayaran)),
      ),
      GoRoute(
        path: ':id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return HalamanDetailPelayaran(
            idLokal: id,
            onKembali: () => _kembali(context, pelayaran),
            onBukaChecklist: () => context.push('$pelayaran/$id/checklist'),
            onBukaPersinggahan: () =>
                context.push('$pelayaran/$id/persinggahan'),
            onBukaHasil: () => context.push(_ruteHasil),
            onPerbaruiEstimasi: () => context.push('$pelayaran/$id/estimasi'),
            onTutup: () => context.push('$pelayaran/$id/tutup'),
          );
        },
        routes: [
          GoRoute(
            path: 'checklist',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return HalamanChecklist(
                idLokalPelayaran: id,
                onKembali: () => _kembali(context, '$pelayaran/$id'),
              );
            },
          ),
          GoRoute(
            path: 'persinggahan',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return LayarPersinggahan(
                idLokalPelayaran: id,
                idDiubah: state.uri.queryParameters['ubah'],
                onKembali: () => _kembali(context, '$pelayaran/$id'),
                onPerbaruiEstimasi: () =>
                    context.push('$pelayaran/$id/estimasi'),
              );
            },
          ),
          GoRoute(
            path: 'estimasi',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return _LayarEstimasi(
                idLokal: id,
                idOperasiDitolak: state.uri.queryParameters['perbaiki'],
                onKembali: () => _kembali(context, '$pelayaran/$id'),
              );
            },
          ),
          GoRoute(
            path: 'tutup',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              // Setelah ditutup, kembali ke detail yang kini hanya-baca.
              void kembali() => _kembali(context, '$pelayaran/$id');
              return HalamanTutupPelayaran(
                idLokal: id,
                onKembali: kembali,
                onSelesai: kembali,
              );
            },
          ),
        ],
      ),
    ],
  );
}

/// Layar di bawah menu Catatan. Semuanya dibuka dengan `push`, sehingga tombol
/// kembali di layar dan di HP sama-sama menuju halaman asalnya.
List<RouteBase> _ruteCatatan() {
  const catatan = '/nelayan/catatan';
  const perbekalan = '/nelayan/perbekalan';
  const perawatan = '/nelayan/perawatan';
  const biaya = '/nelayan/biaya';

  Widget formPembelian(BuildContext context, String? id) => HalamanPembelian(
    id: id,
    onKembali: () => _kembali(context, perbekalan),
    onTambahItem: () => context.push('$perbekalan/tambah'),
  );

  // Di tiap daftar, "tambah" ditulis sebelum `:id` supaya tidak dibaca id.
  return [
    GoRoute(
      path: '/nelayan/laba-rugi/:id',
      builder: (context, state) => HalamanLabaRugi(
        id: state.pathParameters['id']!,
        onKembali: () => _kembali(context, '/nelayan/beranda'),
      ),
    ),
    GoRoute(
      path: perbekalan,
      builder: (context, _) => HalamanPerbekalan(
        onKembali: () => _kembali(context, catatan),
        onTambahItem: () => context.push('$perbekalan/tambah'),
        onUbahItem: (id) => context.push('$perbekalan/$id'),
        onCatatPembelian: () => context.push('/nelayan/pembelian/tambah'),
        onBukaPembelian: (id) => context.push('/nelayan/pembelian/$id'),
      ),
      routes: [
        GoRoute(
          path: 'tambah',
          builder: (context, _) => HalamanItemPerbekalan(
            onKembali: () => _kembali(context, perbekalan),
          ),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => HalamanItemPerbekalan(
            id: state.pathParameters['id'],
            onKembali: () => _kembali(context, perbekalan),
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/nelayan/pembelian/tambah',
      builder: (context, _) => formPembelian(context, null),
    ),
    GoRoute(
      path: '/nelayan/pembelian/:id',
      builder: (context, state) =>
          formPembelian(context, state.pathParameters['id']),
    ),
    GoRoute(
      path: perawatan,
      builder: (context, _) => HalamanPerawatan(
        onKembali: () => _kembali(context, catatan),
        onCatat: () => context.push('$perawatan/tambah'),
        onBuka: (id) => context.push('$perawatan/$id'),
      ),
      routes: [
        GoRoute(
          path: 'tambah',
          builder: (context, _) => HalamanFormPerawatan(
            onKembali: () => _kembali(context, perawatan),
          ),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => HalamanFormPerawatan(
            id: state.pathParameters['id'],
            onKembali: () => _kembali(context, perawatan),
          ),
        ),
      ],
    ),
    GoRoute(
      path: biaya,
      builder: (context, _) => HalamanBiaya(
        onKembali: () => _kembali(context, catatan),
        onCatat: () => context.push('$biaya/tambah'),
        onBuka: (id) => context.push('$biaya/$id'),
        onBukaPembelian: (id) => context.push('/nelayan/pembelian/$id'),
      ),
      routes: [
        GoRoute(
          path: 'tambah',
          builder: (context, _) =>
              HalamanFormBiaya(onKembali: () => _kembali(context, biaya)),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => HalamanFormBiaya(
            id: state.pathParameters['id'],
            onKembali: () => _kembali(context, biaya),
          ),
        ),
      ],
    ),
  ];
}

/// Menentukan alamat tujuan pengalihan, atau `null` bila alamat boleh dibuka.
///
/// Ini hanya mengatur tampilan. Hak akses data diperiksa server (SYS-AUTH-1).
String? alihkan(Peran? peran, String alamat) {
  if (peran == null) return alamat == ruteMasuk ? null : ruteMasuk;

  final awalan = '/${peran.name}/';
  return alamat.startsWith(awalan) ? null : '${awalan}beranda';
}

/// Halaman fallback saat rute yang dibuka tidak terdaftar.
class HalamanTidakDitemukan extends StatelessWidget {
  const HalamanTidakDitemukan({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Halaman tidak ditemukan')));
  }
}

/// Penghubung layar Perbarui estimasi pulang ke `DatabaseLokal` (NEL-06).
class _LayarEstimasi extends ConsumerWidget {
  const _LayarEstimasi({
    required this.idLokal,
    required this.onKembali,
    this.idOperasiDitolak,
  });

  final String idLokal;
  final VoidCallback onKembali;
  final String? idOperasiDitolak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(dataEstimasiLokalProvider(idLokal));
    final data = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (data == null) {
      return Scaffold(
        appBar: BarAtas(judul: 'Perbarui estimasi', onKembali: onKembali),
        body: Padding(
          padding: const EdgeInsets.all(Jarak.tepiLayar),
          child: KeadaanBelumDimuat(
            hasil,
            onCobaLagi: () =>
                ref.invalidate(dataEstimasiLokalProvider(idLokal)),
          ),
        ),
      );
    }
    final pelayaran = data.pelayaran;
    if (pelayaran.status != StatusPelayaran.berlayar.teks) {
      final ditutup =
          pelayaran.status == StatusPelayaran.selesai.teks ||
          pelayaran.status == StatusPelayaran.dibatalkan.teks;
      return Scaffold(
        appBar: BarAtas(judul: 'Perbarui estimasi', onKembali: onKembali),
        body: Padding(
          padding: const EdgeInsets.all(Jarak.tepiLayar),
          child: BannerPesan(
            ditutup
                ? 'Pelayaran sudah Selesai/Dibatalkan dan hanya dapat dibaca.'
                : 'Estimasi hanya dapat diubah saat pelayaran Berlayar.',
          ),
        ),
      );
    }
    return HalamanPerbaruiEstimasi(
      idPelayaran: idLokal,
      estimasiSaatIni: pelayaran.estimasiPulang,
      rencanaBerangkat: DateTime.parse(pelayaran.tglRencanaBerangkat),
      riwayat: data.riwayat,
      onKembali: onKembali,
      onSimpan: (estimasiBaru, alasan) async {
        final sesi = ref.read(sesiProvider);
        if (sesi == null) return 'Sesi berakhir. Masuk lagi.';
        try {
          final tolak = await ref
              .read(databaseLokalProvider)
              .ubahEstimasiPelayaran(
                idLokalPelayaran: idLokal,
                estimasiBaru: estimasiBaru,
                alasan: alasan,
                waktuPerubahan: DateTime.now().toUtc(),
                sesi: sesi,
                idOperasiDitolak: idOperasiDitolak,
              );
          return tolak?.pesan;
        } on GalatDatabase catch (g) {
          return '$g';
        }
      },
    );
  }
}
