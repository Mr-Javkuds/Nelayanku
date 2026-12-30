import 'package:material_ui/material_ui.dart';

import 'ukuran.dart';
import 'warna.dart';

/// Kartu putih datar bergaris tepi. Bisa ditekan bila [onTekan] diisi.
class Kartu extends StatelessWidget {
  const Kartu({
    super.key,
    required this.child,
    this.onTekan,
    this.jarakDalam = const EdgeInsets.all(Jarak.lg),
  });

  final Widget child;
  final VoidCallback? onTekan;
  final EdgeInsetsGeometry jarakDalam;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Warna.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sudut.md),
        side: const BorderSide(color: Warna.outlineVariant),
      ),
      child: InkWell(
        onTap: onTekan,
        child: Padding(padding: jarakDalam, child: child),
      ),
    );
  }
}
