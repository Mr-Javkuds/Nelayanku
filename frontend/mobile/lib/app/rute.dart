import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../fitur/akun/halaman_masuk.dart';
import '../fitur/beranda_pengelola/halaman_beranda_pengelola.dart';
import '../fitur/biaya/halaman_biaya.dart';
import '../fitur/biaya/halaman_form_biaya.dart';
import '../fitur/kapal/halaman_kapal.dart';
import '../fitur/kapal/halaman_profil_kapal.dart';
import '../fitur/laba_rugi/halaman_laba_rugi.dart';
import '../fitur/nelayan/halaman_nelayan.dart';
import '../fitur/nelayan/menu_catatan.dart';
import '../fitur/pengelola/halaman_pengelola.dart';
import '../fitur/perawatan/halaman_form_perawatan.dart';
import '../fitur/perawatan/halaman_perawatan.dart';
import '../fitur/perbekalan/halaman_item_perbekalan.dart';
import '../fitur/perbekalan/halaman_pembelian.dart';
import '../fitur/perbekalan/halaman_perbekalan.dart';
import 'peran.dart';

const String ruteMasuk = '/masuk';
const String _ruteBerandaPengelola = '/pengelola/beranda';
const String _ruteAkunPengelola = '/pengelola/akun';
const String _ruteKapal = '/pengelola/kapal';

/// Alamat dan judul halaman tiap tab. Urutannya sama dengan `TujuanMenu`.
const tabNelayan = [
  ('beranda', 'Beranda'),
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
        GoRoute(
          path: '/nelayan/$tab',
          builder: (context, _) => HalamanNelayan(
            judul: judul,
            tabAktif: urutan,
            onPilihTab: (i) => context.go('/nelayan/${tabNelayan[i].$1}'),
            isi: tab == 'catatan' ? MenuCatatan(onBuka: context.push) : null,
          ),
        ),
      ..._ruteCatatan(),
      GoRoute(
        path: _ruteBerandaPengelola,
        builder: (context, _) => HalamanBerandaPengelola(
          onPilihTab: (i) => bukaTabPengelola(context, i),
          onIsiProfilKapal: () => context.go('$_ruteKapal/tambah'),
          // Detail pelayaran, estimasi, keterlambatan, dan Tentang belum
          // disambungkan pada tahap ini.
          onBukaPelayaran: (_) {},
          onPerbaruiEstimasi: (_) {},
          onBukaKeterlambatan: (_) {},
          onBukaAkun: () => context.push(_ruteAkunPengelola),
          onBukaTentang: () {},
        ),
      ),
      GoRoute(
        path: _ruteAkunPengelola,
        builder: (context, _) => HalamanAkunPengelola(
          onKembali: () => context.canPop()
              ? context.pop()
              : context.go(_ruteBerandaPengelola),
        ),
      ),
      for (final (urutan, (tab, judul)) in tabPengelola.indexed)
        if (tab != 'beranda' && tab != 'kapal')
          GoRoute(
            path: '/pengelola/$tab',
            builder: (context, _) => HalamanPengelola(
              judul: judul,
              tabAktif: urutan,
              onPilihTab: (i) => bukaTabPengelola(context, i),
            ),
          ),
      GoRoute(
        path: _ruteKapal,
        builder: (context, _) => HalamanKapal(
          onPilihTab: (i) => bukaTabPengelola(context, i),
          onTambah: () => context.go('$_ruteKapal/tambah'),
          onBuka: (id) => context.go('$_ruteKapal/$id'),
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

/// Layar di bawah menu Catatan. Semuanya dibuka dengan `push`, sehingga tombol
/// kembali di layar dan di HP sama-sama menuju halaman asalnya.
List<RouteBase> _ruteCatatan() {
  const catatan = '/nelayan/catatan';
  const perbekalan = '/nelayan/perbekalan';
  const perawatan = '/nelayan/perawatan';
  const biaya = '/nelayan/biaya';

  // `asal` hanya dipakai bila alamatnya dibuka langsung, tanpa `push`.
  void kembali(BuildContext context, String asal) =>
      context.canPop() ? context.pop() : context.go(asal);

  Widget formPembelian(BuildContext context, String? id) => HalamanPembelian(
    id: id,
    onKembali: () => kembali(context, perbekalan),
    onTambahItem: () => context.push('$perbekalan/tambah'),
  );

  // Di tiap daftar, "tambah" ditulis sebelum `:id` supaya tidak dibaca id.
  return [
    GoRoute(
      path: '/nelayan/laba-rugi/:id',
      builder: (context, state) => HalamanLabaRugi(
        id: state.pathParameters['id']!,
        onKembali: () => kembali(context, '/nelayan/beranda'),
      ),
    ),
    GoRoute(
      path: perbekalan,
      builder: (context, _) => HalamanPerbekalan(
        onKembali: () => kembali(context, catatan),
        onTambahItem: () => context.push('$perbekalan/tambah'),
        onUbahItem: (id) => context.push('$perbekalan/$id'),
        onCatatPembelian: () => context.push('/nelayan/pembelian/tambah'),
        onBukaPembelian: (id) => context.push('/nelayan/pembelian/$id'),
      ),
      routes: [
        GoRoute(
          path: 'tambah',
          builder: (context, _) => HalamanItemPerbekalan(
            onKembali: () => kembali(context, perbekalan),
          ),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => HalamanItemPerbekalan(
            id: state.pathParameters['id'],
            onKembali: () => kembali(context, perbekalan),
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
        onKembali: () => kembali(context, catatan),
        onCatat: () => context.push('$perawatan/tambah'),
        onBuka: (id) => context.push('$perawatan/$id'),
      ),
      routes: [
        GoRoute(
          path: 'tambah',
          builder: (context, _) => HalamanFormPerawatan(
            onKembali: () => kembali(context, perawatan),
          ),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => HalamanFormPerawatan(
            id: state.pathParameters['id'],
            onKembali: () => kembali(context, perawatan),
          ),
        ),
      ],
    ),
    GoRoute(
      path: biaya,
      builder: (context, _) => HalamanBiaya(
        onKembali: () => kembali(context, catatan),
        onCatat: () => context.push('$biaya/tambah'),
        onBuka: (id) => context.push('$biaya/$id'),
        onBukaPembelian: (id) => context.push('/nelayan/pembelian/$id'),
      ),
      routes: [
        GoRoute(
          path: 'tambah',
          builder: (context, _) =>
              HalamanFormBiaya(onKembali: () => kembali(context, biaya)),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) => HalamanFormBiaya(
            id: state.pathParameters['id'],
            onKembali: () => kembali(context, biaya),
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
