import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('jadwal ambang dari estimasi 15 November 2026 (D09)', () {
    final estimasi = DateTime.utc(2026, 11, 15, 5);
    expect(
      [for (final hari in ambangKeterlambatan) jadwalAmbang(estimasi, hari)],
      [
        DateTime.utc(2026, 11, 29, 5),
        DateTime.utc(2026, 12, 15, 5),
        DateTime.utc(2027, 1, 14, 5),
        DateTime.utc(2027, 2, 13, 5),
      ],
    );
  });
}
