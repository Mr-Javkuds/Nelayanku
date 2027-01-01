import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../catatan/kerangka_catatan.dart';
import '../laba_rugi/rekap_keuangan.dart';
import '../pantauan/kartu_laba_rugi.dart';
import '../pantauan/menu_pengelola.dart';
import '../pantauan/pantauan.dart';
import '../pantauan/pilih_kapal.dart';
import 'laporan.dart';

/// Laba/rugi satu kapal per pelayaran, bulan, atau tahun, hanya baca (PGL-10).
class HalamanLaporan extends ConsumerWidget {
  const HalamanLaporan({super.key, required this.onPilihTab});

  final ValueChanged<int> onPilihTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(daftarKapalProvider);
    final semua = kapalAkunIni(ref, hasil);
    final kapal = semua == null
        ? null
        : kapalTerpilih(semua, ref.watch(idKapalPilihanProvider));

    return Scaffold(
      appBar: const BarPilihKapal(judul: 'Laporan'),
      bottomNavigationBar: MenuPengelola(
        aktif: MenuPengelola.tabLaporan,
        onPilih: onPilihTab,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Jarak.tepiLayar,
          Jarak.sm,
          Jarak.tepiLayar,
          Jarak.xl,
        ),
        child: semua == null
            ? KeadaanBelumDimuat(
                hasil,
                jumlah: 3,
                tinggi: 118,
                onCobaLagi: () => ref.invalidate(daftarKapalProvider),
              )
            : kapal == null
            ? KeadaanKosong(
                judul: 'Belum ada kapal',
                isi: 'Isi profil kapal untuk mulai.',
                labelAksi: 'Isi profil kapal',
                onAksi: () => onPilihTab(MenuPengelola.tabKapal),
              )
            : _Laporan(kapal.id),
      ),
    );
  }
}

class _Laporan extends ConsumerStatefulWidget {
  const _Laporan(this.idKapal);

  final String idKapal;

  @override
  ConsumerState<_Laporan> createState() => _LaporanState();
}

class _LaporanState extends ConsumerState<_Laporan> {
  /// Banyaknya tahun yang bisa dipilih, termasuk tahun ini.
  static const _banyakTahun = 10;

  var _periode = JenisPeriode.pelayaran;
  String? _idPelayaran;
  late final DateTime _sekarang = ref.read(sekarangProvider)();
  late int _tahun = _sekarang.year;
  late int _bulan = _sekarang.month;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Jarak.lg,
      children: [
        TabKapsul(
          label: [for (final satu in JenisPeriode.values) satu.label],
          aktif: _periode.index,
          penuh: true,
          onPilih: (urutan) =>
              setState(() => _periode = JenisPeriode.values[urutan]),
        ),
        ...switch (_periode) {
          JenisPeriode.pelayaran => _perPelayaran(),
          JenisPeriode.bulan => [
            DuaIsian(kiri: _pilihanBulan(), kanan: _pilihanTahun()),
            _Isi((
              idKapal: widget.idKapal,
              periode: _periode,
              idPelayaran: null,
              tahun: _tahun,
              bulan: _bulan,
            )),
          ],
          JenisPeriode.tahun => [
            _pilihanTahun(),
            _Isi((
              idKapal: widget.idKapal,
              periode: _periode,
              idPelayaran: null,
              tahun: _tahun,
              bulan: null,
            )),
          ],
        },
      ],
    );
  }

  List<Widget> _perPelayaran() {
    final provider = daftarPelayaranProvider(widget.idKapal);
    final hasil = ref.watch(provider);
    // Bukan `.value`, yang masih memuat data akun lama saat akun berganti.
    final semua = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (semua == null) {
      return [
        KeadaanBelumDimuat(
          hasil,
          jumlah: 3,
          tinggi: 118,
          onCobaLagi: () => ref.invalidate(provider),
        ),
      ];
    }
    if (semua.isEmpty) {
      return const [
        KeadaanKosong(
          judul: 'Belum ada pelayaran',
          isi: 'Pelayaran dibuka oleh nelayan.',
        ),
      ];
    }

    // Pilihan lama tidak berlaku lagi setelah kapalnya diganti.
    final terpilih = semua.firstWhere(
      (satu) => satu.id == _idPelayaran,
      orElse: () => semua.first,
    );
    return [
      IsianPilihan<String>(
        key: ValueKey(widget.idKapal),
        label: 'Pelayaran',
        nilai: terpilih.id,
        pilihan: {
          for (final satu in semua)
            satu.id: '${satu.kode} · ${satu.status.tanda.label}',
        },
        onPilih: (id) => setState(() => _idPelayaran = id),
      ),
      _Isi((
        idKapal: widget.idKapal,
        periode: JenisPeriode.pelayaran,
        idPelayaran: terpilih.id,
        tahun: null,
        bulan: null,
      ), dibatalkan: terpilih.status == StatusPelayaran.dibatalkan),
    ];
  }

  Widget _pilihanBulan() => IsianPilihan<int>(
    label: 'Bulan',
    nilai: _bulan,
    pilihan: {for (final (urutan, nama) in namaBulan.indexed) urutan + 1: nama},
    onPilih: (bulan) => setState(() => _bulan = bulan),
  );

  Widget _pilihanTahun() => IsianPilihan<int>(
    label: 'Tahun',
    nilai: _tahun,
    pilihan: {
      for (var mundur = 0; mundur < _banyakTahun; mundur++)
        _sekarang.year - mundur: '${_sekarang.year - mundur}',
    },
    onPilih: (tahun) => setState(() => _tahun = tahun),
  );
}

class _Isi extends ConsumerWidget {
  const _Isi(this.permintaan, {this.dibatalkan = false});

  final PermintaanLaporan permintaan;
  final bool dibatalkan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = laporanProvider(permintaan);
    final hasil = ref.watch(provider);
    final laporan = switch (hasil) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (laporan == null) {
      return KeadaanBelumDimuat(
        hasil,
        jumlah: 2,
        tinggi: 118,
        onCobaLagi: () => ref.invalidate(provider),
      );
    }

    final (:adaData, :keuangan) = laporan;
    if (!adaData) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.lg,
        children: [
          const KeadaanKosong(judul: 'Tidak ada data'),
          RekapKeuangan(keuangan, denganHasil: true),
        ],
      );
    }
    return RincianLabaRugi(
      keuangan,
      dibatalkan: dibatalkan,
      satuPelayaran: permintaan.periode == JenisPeriode.pelayaran,
    );
  }
}
