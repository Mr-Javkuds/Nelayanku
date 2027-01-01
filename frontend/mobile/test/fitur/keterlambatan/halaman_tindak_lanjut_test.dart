import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/fitur/catatan/catatan.dart';
import 'package:nelayanku/fitur/keterlambatan/halaman_tindak_lanjut.dart';
import 'package:nelayanku/fitur/keterlambatan/keterlambatan.dart';
import 'package:nelayanku/fitur/keterlambatan/layanan_keterlambatan_tiruan.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_keterlambatan.dart';

const _dialog = 'Perbarui estimasi pulang?';
const _ditolak = GalatCatatan('Hak akses tidak mencukupi.');

void main() {
  late List<String> aksi;
  late LayananKeterlambatanPalsu layanan;
  setUp(() {
    aksi = [];
    layanan = LayananKeterlambatanPalsu();
  });

  Future<ProviderContainer> buka(
    WidgetTester tester, {
    String id = idAktif,
    bool terhubung = true,
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) => bukaLayar(
    tester,
    HalamanTindakLanjut(
      id: id,
      onKembali: () => aksi.add('kembali'),
      onPerbaruiEstimasi: aksi.add,
    ),
    (_) => layanan,
    terhubung: terhubung,
    layar: layar,
    skalaHuruf: skalaHuruf,
  );

  final tombol = find.widgetWithText(Tombol, 'Catat tindak lanjut');
  final kolomHasil = find.byType(TextField).first;
  final kolomCatatan = find.byType(TextField).last;

  Future<void> isi(WidgetTester tester) async {
    await tekan(tester, find.text('Telepon'));
    await tester.enterText(kolomHasil, '  Terhubung, kapal di Ambon ');
    await tester.pumpAndSettle();
  }

  testWidgets('cara kontak dan hasil wajib diisi', (tester) async {
    await buka(tester);
    expect(
      find.text('Catatan tidak dapat diubah setelah disimpan.'),
      findsOneWidget,
    );
    await tester.enterText(kolomHasil, '   ');
    await tekan(tester, tombol);

    expect(find.text('Cara kontak wajib dipilih.'), findsOneWidget);
    expect(find.text('Hasil wajib diisi.'), findsOneWidget);
    expect(layanan.diterima, isEmpty);

    // Pesannya hilang begitu kolomnya diisi.
    await isi(tester);
    expect(find.text('Cara kontak wajib dipilih.'), findsNothing);
    expect(find.text('Hasil wajib diisi.'), findsNothing);
  });

  testWidgets('cara kontak Lainnya dikirim sesuai kontrak', (tester) async {
    final wadah = await buka(tester);
    await isi(tester);
    await tekan(tester, find.text('Lainnya'));
    await tekan(tester, tombol);
    expect(layanan.diterima.single.caraKontak, CaraKontak.lainnya);
    final detail = await wadah.read(detailKasusProvider(idAktif).future);
    expect(detail.tindakLanjut.last.caraKontak, 'Lainnya');
  });

  testWidgets('tersimpan, lalu detail dan daftar dimuat ulang', (tester) async {
    final wadah = await buka(tester);
    wadah.listen(daftarKasusProvider(true), (_, _) {});
    await isi(tester);
    await tester.enterText(kolomCatatan, ' Pulang minggu depan ');
    await tekan(tester, tombol);

    expect(layanan.diterima, [
      (
        caraKontak: CaraKontak.telepon,
        hasil: 'Terhubung, kapal di Ambon',
        catatan: 'Pulang minggu depan',
      ),
    ]);
    final detail = await wadah.read(detailKasusProvider(idAktif).future);
    expect(detail.tindakLanjut, hasLength(2));
    expect(detail.tindakLanjut.last.caraKontak, 'Telepon');
    final daftar = await wadah.read(daftarKasusProvider(true).future);
    expect(daftar.single.jumlahTindakLanjut, 2);

    expect(find.text(_dialog), findsOneWidget);
    await tekan(tester, find.text('Nanti'));
    expect(aksi, ['kembali']);
  });

  testWidgets('Perbarui membuka estimasi pelayarannya', (tester) async {
    await buka(tester);
    await isi(tester);
    await tekan(tester, tombol);
    await tekan(tester, find.text('Perbarui'));

    expect(layanan.diterima.single.catatan, isNull);
    expect(aksi, [LayananKeterlambatanTiruan.contoh.first.kasus.idPelayaran]);
  });

  testWidgets('Perbarui tetap bekerja bila detail gagal dimuat ulang', (
    tester,
  ) async {
    await buka(tester);
    await isi(tester);
    layanan.penahanCatat = Completer();
    await tester.tap(tombol);
    await tester.pump();
    layanan
      ..galat = _ditolak
      ..penahanCatat!.complete();
    await tester.pumpAndSettle();

    // Formulir di belakang dialog tidak berganti menjadi pesan galat.
    expect(find.text(_ditolak.pesan), findsNothing);
    expect(tombol, findsOneWidget);
    await tekan(tester, find.text('Perbarui'));
    expect(aksi, hasLength(1));
  });

  testWidgets('kasus yang ditutup tidak menawarkan estimasi baru', (
    tester,
  ) async {
    await buka(tester, id: idDireset);
    await isi(tester);
    await tekan(tester, tombol);

    expect(layanan.diterima, hasLength(1));
    expect(find.text(_dialog), findsNothing);
    expect(find.text('Tindak lanjut tersimpan.'), findsOneWidget);
    expect(aksi, ['kembali']);
  });

  testWidgets('ditolak server: isian tidak hilang dan bisa diulang', (
    tester,
  ) async {
    await buka(tester);
    await isi(tester);
    layanan.galatCatat = const GalatTindakLanjut(
      'Periksa kembali isian Anda.',
      galatCaraKontak: 'Cara kontak tidak sah.',
      galatHasil: 'Hasil tidak sah.',
    );
    await tekan(tester, tombol);
    for (final pesan in [
      'Periksa kembali isian Anda.',
      'Cara kontak tidak sah.',
      'Hasil tidak sah.',
      '  Terhubung, kapal di Ambon ',
    ]) {
      expect(find.text(pesan), findsOneWidget, reason: pesan);
    }

    layanan.galatCatat = _ditolak;
    await tekan(tester, tombol);
    expect(find.text(_ditolak.pesan), findsOneWidget);
    expect(find.text('Hasil tidak sah.'), findsNothing);
    expect(aksi, isEmpty);

    layanan.galatCatat = null;
    await tekan(tester, tombol);
    expect(find.text(_dialog), findsOneWidget);
  });

  testWidgets('tanpa koneksi tidak bisa menyimpan', (tester) async {
    await buka(tester, terhubung: false);
    expect(find.text('Perlu koneksi untuk menyimpan.'), findsOneWidget);
    expect(tester.widget<Tombol>(tombol).onTekan, isNull);
  });

  testWidgets('ketukan ganda hanya mencatat satu kali', (tester) async {
    await buka(tester);
    await isi(tester);
    layanan.penahanCatat = Completer();
    await tester.tap(tombol);
    await tester.tap(tombol, warnIfMissed: false);
    await tester.pump();
    await tester.tap(tombol, warnIfMissed: false);
    layanan.penahanCatat!.complete();
    await tester.pumpAndSettle();
    expect(layanan.diterima, hasLength(1));

    // Selama layarnya belum tertutup, tombol dan isiannya tetap mati.
    await tekan(tester, find.text('Nanti'));
    expect(tester.widget<Tombol>(tombol).onTekan, isNull);
    for (final isian in tester.widgetList<IsianTeks>(find.byType(IsianTeks))) {
      expect(isian.aktif, isFalse, reason: isian.label);
    }
    for (final pilihan in tester.widgetList<PilihanBulat>(
      find.byType(PilihanBulat),
    )) {
      expect(pilihan.onTekan, isNull, reason: pilihan.label);
    }
  });

  testWidgets('kasus tidak ditemukan: tanpa formulir', (tester) async {
    await buka(tester, id: 'tidak-ada');
    expect(find.text('Data tidak ditemukan.'), findsOneWidget);
    expect(tombol, findsNothing);
  });

  testWidgets('ganti akun selama menyimpan: tanpa dialog', (tester) async {
    final wadah = await buka(tester);
    await isi(tester);
    layanan.penahanCatat = Completer();
    await tester.tap(tombol);
    await tester.pump();
    (wadah.read(sesiProvider.notifier) as SesiKontrol).gantiAkun('b');
    layanan.penahanCatat!.complete();
    await tester.pumpAndSettle();

    expect(find.text(_dialog), findsNothing);
    expect(aksi, isEmpty);
  });

  testWidgets('ganti akun saat dialog terbuka: estimasi tidak dibuka', (
    tester,
  ) async {
    final wadah = await buka(tester);
    await isi(tester);
    await tekan(tester, tombol);
    (wadah.read(sesiProvider.notifier) as SesiKontrol).gantiAkun('b');
    layanan.galat = _ditolak;
    await tester.pumpAndSettle();
    // Kasus akun lama tidak ikut tampil di belakang dialog.
    expect(tombol, findsNothing);
    await tekan(tester, find.text('Perbarui'));
    expect(aksi, isEmpty);
  });

  for (final skala in [1.0, 2.0]) {
    testWidgets('muat di layar 320 dengan huruf ${skala}x', (tester) async {
      await buka(tester, layar: const Size(320, 640), skalaHuruf: skala);
      await tekan(tester, tombol);
      expect(tester.takeException(), isNull);
      await isi(tester);
      await tekan(tester, tombol);
      expect(find.text(_dialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('data tiruan ditolak di build rilis', () async {
    final rilis = LayananKeterlambatanTiruan(jeda: Duration.zero, rilis: true);
    await expectLater(
      rilis.catatTindakLanjut(idAktif, (
        caraKontak: CaraKontak.radio,
        hasil: 'Tidak terhubung',
        catatan: null,
      )),
      throwsA(isA<GalatCatatan>()),
    );
  });
}
