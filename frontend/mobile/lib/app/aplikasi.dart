import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'rute.dart';

/// Akar aplikasi. Rute, tema, dan pemilihan tampilan per peran dipasang di sini.
class Aplikasi extends ConsumerWidget {
  const Aplikasi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'NelayanKU',
      debugShowCheckedModeBanner: false,
      theme: temaTerang(),
      routerConfig: ref.watch(ruterProvider),
    );
  }
}
