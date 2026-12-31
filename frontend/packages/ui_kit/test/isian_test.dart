import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  late TextEditingController controller;

  setUp(() => controller = TextEditingController());
  tearDown(() => controller.dispose());

  Color warnaGaris(WidgetTester tester) {
    final hiasan = tester
        .widget<InputDecorator>(find.byType(InputDecorator))
        .decoration;
    return (hiasan.enabledBorder! as OutlineInputBorder).borderSide.color;
  }

  testWidgets('label wajib diberi bintang dan tinggi kolom 52', (tester) async {
    await pasang(
      tester,
      IsianTeks(label: 'Nama kapal', wajib: true, controller: controller),
    );

    expect(find.text('Nama kapal*'), findsOneWidget);
    expect(tester.getSize(find.byType(TextField)).height, 52);
    expect(
      tester.getTopLeft(find.byType(EditableText)).dx -
          tester.getTopLeft(find.byType(TextField)).dx,
      Jarak.lg,
    );
    expect(warnaGaris(tester), Warna.outlineVariant);
  });

  testWidgets('ikon kanan tidak mengubah tinggi kolom', (tester) async {
    await pasang(
      tester,
      IsianTeks(label: 'Cari', controller: controller, ikonKanan: Ikon.search),
    );

    expect(tester.widget<Icon>(find.byIcon(Ikon.search)).size, 24);
    expect(tester.getSize(find.byType(TextField)).height, 52);
  });

  testWidgets('galat menggantikan bantuan dan garis menjadi merah', (
    tester,
  ) async {
    await pasang(
      tester,
      IsianTeks(
        label: 'Alasan',
        controller: controller,
        bantuan: 'Tulis singkat saja.',
        galat: 'Alasan wajib diisi.',
      ),
    );

    expect(find.text('Alasan wajib diisi.'), findsOneWidget);
    expect(find.text('Tulis singkat saja.'), findsNothing);
    expect(warnaGaris(tester), Warna.error);
  });

  testWidgets('kolom yang tidak aktif tidak bisa diketik', (tester) async {
    await pasang(
      tester,
      IsianTeks(label: 'Nama', controller: controller, aktif: false),
    );

    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });

  testWidgets('batas huruf dihitung dan ditegakkan', (tester) async {
    await pasang(
      tester,
      IsianTeks(
        label: 'Deskripsi',
        controller: controller,
        baris: 3,
        batasHuruf: 5,
      ),
    );

    await tester.enterText(find.byType(TextField), 'Servis mesin');
    await tester.pump();

    expect(controller.text, 'Servi');
    expect(find.text('5/5'), findsOneWidget);
  });

  testWidgets('kolom rupiah memberi titik dan mengirim bilangan bulat', (
    tester,
  ) async {
    int? nilai;
    await pasang(
      tester,
      IsianAngka(
        label: 'Jumlah (Rp)',
        controller: controller,
        onBerubah: (baru) => nilai = baru,
      ),
    );

    await tester.enterText(find.byType(TextField), '11000000');
    expect(controller.text, '11.000.000');
    expect(nilai, 11000000);

    await tester.enterText(find.byType(TextField), '');
    expect(nilai, isNull);
  });

  testWidgets('kolom berat mengirim perseratus kg', (tester) async {
    int? beratX100;
    await pasang(
      tester,
      IsianAngka(
        label: 'Berat (kg)',
        controller: controller,
        desimal: 2,
        onBerubah: (baru) => beratX100 = baru,
      ),
    );

    await tester.enterText(find.byType(TextField), '1234,5');

    expect(controller.text, '1.234,5');
    expect(beratX100, 123450);
  });

  testWidgets('satuan tampil di kanan tanpa mengubah tinggi kolom', (
    tester,
  ) async {
    await pasang(
      tester,
      IsianAngka(label: 'Stok', controller: controller, satuan: 'liter'),
    );

    expect(find.text('liter'), findsOneWidget);
    expect(tester.getSize(find.byType(TextField)).height, 52);
  });

  testWidgets('kata sandi tersembunyi sampai tombol mata ditekan', (
    tester,
  ) async {
    await pasang(
      tester,
      IsianSandi(label: 'Kata sandi', controller: controller),
    );
    bool tersembunyi() =>
        tester.widget<TextField>(find.byType(TextField)).obscureText;

    expect(tersembunyi(), isTrue);
    expect(
      tester.getSize(find.byType(IconButton)).shortestSide,
      greaterThanOrEqualTo(Sentuh.minimal),
    );

    await tester.tap(find.byTooltip('Lihat kata sandi'));
    await tester.pump();
    expect(tersembunyi(), isFalse);
  });

  testWidgets('memilih tanggal', (tester) async {
    DateTime? dipilih;
    await pasang(
      tester,
      IsianTanggal(
        label: 'Tanggal',
        nilai: DateTime(2027, 1, 5),
        palingAwal: DateTime(2027),
        palingAkhir: DateTime(2027, 12, 31),
        onPilih: (baru) => dipilih = baru,
      ),
    );
    expect(find.text('5 Jan 2027'), findsOneWidget);

    await tester.tap(find.text('5 Jan 2027'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(dipilih, DateTime(2027, 1, 20));
  });

  testWidgets('tanggal yang tidak wajib bisa dikosongkan', (tester) async {
    var kosong = 0;
    Widget isian(DateTime? nilai) => IsianTanggal(
      label: 'Jadwal',
      nilai: nilai,
      palingAwal: DateTime(2027),
      palingAkhir: DateTime(2028),
      onPilih: (_) {},
      onKosongkan: () => kosong++,
    );

    await pasang(tester, isian(DateTime(2027, 1, 5)));
    await tester.tap(find.byTooltip('Kosongkan Jadwal'));
    expect(kosong, 1);

    await pasang(tester, isian(null));
    expect(find.byTooltip('Kosongkan Jadwal'), findsNothing);
  });

  testWidgets('batal memilih tanggal tidak mengubah apa pun', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      IsianTanggal(
        label: 'Tanggal',
        nilai: null,
        palingAwal: DateTime(2020),
        palingAkhir: DateTime(2020, 12, 31),
        onPilih: (_) => jumlah++,
      ),
    );

    await tester.tap(find.text('Pilih tanggal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(jumlah, 0);
  });

  testWidgets('tanggal dan jam dipilih berurutan', (tester) async {
    DateTime? dipilih;
    await pasang(
      tester,
      IsianTanggal(
        label: 'Estimasi pulang',
        nilai: DateTime(2027, 1, 5, 7, 45),
        palingAwal: DateTime(2027),
        palingAkhir: DateTime(2027, 12, 31),
        denganJam: true,
        onPilih: (baru) => dipilih = baru,
      ),
    );

    await tester.tap(find.text('5 Jan 2027, 07.45'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    expect(dipilih, isNull);
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(dipilih, DateTime(2027, 1, 5, 7, 45));
  });

  testWidgets('memilih dari daftar', (tester) async {
    String? dipilih;
    await pasang(
      tester,
      IsianPilihan<String>(
        label: 'Jenis ikan',
        nilai: null,
        pilihan: const {'a': 'Cakalang', 'b': 'Tongkol'},
        onPilih: (baru) => dipilih = baru,
      ),
    );

    await tester.tap(find.byType(InputDecorator));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tongkol').last);
    await tester.pumpAndSettle();

    expect(dipilih, 'b');
  });

  testWidgets('nilai yang sudah tidak ada di daftar dianggap kosong', (
    tester,
  ) async {
    await pasang(
      tester,
      IsianPilihan<String>(
        label: 'Jenis ikan',
        nilai: 'terhapus',
        pilihan: const {'a': 'Cakalang'},
        onPilih: (_) {},
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Pilih'), findsOneWidget);
  });

  testWidgets('semua kolom sama tinggi dan aman saat huruf dibesarkan', (
    tester,
  ) async {
    Widget kolom() => Column(
      children: [
        IsianTeks(label: 'Teks', controller: controller),
        IsianSandi(label: 'Sandi', controller: controller),
        IsianTanggal(
          label: 'Tanggal',
          nilai: DateTime(2027, 1, 5),
          palingAwal: DateTime(2027),
          palingAkhir: DateTime(2028),
          onPilih: (_) {},
        ),
        IsianPilihan<int>(
          label: 'Pilihan',
          nilai: 1,
          pilihan: const {1: 'Tanpa pelayaran (biaya umum)'},
          onPilih: (_) {},
        ),
      ],
    );

    await pasang(tester, kolom());
    final tinggi = [
      for (final unsur in find.byType(InputDecorator).evaluate())
        unsur.size!.height,
    ];
    expect(tinggi, [52, 52, 52, 52]);

    await pasang(tester, kolom(), skalaHuruf: 2);
    expect(tester.takeException(), isNull);
  });
}
