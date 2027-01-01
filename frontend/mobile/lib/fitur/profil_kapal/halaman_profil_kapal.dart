import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/sesi_provider.dart';
import '../catatan/catatan.dart';
import '../catatan/kerangka_catatan.dart';
import 'profil_kapal.dart';

/// Profil kapal Nelayan yang hanya dapat dibaca (NEL-03).
class HalamanProfilKapalNelayan extends ConsumerWidget {
  const HalamanProfilKapalNelayan({super.key, required this.onKembali});

  final VoidCallback onKembali;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(profilKapalProvider);
    final kapal = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };
    return Scaffold(
      appBar: BarAtas(judul: 'Profil Kapal', onKembali: onKembali),
      body: Padding(
        padding: const EdgeInsets.all(Jarak.tepiLayar),
        child: hasil.error is GalatSesiHabis
            // Sama dengan banner sesi habis di Status Sinkronisasi (NEL-16).
            ? BannerPesan(
                bacaGalat(hasil.error),
                nada: NadaBanner.peringatan,
                aksi: 'Login lagi',
                onAksi: () => ref.read(sesiProvider.notifier).keluar(),
              )
            : kapal == null
            ? KeadaanBelumDimuat(
                hasil,
                onCobaLagi: () => ref.invalidate(profilKapalProvider),
                jumlah: 5,
                tinggi: 64,
              )
            : ListView(
                children: [
                  KartuRekap(
                    judul: 'Profil kapal',
                    baris: [
                      (label: 'Nama kapal', nilai: kapal.namaKapal),
                      (
                        label: 'Nomor registrasi',
                        nilai: kapal.nomorRegistrasi ?? '-',
                      ),
                      (label: 'Pangkalan', nilai: kapal.pangkalan),
                      (label: 'Pengelola', nilai: kapal.namaPengelola),
                      (label: 'Catatan', nilai: kapal.catatan ?? '-'),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: Jarak.md),
                    child: Keterangan('Profil kapal dikelola oleh pengelola.'),
                  ),
                ],
              ),
      ),
    );
  }
}
