import 'package:material_ui/material_ui.dart';

/// Halaman sementara untuk tab Pengelola. Isinya baru judul.
class HalamanPengelola extends StatelessWidget {
  const HalamanPengelola({super.key, required this.judul});

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(judul)));
  }
}
