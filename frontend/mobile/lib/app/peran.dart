import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Peran yang boleh memakai aplikasi mobile. Admin memakai web (SYS-AUTH-5).
enum Peran { nelayan, pengelola }

/// Peran pengguna saat ini. `null` berarti belum masuk.
final peranProvider = NotifierProvider<PeranNotifier, Peran?>(
  PeranNotifier.new,
);

class PeranNotifier extends Notifier<Peran?> {
  @override
  Peran? build() => null;

  void ubah(Peran? peran) => state = peran;
}
