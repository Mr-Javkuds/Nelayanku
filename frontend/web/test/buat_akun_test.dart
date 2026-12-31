import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku_web/app/alamat.dart';
import 'package:nelayanku_web/data/akun.dart';
import 'package:nelayanku_web/data/galat.dart';
import 'package:nelayanku_web/fitur/akun/halaman_buat_akun.dart';
import 'package:nelayanku_web/fitur/akun/halaman_daftar_akun.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

const _bahariMulya = 'KM Bahari Mulya – Wati Lestari';
const _sinarLautJaya = 'KM Sinar Laut Jaya – Budi Hartono';

void main() {
  late LayananAkunPalsu akun;

  setUp(() => akun = LayananAkunPalsu());

  Finder kolom(String label) {
    return find.descendant(
      of: find.byWidgetPredicate(
        (widget) => switch (widget) {
          IsianTeks(label: final isi) ||
          IsianSandi(label: final isi) => isi == label,
          _ => false,
        },
      ),
      matching: find.byType(TextField),
    );
  }

  Future<void> isi(
    WidgetTester tester, {
    String namaPengguna = 'andi.nakhoda',
    String namaLengkap = 'Andi Saputra',
    String sandi = 'sandi contoh',
  }) async {
    await tester.enterText(kolom('Nama pengguna'), namaPengguna);
    await tester.enterText(kolom('Nama lengkap'), namaLengkap);
    await tester.enterText(kolom('Kata sandi awal'), sandi);
  }

  Future<void> tekan(WidgetTester tester, String label) async {
    final tombol = find.widgetWithText(Tombol, label);
    await tester.ensureVisible(tombol);
    await tester.tap(tombol);
    await tester.pumpAndSettle();
  }

  Future<void> pilihPeran(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(PilihanBulat, label));
    await tester.pumpAndSettle();
  }

  testWidgets('dibuka dari daftar akun dan bisa dibatalkan', (tester) async {
    await bukaAlamat(tester, akun, ruteAkun);
    await tekan(tester, 'Buat akun');
    expect(find.byType(HalamanBuatAkun), findsOneWidget);

    await tekan(tester, 'Batal');
    expect(find.byType(HalamanDaftarAkun), findsOneWidget);
    expect(akun.akunTerkirim, isEmpty);
  });

  testWidgets('kapal hanya tampil untuk Nelayan', (tester) async {
    await bukaAlamat(tester, akun, ruteBuatAkun);
    expect(find.text('Kapal*'), findsOneWidget);
    expect(find.text('Satu kapal satu akun nelayan aktif.'), findsOneWidget);
    expect(find.widgetWithText(PilihanBulat, 'Admin'), findsNothing);

    await pilihPeran(tester, 'Pengelola');
    expect(find.text('Kapal*'), findsNothing);
  });

  testWidgets('isian kosong ditolak sebelum dikirim', (tester) async {
    const galat = [
      'Nama pengguna wajib diisi.',
      'Nama lengkap wajib diisi.',
      'Kata sandi minimal 8 karakter.',
      'Pilih kapal untuk akun nelayan.',
    ];
    await bukaAlamat(tester, akun, ruteBuatAkun);
    await tekan(tester, 'Simpan');
    for (final pesan in galat) {
      expect(find.text(pesan), findsOneWidget, reason: pesan);
    }

    // Hanya pesan di kolom yang diubah yang hilang.
    await tester.enterText(kolom('Nama lengkap'), 'Andi');
    await tester.pumpAndSettle();
    expect(find.text(galat[1]), findsNothing);
    expect(find.text(galat[0]), findsOneWidget);

    await isi(tester, sandi: 'a' * 73);
    await tekan(tester, 'Simpan');
    expect(find.text('Kata sandi terlalu panjang.'), findsOneWidget);
    expect(akun.akunTerkirim, isEmpty);
  });

  testWidgets('akun Nelayan tersimpan dan tampil di daftar', (tester) async {
    await bukaAlamat(tester, akun, ruteBuatAkun);
    await isi(tester, namaPengguna: ' andi.nakhoda ', namaLengkap: ' Andi ');
    await pilihKapal(tester, _bahariMulya);
    await tekan(tester, 'Simpan');

    expect(akun.akunTerkirim, [
      (
        namaPengguna: 'andi.nakhoda',
        namaLengkap: 'Andi',
        sandiAwal: 'sandi contoh',
        peran: Peran.nelayan,
        idKapal: '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1003',
      ),
    ]);
    expect(find.byType(HalamanDaftarAkun), findsOneWidget);
    expect(find.text('Akun andi.nakhoda dibuat.'), findsOneWidget);
    expect(find.text('andi.nakhoda'), findsOneWidget);
    expect(find.text('KM Bahari Mulya'), findsOneWidget);
  });

  testWidgets('akun Pengelola dikirim tanpa kapal', (tester) async {
    await bukaAlamat(tester, akun, ruteBuatAkun);
    await isi(tester, namaPengguna: 'agus.pengelola');
    await pilihKapal(tester, _bahariMulya);
    await pilihPeran(tester, 'Pengelola');
    await tekan(tester, 'Simpan');

    expect(akun.akunTerkirim.single.peran, Peran.pengelola);
    expect(akun.akunTerkirim.single.idKapal, isNull);
    expect(find.text('Akun agus.pengelola dibuat.'), findsOneWidget);
  });

  testWidgets('nama pengguna yang sudah dipakai', (tester) async {
    const pesan = 'Nama pengguna sudah dipakai.';
    await bukaAlamat(tester, akun, ruteBuatAkun);
    await isi(tester, namaPengguna: 'budi.pengelola');
    await pilihPeran(tester, 'Pengelola');
    await tekan(tester, 'Simpan');
    expect(find.text(pesan), findsOneWidget);
    expect(find.byType(BannerPesan), findsNothing);

    await tester.enterText(kolom('Nama pengguna'), 'agus.pengelola');
    await tester.pumpAndSettle();
    expect(find.text(pesan), findsNothing);
    await tekan(tester, 'Simpan');
    expect(find.text('Akun agus.pengelola dibuat.'), findsOneWidget);
  });

  testWidgets('kapal yang sudah punya nelayan aktif', (tester) async {
    const pesan =
        'Kapal ini sudah punya akun nelayan. Nonaktifkan akun lama dulu.';
    await bukaAlamat(tester, akun, ruteBuatAkun);
    await isi(tester);
    await pilihKapal(tester, _sinarLautJaya);
    await tekan(tester, 'Simpan');
    expect(find.text(pesan), findsOneWidget);

    await pilihKapal(tester, _bahariMulya);
    expect(find.text(pesan), findsNothing);
  });

  testWidgets('gangguan server tidak menghapus isian', (tester) async {
    await bukaAlamat(tester, akun, ruteBuatAkun);
    await isi(tester);
    await pilihKapal(tester, _bahariMulya);
    akun.galat = const FormatException('koneksi putus');
    await tekan(tester, 'Simpan');
    expect(find.text(GalatLayanan.gangguan.pesan), findsOneWidget);

    akun.galat = null;
    await tekan(tester, 'Simpan');
    expect(find.text('Akun andi.nakhoda dibuat.'), findsOneWidget);
  });

  testWidgets('isian terkunci dan tidak terkirim dua kali', (tester) async {
    final penahan = Completer<void>();
    akun.tunggu = penahan.future;
    await bukaAlamat(tester, akun, ruteBuatAkun);
    await isi(tester);
    await pilihKapal(tester, _bahariMulya);
    final simpan = find.widgetWithText(Tombol, 'Simpan');
    await tester.ensureVisible(simpan);
    await tester.tap(simpan);
    await tester.pump();

    for (final isian in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(isian.enabled, isFalse);
    }
    await tester.tap(simpan, warnIfMissed: false);
    await tester.pump();
    expect(akun.akunTerkirim, hasLength(1));

    penahan.complete();
    await tester.pumpAndSettle();
    expect(find.byType(HalamanDaftarAkun), findsOneWidget);
  });

  testWidgets('daftar kapal gagal dimuat: Simpan mati untuk Nelayan', (
    tester,
  ) async {
    bool simpanAktif() =>
        tester.widget<Tombol>(find.widgetWithText(Tombol, 'Simpan')).onTekan !=
        null;

    akun.galat = const FormatException('koneksi putus');
    await bukaAlamat(tester, akun, ruteBuatAkun);
    expect(find.text(GalatLayanan.gangguan.pesan), findsOneWidget);
    expect(simpanAktif(), isFalse);

    // Enter juga tidak boleh mengirim.
    await isi(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(akun.akunTerkirim, isEmpty);
    expect(find.text('Pilih kapal untuk akun nelayan.'), findsNothing);

    await pilihPeran(tester, 'Pengelola');
    expect(simpanAktif(), isTrue);

    await pilihPeran(tester, 'Nelayan');
    akun.galat = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Kapal*'), findsOneWidget);
    expect(simpanAktif(), isTrue);
  });

  testWidgets('aman di layar sempit dengan huruf dibesarkan', (tester) async {
    await bukaAlamat(
      tester,
      akun,
      ruteBuatAkun,
      layar: const Size(800, 600),
      skalaHuruf: 1.5,
    );

    expect(find.text('Peran*'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
