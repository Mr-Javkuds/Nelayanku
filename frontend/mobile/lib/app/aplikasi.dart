import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'rute.dart';

/// Akar aplikasi. Rute, tema, dan pemilihan tampilan per peran dipasang di sini.
class Aplikasi extends StatefulWidget {
  const Aplikasi({super.key, this.router});

  final GoRouter? router;

  @override
  State<Aplikasi> createState() => _AplikasiState();
}

class _AplikasiState extends State<Aplikasi> {
  late final GoRouter _router = widget.router ?? buatRouter();

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NelayanKU',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
    );
  }
}
