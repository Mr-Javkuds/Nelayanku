import 'package:flutter/widgets.dart';

import 'huruf.dart';
import 'ikon.dart';
import 'ukuran.dart';
import 'warna.dart';

/// Satu tahap di [GarisTahap]. [keterangan] misalnya tanggalnya.
typedef Tahap = ({String label, String? keterangan, bool tercapai});

/// Beberapa tahap berurutan, misalnya notifikasi keterlambatan yang sudah dan
/// belum terbit. Bersusun ke bawah bila huruf di HP dibesarkan.
class GarisTahap extends StatelessWidget {
  const GarisTahap({super.key, required this.tahap});

  final List<Tahap> tahap;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(10) > 13) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Jarak.sm,
        children: [
          for (final satu in tahap)
            _Bacaan(
              satu,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Jarak.sm,
                children: [
                  _Bulatan(satu.tercapai),
                  Expanded(child: _Tulisan(satu, tengah: false)),
                ],
              ),
            ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (urutan, satu) in tahap.indexed)
          Expanded(
            child: _Bacaan(
              satu,
              child: Column(
                spacing: Jarak.xs,
                children: [
                  Row(
                    children: [
                      _Garis(tampil: urutan > 0, tercapai: satu.tercapai),
                      _Bulatan(satu.tercapai),
                      _Garis(
                        tampil: urutan < tahap.length - 1,
                        tercapai:
                            urutan < tahap.length - 1 &&
                            tahap[urutan + 1].tercapai,
                      ),
                    ],
                  ),
                  _Tulisan(satu, tengah: true),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Warna dan tanda centang tidak terbaca pembaca layar, jadi disebutkan.
class _Bacaan extends StatelessWidget {
  const _Bacaan(this.tahap, {required this.child});

  final Tahap tahap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: [
        tahap.label,
        tahap.tercapai ? 'sudah' : 'belum',
        ?tahap.keterangan,
      ].join(', '),
      excludeSemantics: true,
      child: child,
    );
  }
}

class _Bulatan extends StatelessWidget {
  const _Bulatan(this.tercapai);

  final bool tercapai;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: tercapai ? Warna.warning : Warna.surfaceContainerLowest,
        shape: BoxShape.circle,
        border: tercapai ? null : Border.all(color: Warna.outline, width: 2),
      ),
      child: tercapai
          ? const Icon(Ikon.check, size: 16, color: Warna.onWarning)
          : null,
    );
  }
}

class _Garis extends StatelessWidget {
  const _Garis({required this.tampil, required this.tercapai});

  final bool tampil;
  final bool tercapai;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SizedBox(
        height: 2,
        child: tampil
            ? ColoredBox(color: tercapai ? Warna.warning : Warna.outlineVariant)
            : null,
      ),
    );
  }
}

class _Tulisan extends StatelessWidget {
  const _Tulisan(this.tahap, {required this.tengah});

  final Tahap tahap;
  final bool tengah;

  @override
  Widget build(BuildContext context) {
    final (:label, :keterangan, :tercapai) = tahap;
    final rata = tengah ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: tengah
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: rata,
          style: Huruf.labelLg.copyWith(
            color: tercapai ? Warna.warning : Warna.onSurfaceVariant,
          ),
        ),
        if (keterangan != null)
          Text(
            keterangan,
            textAlign: rata,
            style: Huruf.bodySm.copyWith(color: Warna.onSurfaceVariant),
          ),
      ],
    );
  }
}
