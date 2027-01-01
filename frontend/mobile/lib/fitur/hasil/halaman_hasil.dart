import 'package:domain/domain.dart' show hitungTotalPenjualan;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../app/lencana_antrean.dart';
import '../../app/sesi_provider.dart';
import '../catatan/kerangka_catatan.dart';
import '../pantauan/pantauan.dart' show terbaruDulu, tulisBerat;
import 'bagian_form_hasil.dart';
import 'form_penjualan.dart';
import 'form_tangkapan.dart';
import 'hasil.dart';

/// Tangkapan dan penjualan pelayaran yang sedang Berlayar (NEL-11).
class HalamanHasil extends ConsumerStatefulWidget {
  const HalamanHasil({
    super.key,
    this.onKembali,
    required this.onPilihTab,
    this.onJenisBaru,
    this.idJenisDiubah,
  });

  /// Kosong bila dibuka dari menu bawah.
  final VoidCallback? onKembali;
  final ValueChanged<int> onPilihTab;
  final BukaJenisBaru? onJenisBaru;

  /// Bila diisi (dari NEL-16), langsung membuka ubah jenis ikan itu.
  final String? idJenisDiubah;

  @override
  ConsumerState<HalamanHasil> createState() => _HalamanHasilState();
}

class _HalamanHasilState extends ConsumerState<HalamanHasil> {
  int _tab = 0;
  bool _sudahBukaJenis = false;

  Future<void> _bukaJenisDiubah() async {
    final buka = widget.onJenisBaru;
    if (!mounted || buka == null) return;
    await buka(context, idUbah: widget.idJenisDiubah);
    if (mounted) widget.onKembali?.call();
  }

  @override
  Widget build(BuildContext context) {
    final hasil = ref.watch(isiHasilProvider);
    // Bukan `.value`, yang masih memuat data akun lama saat akun berganti.
    final isi = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (isi != null && !_sudahBukaJenis && widget.idJenisDiubah != null) {
      _sudahBukaJenis = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _bukaJenisDiubah());
    }
    // Sudah masuk, tetapi akunnya belum ditautkan ke kapal.
    final tanpaKapal = ref.watch(
      sesiProvider.select((s) => s != null && s.idKapal == null),
    );
    void muatUlang() => ref.invalidate(isiHasilProvider);

    return Scaffold(
      appBar: BarAtas(
        judul: 'Tangkapan & Penjualan',
        onKembali: widget.onKembali,
        kanan: const [LencanaAntrean()],
      ),
      bottomNavigationBar: MenuBawah(
        tujuan: TujuanMenu.nelayan,
        aktif: 2,
        onPilih: widget.onPilihTab,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Jarak.lg,
          children: [
            if (!tanpaKapal)
              TabKapsul(
                label: const ['Tangkapan', 'Penjualan'],
                aktif: _tab,
                penuh: true,
                onPilih: (tab) => setState(() => _tab = tab),
              ),
            if (tanpaKapal)
              const KeadaanKosong(
                judul: 'Akun belum dapat digunakan. Hubungi Admin.',
              )
            else if (isi == null)
              KeadaanBelumDimuat(hasil, onCobaLagi: muatUlang)
            else if (isi.waktuBerangkat == null)
              const KeadaanKosong(
                gambar: Ilustrasi.jaring,
                judul: 'Belum bisa mencatat',
                isi: 'Tangkapan dan penjualan dicatat saat pelayaran Berlayar.',
              )
            else ...[
              // Keduanya tetap terpasang supaya isian tidak hilang saat
              // berpindah tab.
              Column(
                children: [
                  Offstage(offstage: _tab != 0, child: _tangkapan(isi)),
                  Offstage(offstage: _tab != 1, child: _penjualan(isi)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tangkapan(IsiHasil isi) => _bagian(
    form: FormTangkapan(onJenisBaru: widget.onJenisBaru),
    judul: 'Tangkapan terakhir',
    kosong: 'Belum ada tangkapan.',
    baris: [
      for (final satu in terbaruDulu(isi.tangkapan, (t) => t.isian.tanggal))
        BarisDaftar(
          ikon: Ikon.setMeal,
          judul: '${satu.namaIkan} ${tulisBerat(satu.isian.beratX100)}',
          keterangan: [
            formatTanggal(satu.isian.tanggal),
            ?satu.isian.lokasiPerairan,
          ].join(' · '),
          onTekan: () => _ubah(
            'Ubah tangkapan',
            FormTangkapan(lama: satu, onJenisBaru: widget.onJenisBaru),
          ),
        ),
    ],
  );

  Widget _penjualan(IsiHasil isi) => _bagian(
    form: FormPenjualan(onJenisBaru: widget.onJenisBaru),
    judul: 'Penjualan terakhir',
    kosong: 'Belum ada penjualan.',
    baris: [
      for (final satu in terbaruDulu(isi.penjualan, (p) => p.isian.tanggal))
        BarisDaftar(
          ikon: Ikon.sell,
          judul: '${satu.namaIkan} ${tulisBerat(satu.isian.jumlahX100)}',
          keterangan:
              '${formatTanggal(satu.isian.tanggal)} · ${satu.isian.lokasi}',
          nilai: formatRupiah(
            hitungTotalPenjualan(
              jumlahX100: satu.isian.jumlahX100,
              hargaPerKg: satu.isian.hargaPerKg,
            ),
          ),
          onTekan: () => _ubah(
            'Ubah penjualan',
            FormPenjualan(lama: satu, onJenisBaru: widget.onJenisBaru),
          ),
        ),
    ],
  );

  Widget _bagian({
    required Widget form,
    required String judul,
    required String kosong,
    required List<Widget> baris,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Jarak.lg,
    children: [
      form,
      Semantics(header: true, child: Text(judul, style: Huruf.titleMd)),
      if (baris.isEmpty) Keterangan(kosong) else KartuDaftar(baris: baris),
    ],
  );

  /// Memakai formulir yang sama di layar tersendiri.
  Future<void> _ubah(String judul, Widget form) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (context) => KerangkaFormulir(
        judul: judul,
        onKembali: () => Navigator.pop(context),
        child: form,
      ),
    ),
  );
}
