import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku_web/app/alamat.dart';
import 'package:nelayanku_web/data/galat.dart';
import 'package:nelayanku_web/fitur/akun/halaman_daftar_akun.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

const _budi = '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2001';
const _sutrisno = '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2002';
const _admin = '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2005';
const _joko = '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2004';
const _rudi = '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2006';

void main() {
  late LayananAkunPalsu akun;

  setUp(() => akun = LayananAkunPalsu());

  Future<void> buka(WidgetTester tester, String id) {
    return bukaAlamat(tester, akun, ruteDetailAkun(id));
  }

  Future<void> tekan(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(Tombol, label));
    await tester.pumpAndSettle();
  }

  Future<void> isiSandi(WidgetTester tester, String sandi, String ulang) async {
    final kolom = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(kolom.first, sandi);
    await tester.enterText(kolom.last, ulang);
    await tekan(tester, 'Simpan');
  }

  testWidgets('akun Nelayan menampilkan kapal dan tiga tindakan', (
    tester,
  ) async {
    await buka(tester, _sutrisno);

    expect(find.text('Sutrisno'), findsOneWidget);
    expect(find.text('KM Sinar Laut Jaya'), findsOneWidget);
    expect(find.text('0 kali'), findsOneWidget);
    for (final label in [
      'Reset kata sandi',
      'Ubah tautan kapal',
      'Nonaktifkan akun',
    ]) {
      expect(find.widgetWithText(Tombol, label), findsOneWidget, reason: label);
    }
  });

  testWidgets('akun Pengelola tanpa tombol tautan kapal', (tester) async {
    await buka(tester, _budi);

    expect(find.text('Reset kata sandi'), findsOneWidget);
    expect(find.text('Ubah tautan kapal'), findsNothing);
  });

  testWidgets('akun nonaktif hanya bisa diaktifkan', (tester) async {
    await buka(tester, _joko);

    expect(find.text('Akun nonaktif. Akun tidak dapat login.'), findsOneWidget);
    expect(find.widgetWithText(Tombol, 'Aktifkan akun'), findsOneWidget);
    expect(find.text('Reset kata sandi'), findsNothing);
    expect(find.text('Nonaktifkan akun'), findsNothing);
  });

  testWidgets('akun terkunci terbuka setelah sandinya direset', (tester) async {
    await buka(tester, _rudi);
    expect(
      find.text('Terkunci hingga 09.45 setelah 5 kali gagal login.'),
      findsOneWidget,
    );
    expect(find.text('21 Des 2026, 09.45'), findsOneWidget);

    await tekan(tester, 'Buka kunci & reset sandi');
    await isiSandi(tester, 'sandi contoh', 'sandi contoh');

    expect(akun.perubahan, ['reset sandi contoh']);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Kata sandi rudi.pengelola direset.'), findsOneWidget);
    expect(find.byType(BannerPesan), findsNothing);
    expect(find.text('Reset kata sandi'), findsOneWidget);
  });

  testWidgets('sandi pendek, kepanjangan, atau ulangannya beda tidak dikirim', (
    tester,
  ) async {
    await buka(tester, _sutrisno);
    await tekan(tester, 'Reset kata sandi');

    await isiSandi(tester, '1234567', '1234567');
    expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);

    final panjang = 'a' * 73;
    await isiSandi(tester, panjang, panjang);
    expect(find.text('Kata sandi minimal 8 karakter.'), findsNothing);
    expect(find.text('Kata sandi terlalu panjang.'), findsOneWidget);

    await isiSandi(tester, '12345678', '12345679');
    expect(find.text('Kata sandi terlalu panjang.'), findsNothing);
    expect(find.text('Isinya belum sama dengan sandi baru.'), findsOneWidget);
    expect(akun.perubahan, isEmpty);
  });

  testWidgets('penolakan server tampil di dialog dan isian tidak hilang', (
    tester,
  ) async {
    await buka(tester, _sutrisno);
    await tekan(tester, 'Reset kata sandi');
    akun.galat = GalatLayanan.gangguan;
    await isiSandi(tester, 'sandi contoh', 'sandi contoh');

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text(GalatLayanan.gangguan.pesan), findsOneWidget);

    akun.galat = null;
    await tekan(tester, 'Simpan');
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('sandi tidak bisa diubah selama sedang disimpan', (tester) async {
    await buka(tester, _sutrisno);
    await tekan(tester, 'Reset kata sandi');
    final penahan = Completer<void>();
    akun.tunggu = penahan.future;
    final kolom = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(kolom.first, 'sandi contoh');
    await tester.enterText(kolom.last, 'sandi contoh');
    await tester.tap(find.widgetWithText(Tombol, 'Simpan'));
    await tester.pump();

    for (final isian in tester.widgetList<TextField>(kolom)) {
      expect(isian.enabled, isFalse);
    }

    penahan.complete();
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  group('ubah tautan kapal', () {
    Future<void> pilih(WidgetTester tester, String kapal) async {
      await tester.tap(
        find.descendant(
          of: find.byType(IsianPilihan<String>),
          matching: find.byType(InputDecorator),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(kapal).last);
      await tester.pumpAndSettle();
    }

    testWidgets('berhasil memindahkan ke kapal lain', (tester) async {
      await buka(tester, _sutrisno);
      await tekan(tester, 'Ubah tautan kapal');
      expect(
        find.text('Akun sutrisno.nakhoda · saat ini KM Sinar Laut Jaya'),
        findsOneWidget,
      );

      await tekan(tester, 'Simpan');
      expect(find.text('Pilih kapal untuk akun nelayan.'), findsOneWidget);
      expect(akun.perubahan, isEmpty);

      await pilih(tester, 'KM Bahari Mulya – Wati Lestari');
      expect(
        find.text('Kapal ini belum punya akun nelayan aktif.'),
        findsOneWidget,
      );
      await tekan(tester, 'Simpan');

      expect(find.byType(Dialog), findsNothing);
      expect(find.text('KM Bahari Mulya'), findsOneWidget);
    });

    testWidgets('penolakan server tampil di kolom kapal', (tester) async {
      const pesan =
          'Kapal ini sudah punya akun nelayan. Nonaktifkan akun lama dulu.';
      await buka(tester, _sutrisno);
      await tekan(tester, 'Ubah tautan kapal');
      await pilih(tester, 'KM Bahari Mulya – Wati Lestari');
      akun.galat = const GalatLayanan(
        kode: 'KAPAL_SUDAH_PUNYA_NELAYAN',
        pesan: pesan,
        kolom: {'id_kapal': pesan},
      );
      await tekan(tester, 'Simpan');

      expect(find.text(pesan), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);
    });
  });

  testWidgets('nonaktifkan dibatalkan tidak mengubah apa pun', (tester) async {
    await buka(tester, _sutrisno);
    await tekan(tester, 'Nonaktifkan akun');
    expect(find.text('Nonaktifkan sutrisno.nakhoda?'), findsOneWidget);
    await tekan(tester, 'Batal');

    expect(akun.perubahan, isEmpty);
    expect(find.text('Nonaktifkan akun'), findsOneWidget);
  });

  testWidgets('nonaktifkan yang disetujui mengubah status', (tester) async {
    await buka(tester, _sutrisno);
    await tekan(tester, 'Nonaktifkan akun');
    await tekan(tester, 'Nonaktifkan');

    expect(akun.perubahan, ['nonaktifkan']);
    expect(find.text('Akun nonaktif. Akun tidak dapat login.'), findsOneWidget);
    expect(find.text('Akun sutrisno.nakhoda dinonaktifkan.'), findsOneWidget);

    await tekan(tester, 'Aktifkan akun');
    expect(akun.perubahan, ['nonaktifkan', 'aktifkan']);
    expect(find.widgetWithText(Tombol, 'Nonaktifkan akun'), findsOneWidget);
  });

  testWidgets('gagal diaktifkan bila kapalnya sudah punya nelayan aktif', (
    tester,
  ) async {
    await buka(tester, _joko);
    await tekan(tester, 'Aktifkan akun');

    expect(
      find.text(
        'Kapal ini sudah punya akun nelayan. Nonaktifkan akun lama dulu.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(Tombol, 'Aktifkan akun'), findsOneWidget);
  });

  testWidgets('akun Admin tidak punya tindakan', (tester) async {
    await buka(tester, _admin);

    expect(find.text('Informasi akun'), findsOneWidget);
    expect(find.text('Tindakan'), findsNothing);
    expect(find.text('Reset kata sandi'), findsNothing);
    expect(find.text('Nonaktifkan akun'), findsNothing);
  });

  testWidgets('nonaktifkan yang gagal memberi pesan', (tester) async {
    await buka(tester, _sutrisno);
    await tekan(tester, 'Nonaktifkan akun');
    akun.galat = const FormatException('koneksi putus');
    await tekan(tester, 'Nonaktifkan');

    expect(find.text(GalatLayanan.gangguan.pesan), findsOneWidget);
    expect(find.text('Nonaktifkan akun'), findsOneWidget);
  });

  testWidgets('akun yang tidak ada memberi pesan dan bisa kembali', (
    tester,
  ) async {
    await buka(tester, 'tidak-ada');
    expect(find.text('Data tidak ditemukan.'), findsOneWidget);

    // Tulisan pertama ada di menu samping, yang kedua di jejak halaman.
    await tester.tap(find.text('Akun').last);
    await tester.pumpAndSettle();
    expect(find.byType(HalamanDaftarAkun), findsOneWidget);
  });
}
