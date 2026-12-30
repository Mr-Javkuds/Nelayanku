import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Alamat rute awal aplikasi.
const String ruteAwal = '/';

/// Membuat konfigurasi router aplikasi.
GoRouter buatRouter({String initialLocation = ruteAwal}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: ruteAwal, builder: (context, state) => const HalamanAwal()),
    ],
    errorBuilder: (context, state) => const HalamanTidakDitemukan(),
  );
}

/// Halaman awal yang tampil di rute `/`.
class HalamanAwal extends StatelessWidget {
  const HalamanAwal({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('NelayanKU')));
  }
}

/// Halaman fallback saat rute yang dibuka tidak terdaftar.
class HalamanTidakDitemukan extends StatelessWidget {
  const HalamanTidakDitemukan({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Halaman tidak ditemukan')));
  }
}
