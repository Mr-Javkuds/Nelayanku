import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'pengirim_antrean.dart';
import 'rute.dart';

/// Akar aplikasi. Rute, tema, dan pemilihan tampilan per peran dipasang di sini.
class Aplikasi extends ConsumerWidget {
  const Aplikasi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Menjaga pengirim antrean tetap hidup selama aplikasi terbuka (SRS-F16).
    ref.listen(pengirimAntreanProvider, (_, _) {});
    return MaterialApp.router(
      title: 'NelayanKU',
      debugShowCheckedModeBanner: false,
      theme: temaTerang(),
      // Kalender dan teks bawaan selalu berbahasa Indonesia.
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(ruterProvider),
    );
  }
}
