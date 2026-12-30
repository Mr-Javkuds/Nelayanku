import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/kerangka_web.dart';
import '../../data/akun.dart';
import '../akun/tampilan_akun.dart';

/// Ringkasan jumlah akun (ADM-02).
class HalamanBeranda extends ConsumerWidget {
  const HalamanBeranda({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(ringkasanAkunProvider);
    final jumlah = hasil.value;

    return IsiHalaman(
      children: [
        const Text('Beranda', style: Huruf.headlineLg),
        if (jumlah != null) ...[
          _BagianAngka(
            judul: 'Akun per peran',
            kartu: [
              KartuAngka(
                ikon: Ikon.sailing,
                nilai: '${jumlah.nelayan}',
                label: 'Nelayan · ${jumlah.nelayanAktif} aktif',
              ),
              KartuAngka(
                ikon: Ikon.businessCenter,
                nilai: '${jumlah.pengelola}',
                label: 'Pengelola',
              ),
              KartuAngka(
                ikon: Ikon.adminPanelSettings,
                nilai: '${jumlah.admin}',
                label: 'Admin',
              ),
            ],
          ),
          _BagianAngka(
            judul: 'Akun per status',
            kartu: [
              KartuAngka(
                ikon: Ikon.checkCircle,
                nilai: '${jumlah.aktif}',
                label: 'Aktif',
                nada: NadaAngka.sukses,
              ),
              KartuAngka(
                ikon: Ikon.block,
                nilai: '${jumlah.nonaktif}',
                label: 'Nonaktif',
              ),
              KartuAngka(
                ikon: Ikon.lock,
                nilai: '${jumlah.terkunci}',
                label: 'Terkunci',
                nada: NadaAngka.peringatan,
              ),
            ],
          ),
        ] else if (hasil.isLoading)
          const KeadaanMemuat(jumlah: 2, tinggi: 134)
        else
          KeadaanGalat(
            isi: pesanGalat(hasil.error),
            onCobaLagi: () => ref.invalidate(ringkasanAkunProvider),
          ),
      ],
    );
  }
}

class _BagianAngka extends StatelessWidget {
  const _BagianAngka({required this.judul, required this.kartu});

  final String judul;
  final List<Widget> kartu;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.md,
      children: [
        Text(judul, style: Huruf.titleMd),
        // Tinggi kartu tetap sama walaupun salah satu tulisannya turun baris.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Jarak.lg,
            children: [for (final satu in kartu) Expanded(child: satu)],
          ),
        ),
      ],
    );
  }
}
