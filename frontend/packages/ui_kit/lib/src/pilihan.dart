import 'package:material_ui/material_ui.dart';

import 'daftar.dart';
import 'huruf.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Deretan tab berbentuk kapsul yang bisa digeser ke samping.
class TabKapsul extends StatelessWidget {
  const TabKapsul({
    super.key,
    required this.label,
    required this.aktif,
    required this.onPilih,
    this.penuh = false,
  });

  final List<String> label;

  /// Urutan tab yang terbuka, mulai dari 0.
  final int aktif;
  final ValueChanged<int> onPilih;

  /// Membagi rata lebar layar, untuk dua atau tiga tab pendek.
  final bool penuh;

  @override
  Widget build(BuildContext context) {
    final baris = Row(
      spacing: Jarak.sm,
      children: [
        for (final (urutan, isi) in label.indexed)
          if (penuh) Expanded(child: _tab(urutan, isi)) else _tab(urutan, isi),
      ],
    );
    if (penuh) return baris;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: baris,
    );
  }

  Widget _tab(int urutan, String isi) {
    final terbuka = urutan == aktif;
    final tulisan = Text(
      isi,
      style: Huruf.labelLg.copyWith(
        color: terbuka ? Warna.onPrimary : Warna.onSurfaceVariant,
      ),
    );

    return Semantics(
      button: true,
      selected: terbuka,
      child: Material(
        color: terbuka ? Warna.primary : Warna.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(
          side: terbuka
              ? BorderSide.none
              : const BorderSide(color: Warna.outlineVariant),
        ),
        child: InkWell(
          onTap: () => onPilih(urutan),
          child: Container(
            constraints: const BoxConstraints(minHeight: Sentuh.minimal),
            padding: const EdgeInsets.symmetric(horizontal: Jarak.lg),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              // Huruf boleh membesar sampai selebar tabnya.
              child: penuh
                  ? FittedBox(fit: BoxFit.scaleDown, child: tulisan)
                  : tulisan,
            ),
          ),
        ),
      ),
    );
  }
}

enum NadaPilihan {
  utama(Warna.primary, Warna.onPrimary),
  sukses(Warna.successContainer, Warna.success),
  peringatan(Warna.warningContainer, Warna.warning),
  netral(Warna.secondaryContainer, Warna.onSecondaryContainer);

  const NadaPilihan(this.latar, this.tulisan);

  final Color latar;
  final Color tulisan;
}

/// Satu pilihan di [PilihanBerjajar]. [nada] adalah warnanya saat terpilih.
class OpsiPilihan<T> {
  const OpsiPilihan(this.nilai, this.label, {this.nada = NadaPilihan.utama});

  final T nilai;
  final String label;
  final NadaPilihan nada;
}

/// Dua atau tiga pilihan pendek dalam satu kapsul, misalnya Siap, Belum siap,
/// dan Dikecualikan.
class PilihanBerjajar<T> extends StatelessWidget {
  const PilihanBerjajar({
    super.key,
    required this.opsi,
    required this.nilai,
    required this.onPilih,
  });

  final List<OpsiPilihan<T>> opsi;

  /// Kosong berarti belum ada yang dipilih.
  final T? nilai;

  /// Bila kosong, pilihan hanya bisa dibaca.
  final ValueChanged<T>? onPilih;

  @override
  Widget build(BuildContext context) {
    final onPilih = this.onPilih;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Material(
        color: Warna.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: const StadiumBorder(
          side: BorderSide(color: Warna.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Row(
            children: [
              for (final isi in opsi)
                Semantics(
                  button: true,
                  selected: isi.nilai == nilai,
                  child: InkWell(
                    onTap: onPilih == null ? null : () => onPilih(isi.nilai),
                    customBorder: const StadiumBorder(),
                    // Kapsulnya setinggi 40, area tekannya 48.
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: Jarak.xs,
                      ),
                      child: _kapsul(isi, terpilih: isi.nilai == nilai),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kapsul(OpsiPilihan<T> isi, {required bool terpilih}) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: Jarak.md),
      decoration: BoxDecoration(
        color: terpilih ? isi.nada.latar : null,
        borderRadius: BorderRadius.circular(Sudut.penuh),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          isi.label,
          style: Huruf.labelLg.copyWith(
            color: terpilih ? isi.nada.tulisan : Warna.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Satu pilihan bulat. Susun beberapa untuk satu pertanyaan.
class PilihanBulat extends StatelessWidget {
  const PilihanBulat({
    super.key,
    required this.label,
    required this.terpilih,
    required this.onTekan,
  });

  final String label;
  final bool terpilih;
  final VoidCallback? onTekan;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: terpilih,
      enabled: onTekan != null,
      child: InkWell(
        onTap: onTekan,
        borderRadius: BorderRadius.circular(Sudut.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Sentuh.minimal),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Jarak.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Jarak.md,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: terpilih ? Warna.primary : Warna.outline,
                      width: 2,
                    ),
                  ),
                  child: terpilih
                      ? const DecoratedBox(
                          decoration: BoxDecoration(
                            color: Warna.primary,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox.square(dimension: 10),
                        )
                      : null,
                ),
                Flexible(child: Text(label, style: Huruf.bodyLg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Baris dengan sakelar di kanan. Menekan barisnya sama dengan menggeser
/// sakelarnya.
class BarisSakelar extends StatelessWidget {
  const BarisSakelar({
    super.key,
    required this.judul,
    this.keterangan,
    required this.nyala,
    required this.onUbah,
  });

  final String judul;
  final String? keterangan;
  final bool nyala;
  final ValueChanged<bool>? onUbah;

  @override
  Widget build(BuildContext context) {
    final onUbah = this.onUbah;

    return MergeSemantics(
      child: InkWell(
        onTap: onUbah == null ? null : () => onUbah(!nyala),
        child: BarisDaftar(
          judul: judul,
          keterangan: keterangan,
          kanan: Switch(value: nyala, onChanged: onUbah),
        ),
      ),
    );
  }
}
