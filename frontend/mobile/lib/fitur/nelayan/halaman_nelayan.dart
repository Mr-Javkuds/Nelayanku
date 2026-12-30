import 'package:material_ui/material_ui.dart';

/// Halaman sementara untuk tab Nelayan. Isinya baru judul.
class HalamanNelayan extends StatelessWidget {
  const HalamanNelayan({super.key, required this.judul});

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(judul)));
  }
}
