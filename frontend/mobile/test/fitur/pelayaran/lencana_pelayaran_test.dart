import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/database_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/checklist/checklist.dart';
import 'package:nelayanku/fitur/checklist/halaman_checklist.dart';
import 'package:nelayanku/fitur/pelayaran/halaman_buka_pelayaran.dart';
import 'package:ui_kit/ui_kit.dart';

class _SesiTetap extends SesiNotifier {
  _SesiTetap(this._idKapal);

  final String? _idKapal;

  @override
  Sesi? build() => Sesi(
    token: 'token',
    peran: Peran.nelayan,
    idPengguna: 'u1',
    namaLengkap: 'Sutrisno',
    idKapal: _idKapal,
    kedaluwarsa: DateTime.utc(2028),
  );
}

void main() {
  void abaikan() {}

  final pelayaran = DataPelayaran(
    idLokal: 'p1',
    idKapal: 'k1',
    status: 'Persiapan',
    denganPengecualian: false,
    tglRencanaBerangkat: '2027-01-05',
    estimasiPulang: DateTime.utc(2027, 1, 10),
    terlambat: false,
  );
  final layar = <String, Widget>{
    'buka pelayaran': HalamanBukaPelayaran(onKembali: abaikan),
    'checklist': HalamanChecklist(idLokalPelayaran: 'p1', onKembali: abaikan),
  };

  Future<void> buka(
    WidgetTester tester,
    Widget halaman, {
    required int menunggu,
    String? idKapal = 'k1',
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isiSinkronProvider.overrideWith(
            (_) => Stream.value((
              belumTerkirim: {if (menunggu > 0) EntitasSinkron.biaya: menunggu},
              perluDiperbaiki: const [],
              bisaDibuang: const {},
            )),
          ),
          sesiProvider.overrideWith(() => _SesiTetap(idKapal)),
          pelayaranChecklistProvider('p1')
              .overrideWith((_) => Stream.value(pelayaran)),
          itemChecklistProvider('p1')
              .overrideWith((_) => Stream.value(const [])),
        ],
        child: MaterialApp(theme: temaTerang(), home: halaman),
      ),
    );
    await tester.pump();
  }

  final lencana = find.descendant(
    of: find.byType(BarAtas),
    matching: find.text('3 menunggu'),
  );

  layar.forEach((nama, halaman) {
    testWidgets('$nama menampilkan lencana saat ada data menunggu', (
      tester,
    ) async {
      await buka(tester, halaman, menunggu: 3);
      expect(lencana, findsOneWidget);
    });

    testWidgets('$nama tidak menampilkan lencana saat antrean kosong', (
      tester,
    ) async {
      await buka(tester, halaman, menunggu: 0);
      expect(find.byType(LencanaSinkron), findsNothing);
    });
  });

  testWidgets('buka pelayaran tanpa kapal tetap menampilkan lencana', (
    tester,
  ) async {
    await buka(tester, layar['buka pelayaran']!, menunggu: 3, idKapal: null);
    expect(lencana, findsOneWidget);
  });
}
