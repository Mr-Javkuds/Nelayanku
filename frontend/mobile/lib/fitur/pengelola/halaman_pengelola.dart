import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/peran.dart';
import '../../app/sesi_provider.dart';

/// Halaman sementara untuk tab Pengelola. Isinya baru judul dan menu bawah.
class HalamanPengelola extends StatelessWidget {
  const HalamanPengelola({
    super.key,
    required this.judul,
    required this.tabAktif,
    required this.onPilihTab,
  });

  final String judul;
  final int tabAktif;
  final ValueChanged<int> onPilihTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarAtas(judul: judul),
      bottomNavigationBar: MenuBawah(
        tujuan: TujuanMenu.pengelola,
        aktif: tabAktif,
        onPilih: onPilihTab,
      ),
    );
  }
}

/// Layar ringkas profil akun Pengelola dari sesi aktif (PGL-02).
class HalamanAkunPengelola extends ConsumerWidget {
  const HalamanAkunPengelola({super.key, required this.onKembali});

  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesi = ref.watch(sesiProvider);
    final peran = switch (sesi?.peran) {
      Peran.pengelola => 'Pengelola',
      Peran.nelayan => 'Nelayan',
      null => '-',
    };

    return Scaffold(
      appBar: BarAtas(judul: 'Akun saya', onKembali: onKembali),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        child: KartuDaftar(
          baris: [
            BarisDaftar(
              ikon: Ikon.person,
              judul: 'Nama lengkap',
              keterangan: sesi?.namaLengkap ?? '-',
            ),
            BarisDaftar(
              ikon: Ikon.manageAccounts,
              judul: 'Peran',
              keterangan: peran,
            ),
          ],
        ),
      ),
    );
  }
}
