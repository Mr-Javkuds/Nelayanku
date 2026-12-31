import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/aplikasi.dart';
import 'app/sesi_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final wadah = ProviderContainer();
  await wadah.read(sesiProvider.notifier).pulihkan();
  runApp(UncontrolledProviderScope(container: wadah, child: const Aplikasi()));
}
