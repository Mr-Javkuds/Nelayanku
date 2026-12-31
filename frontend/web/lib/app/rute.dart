import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sesi.dart';
import '../fitur/akun/halaman_buat_akun.dart';
import '../fitur/akun/halaman_daftar_akun.dart';
import '../fitur/akun/halaman_detail_akun.dart';
import '../fitur/akun/halaman_masuk.dart';
import '../fitur/beranda/halaman_beranda.dart';
import '../fitur/tentang/halaman_tentang.dart';
import 'alamat.dart';
import 'kerangka_web.dart';

/// Router web admin. Pengalihan dihitung ulang setiap kali sesi berubah.
final ruterProvider = Provider<GoRouter>((ref) {
  final ruter = GoRouter(
    initialLocation: ruteBeranda,
    redirect: (context, state) {
      // Alamat tidak dikenal dibiarkan agar errorBuilder yang menampilkannya.
      if (state.error != null) return null;
      return alihkan(
        sudahMasuk: ref.read(sesiProvider) != null,
        alamat: state.uri.path,
      );
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => ruteBeranda),
      GoRoute(path: ruteMasuk, builder: (_, _) => const HalamanMasuk()),
      ShellRoute(
        builder: (_, state, isi) =>
            KerangkaWeb(alamat: state.uri.path, child: isi),
        routes: [
          GoRoute(
            path: ruteBeranda,
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: HalamanBeranda()),
          ),
          GoRoute(
            path: ruteAkun,
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: HalamanDaftarAkun()),
          ),
          // Harus sebelum rute detail, supaya `buat` tidak dibaca sebagai id.
          GoRoute(
            path: ruteBuatAkun,
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: HalamanBuatAkun()),
          ),
          GoRoute(
            path: ruteDetailAkun(':id'),
            pageBuilder: (_, state) {
              final id = state.pathParameters['id']!;
              return NoTransitionPage(
                child: HalamanDetailAkun(key: ValueKey(id), id: id),
              );
            },
          ),
          GoRoute(
            path: ruteTentang,
            pageBuilder: (_, _) =>
                const NoTransitionPage(child: HalamanTentang()),
          ),
        ],
      ),
    ],
    errorBuilder: (_, _) => const HalamanTidakDitemukan(),
  );
  ref.listen(sesiProvider, (_, _) => ruter.refresh());
  ref.onDispose(ruter.dispose);
  return ruter;
});

/// Menentukan alamat tujuan pengalihan, atau `null` bila alamat boleh dibuka.
///
/// Ini hanya mengatur tampilan. Hak akses data diperiksa server (SYS-AUTH-1).
String? alihkan({required bool sudahMasuk, required String alamat}) {
  if (!sudahMasuk) return alamat == ruteMasuk ? null : ruteMasuk;
  return alamat == ruteMasuk ? ruteBeranda : null;
}

/// Tampil saat alamat yang dibuka tidak terdaftar.
class HalamanTidakDitemukan extends StatelessWidget {
  const HalamanTidakDitemukan({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Halaman tidak ditemukan')));
  }
}
