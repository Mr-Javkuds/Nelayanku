import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../fitur/akun/halaman_masuk.dart';
import '../fitur/nelayan/halaman_nelayan.dart';
import '../fitur/pengelola/halaman_pengelola.dart';
import 'peran.dart';

const String ruteMasuk = '/masuk';

/// Router aplikasi. Pengalihan dihitung ulang setiap kali peran berubah.
final ruterProvider = Provider<GoRouter>((ref) {
  final ruter = GoRouter(
    initialLocation: ruteMasuk,
    redirect: (context, state) {
      // Alamat tidak dikenal dibiarkan agar errorBuilder yang menampilkannya.
      if (state.error != null) return null;
      return alihkan(ref.read(peranProvider), state.uri.path);
    },
    routes: [
      GoRoute(path: ruteMasuk, builder: (_, _) => const HalamanMasuk()),
      _ruteNelayan('beranda', 'Beranda'),
      _ruteNelayan('pelayaran', 'Pelayaran'),
      _ruteNelayan('tangkapan', 'Tangkapan'),
      _ruteNelayan('catatan', 'Catatan'),
      _ruteNelayan('sinkron', 'Sinkron'),
      _rutePengelola('beranda', 'Beranda'),
      _rutePengelola('pelayaran', 'Pelayaran'),
      // Di tab bawah tertulis "Terlambat", judul halamannya "Keterlambatan".
      _rutePengelola('terlambat', 'Keterlambatan'),
      _rutePengelola('laporan', 'Laporan'),
      _rutePengelola('kapal', 'Kapal'),
    ],
    errorBuilder: (context, state) => const HalamanTidakDitemukan(),
  );
  ref.listen(peranProvider, (_, _) => ruter.refresh());
  ref.onDispose(ruter.dispose);
  return ruter;
});

/// Menentukan alamat tujuan pengalihan, atau `null` bila alamat boleh dibuka.
///
/// Ini hanya mengatur tampilan. Hak akses data diperiksa server (SYS-AUTH-1).
String? alihkan(Peran? peran, String alamat) {
  if (peran == null) return alamat == ruteMasuk ? null : ruteMasuk;

  final awalan = '/${peran.name}/';
  return alamat.startsWith(awalan) ? null : '${awalan}beranda';
}

GoRoute _ruteNelayan(String tab, String judul) => GoRoute(
  path: '/nelayan/$tab',
  builder: (_, _) => HalamanNelayan(judul: judul),
);

GoRoute _rutePengelola(String tab, String judul) => GoRoute(
  path: '/pengelola/$tab',
  builder: (_, _) => HalamanPengelola(judul: judul),
);

/// Halaman fallback saat rute yang dibuka tidak terdaftar.
class HalamanTidakDitemukan extends StatelessWidget {
  const HalamanTidakDitemukan({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Halaman tidak ditemukan')));
  }
}
