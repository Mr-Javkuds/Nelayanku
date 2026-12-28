import 'package:material_ui/material_ui.dart';

/// Akar aplikasi. Rute, tema, dan pemilihan tampilan per peran dipasang di sini.
class Aplikasi extends StatelessWidget {
  const Aplikasi({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'NelayanKU',
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text('NelayanKU'))),
    );
  }
}
