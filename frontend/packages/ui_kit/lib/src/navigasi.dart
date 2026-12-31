import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'ikon.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Bar atas. Tombol kembali muncul bila [onKembali] diisi.
class BarAtas extends StatelessWidget implements PreferredSizeWidget {
  const BarAtas({
    super.key,
    required this.judul,
    this.onKembali,
    this.onTekanJudul,
    this.kanan = const [],
  });

  final String judul;
  final VoidCallback? onKembali;

  /// Bila diisi, judulnya menjadi tombol dengan panah ke bawah, misalnya untuk
  /// memilih kapal.
  final VoidCallback? onTekanJudul;

  /// Isi di sebelah kanan, misalnya lencana sinkron atau tombol menu.
  final List<Widget> kanan;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final adaKembali = onKembali != null;
    final onTekanJudul = this.onTekanJudul;
    final tulisan = Text(judul, overflow: TextOverflow.ellipsis);

    return AppBar(
      toolbarHeight: 64,
      backgroundColor: Warna.background,
      foregroundColor: Warna.onSurface,
      scrolledUnderElevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      leadingWidth: Jarak.sm + Sentuh.minimal,
      leading: adaKembali
          ? Padding(
              padding: const EdgeInsets.only(left: Jarak.sm),
              child: IconButton(
                tooltip: 'Kembali',
                onPressed: onKembali,
                // Tetap 48 di web, yang bawaannya merapatkan tombol.
                visualDensity: VisualDensity.standard,
                constraints: const BoxConstraints(
                  minWidth: Sentuh.minimal,
                  minHeight: Sentuh.minimal,
                ),
                icon: const Icon(Ikon.arrowBack),
              ),
            )
          : null,
      titleSpacing: adaKembali ? Jarak.sm : Jarak.tepiLayar,
      title: onTekanJudul == null
          ? tulisan
          : Semantics(
              button: true,
              child: InkWell(
                onTap: onTekanJudul,
                borderRadius: BorderRadius.circular(Sudut.sm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: Sentuh.minimal),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Jarak.xs,
                    children: [
                      Flexible(child: tulisan),
                      const Icon(Ikon.expandMore),
                    ],
                  ),
                ),
              ),
            ),
      titleTextStyle: Huruf.headlineMd.copyWith(color: Warna.onSurface),
      actionsPadding: const EdgeInsets.only(right: Jarak.tepiLayar),
      actions: [
        for (final (urutan, isi) in kanan.indexed) ...[
          if (urutan > 0) const SizedBox(width: Jarak.sm),
          isi,
        ],
      ],
    );
  }
}

/// Satu tujuan di [MenuBawah].
class TujuanMenu {
  const TujuanMenu({required this.ikon, required this.label, this.angka = 0});

  final IconData ikon;
  final String label;

  /// Angka di atas ikon, misalnya banyaknya data yang menunggu sinkron.
  /// Nilai 0 berarti tidak tampil.
  final int angka;

  static const nelayan = [
    TujuanMenu(ikon: Ikon.home, label: 'Beranda'),
    TujuanMenu(ikon: Ikon.sailing, label: 'Pelayaran'),
    TujuanMenu(ikon: Ikon.setMeal, label: 'Tangkapan'),
    TujuanMenu(ikon: Ikon.editNote, label: 'Catatan'),
    TujuanMenu(ikon: Ikon.sync, label: 'Sinkron'),
  ];

  static const pengelola = [
    TujuanMenu(ikon: Ikon.home, label: 'Beranda'),
    TujuanMenu(ikon: Ikon.sailing, label: 'Pelayaran'),
    TujuanMenu(ikon: Ikon.schedule, label: 'Terlambat'),
    TujuanMenu(ikon: Ikon.barChart, label: 'Laporan'),
    TujuanMenu(ikon: Ikon.directionsBoat, label: 'Kapal'),
  ];
}

/// Menu bawah. Hanya tampilan: tujuan yang aktif dan aksinya diatur dari luar.
class MenuBawah extends StatelessWidget {
  const MenuBawah({
    super.key,
    required this.tujuan,
    required this.aktif,
    required this.onPilih,
  });

  final List<TujuanMenu> tujuan;

  /// Urutan tujuan yang sedang dibuka, mulai dari 0.
  final int aktif;
  final ValueChanged<int> onPilih;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Warna.surfaceContainerLow,
      shape: const Border(top: BorderSide(color: Warna.outlineVariant)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Jarak.xs,
            vertical: Jarak.sm,
          ),
          child: Row(
            children: [
              for (final (urutan, isi) in tujuan.indexed)
                Expanded(
                  child: _TombolMenu(
                    tujuan: isi,
                    aktif: urutan == aktif,
                    onTekan: () => onPilih(urutan),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TombolMenu extends StatelessWidget {
  const _TombolMenu({
    required this.tujuan,
    required this.aktif,
    required this.onTekan,
  });

  final TujuanMenu tujuan;
  final bool aktif;
  final VoidCallback onTekan;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: aktif,
      child: InkWell(
        onTap: onTekan,
        borderRadius: BorderRadius.circular(Sudut.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: Jarak.xs,
            children: [
              Container(
                width: 56,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: aktif ? Warna.secondaryContainer : null,
                  borderRadius: BorderRadius.circular(Sudut.penuh),
                ),
                child: Badge.count(
                  count: tujuan.angka,
                  isLabelVisible: tujuan.angka > 0,
                  child: Icon(
                    tujuan.ikon,
                    size: 24,
                    color: aktif
                        ? Warna.onSecondaryContainer
                        : Warna.onSurfaceVariant,
                  ),
                ),
              ),
              // Huruf boleh membesar sampai selebar tombolnya.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  tujuan.label,
                  maxLines: 1,
                  style: Huruf.labelSm.copyWith(
                    color: aktif ? Warna.onSurface : Warna.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
