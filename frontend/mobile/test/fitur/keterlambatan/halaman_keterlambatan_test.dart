import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/fitur/catatan/catatan.dart';
import 'package:nelayanku/fitur/keterlambatan/halaman_detail_keterlambatan.dart';
import 'package:nelayanku/fitur/keterlambatan/halaman_keterlambatan.dart';
import 'package:nelayanku/fitur/keterlambatan/keterlambatan.dart';
import 'package:nelayanku/fitur/pantauan/layanan_pantauan_tiruan.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan_keterlambatan.dart';

const _judul = 'KM Sinar Laut Jaya · PLY-2026-014';
const _batasFungsi =
    'Penanda ini bersifat administratif, bukan deteksi keadaan darurat.';
const _batasAman = 'Waktu kepulangan melebihi batas aman selama 3 bulan.';

class _Tertahan extends LayananKeterlambatanPalsu {
  _Tertahan(this.penahan);

  final Completer<Never> penahan;

  @override
  Future<HalamanKasus> daftar({required bool aktif, String? kursor}) =>
      penahan.future;

  @override
  Future<DetailKasus> detail(String idKasus) => penahan.future;
}

void main() {
  late List<String> aksi;
  setUp(() => aksi = []);

  Widget daftar() => HalamanKeterlambatan(onPilihTab: (_) {}, onBuka: aksi.add);

  Widget detail({String id = idAktif, bool bisaCatat = true}) =>
      HalamanDetailKeterlambatan(
        id: id,
        onKembali: () => aksi.add('kembali'),
        onPerbaruiEstimasi: aksi.add,
        onCatatTindakLanjut: bisaCatat ? () => aksi.add('catat') : null,
      );

  group('daftar', () {
    testWidgets('kasus aktif menurut contoh 36 hari', (tester) async {
      await bukaLayar(tester, daftar(), (_) => LayananKeterlambatanPalsu());

      expect(find.text(_judul), findsOneWidget);
      expect(find.text('Estimasi 15 Nov 2026'), findsOneWidget);
      expect(find.text('Terlambat 36 hari'), findsOneWidget);
      expect(find.byIcon(Ikon.check), findsNWidgets(2));
      expect(
        find.text('1 tindak lanjut · terakhir 16 Des 2026'),
        findsOneWidget,
      );
      expect(find.textContaining('Direset'), findsNothing);

      await tekan(tester, find.text(_judul));
      expect(aksi, [idAktif]);
    });

    testWidgets('tab riwayat berisi kasus yang ditutup', (tester) async {
      await bukaLayar(tester, daftar(), (_) => LayananKeterlambatanPalsu());
      await tekan(tester, find.text('Riwayat'));

      expect(find.text('Direset 2 Okt 2026'), findsOneWidget);
      expect(find.text('Selesai 28 Mei 2026'), findsOneWidget);
      expect(find.text('Terlambat 36 hari'), findsNothing);
    });

    testWidgets('kasus baru yang belum ditindaklanjuti', (tester) async {
      await bukaLayar(
        tester,
        daftar(),
        (_) => LayananKeterlambatanPalsu(kasus: [buatKasus(hariTerlambat: 0)]),
      );

      expect(find.text('Terlambat kurang dari 1 hari'), findsOneWidget);
      expect(find.byIcon(Ikon.check), findsNothing);
      expect(
        tester.widget<Text>(find.text('Belum ada tindak lanjut')).style!.color,
        Warna.warning,
      );
    });

    testWidgets('tanpa kasus', (tester) async {
      await bukaLayar(
        tester,
        daftar(),
        (_) => LayananKeterlambatanPalsu(kasus: const []),
      );
      expect(find.text('Tidak ada keterlambatan.'), findsOneWidget);
      await tekan(tester, find.text('Riwayat'));
      expect(find.text('Belum ada riwayat keterlambatan.'), findsOneWidget);
    });
  });

  group('detail', () {
    testWidgets('isi menurut contoh 36 hari', (tester) async {
      await bukaLayar(tester, detail(), (_) => LayananKeterlambatanPalsu());
      String waktu(DateTime utc) => formatTanggalJam(utc.toLocal());

      for (final tulisan in [
        'Terlambat 36 hari',
        'dari estimasi 15 Nov 2026',
        '29 Nov 2026',
        '14 Jan 2027',
        '“Tangkapan belum cukup, lanjut ke perairan Maluku.”',
        'Persinggahan terakhir: Pelabuhan Ambon, tiba 12 Nov 2026',
        'Data terakhir diterima ${waktu(DateTime.utc(2026, 11, 12, 11, 20))}',
        '30 Sep 2026 → 15 Nov 2026',
        'Estimasi awal: 30 Sep 2026',
        'Tidak terhubung',
        '${waktu(DateTime.utc(2026, 12, 16, 2))} · Radio · Budi Hartono',
        _batasFungsi,
      ]) {
        expect(find.text(tulisan), findsOneWidget, reason: tulisan);
      }
      expect(find.text(_batasAman), findsNothing);
      // Tindak lanjut tidak dapat diubah atau dihapus (N06).
      expect(find.textContaining(RegExp('Ubah|Hapus')), findsNothing);

      await tekan(tester, find.text('Catat tindak lanjut'));
      await tekan(tester, find.text('Perbarui estimasi'));
      await tester.tap(find.byTooltip('Kembali'));
      expect(aksi, [
        'catat',
        LayananPantauanTiruan.contoh.first.pelayaran.id,
        'kembali',
      ]);
    });

    testWidgets('batas 3 bulan', (tester) async {
      await bukaLayar(
        tester,
        detail(),
        (_) => LayananKeterlambatanPalsu(
          kasus: [
            buatKasus(
              hariTerlambat: 90,
              ambang: [
                for (final hari in [14, 30, 60, 90])
                  (hari: hari, dikirimPada: DateTime.utc(2027, 2, 13, 5)),
              ],
            ),
          ],
        ),
      );
      expect(find.text(_batasAman), findsOneWidget);
      expect(find.byIcon(Ikon.check), findsNWidgets(4));
    });

    testWidgets('data yang belum ada', (tester) async {
      await bukaLayar(
        tester,
        detail(bisaCatat: false),
        (_) => LayananKeterlambatanPalsu(kasus: [buatKasus(hariTerlambat: 89)]),
      );
      expect(find.text('Belum ada alasan keterlambatan.'), findsOneWidget);
      expect(find.text('Belum ada persinggahan.'), findsOneWidget);
      expect(find.text('Belum ada data dari HP nelayan'), findsOneWidget);
      expect(find.text('Belum ada tindak lanjut.'), findsOneWidget);
      expect(find.text(_batasAman), findsNothing);
      expect(
        tester
            .widget<Tombol>(find.widgetWithText(Tombol, 'Catat tindak lanjut'))
            .onTekan,
        isNull,
      );
    });

    testWidgets('kasus yang ditutup tidak bisa diperbarui estimasinya', (
      tester,
    ) async {
      await bukaLayar(
        tester,
        detail(id: idDireset),
        (_) => LayananKeterlambatanPalsu(),
      );
      expect(find.text('Direset 2 Okt 2026'), findsOneWidget);
      expect(find.text('Perbarui estimasi'), findsNothing);
      expect(find.text(_batasFungsi), findsOneWidget);
    });

    testWidgets('kasus tidak ditemukan', (tester) async {
      await bukaLayar(
        tester,
        detail(id: 'tidak-ada'),
        (_) => LayananKeterlambatanPalsu(),
      );
      expect(find.text('Data tidak ditemukan.'), findsOneWidget);
    });
  });

  for (final (nama, buat) in [('daftar', daftar), ('detail', detail)]) {
    testWidgets('$nama: gagal dimuat lalu dicoba lagi', (tester) async {
      final layanan = LayananKeterlambatanPalsu()
        ..galat = const GalatCatatan('Hak akses tidak mencukupi.');
      await bukaLayar(tester, buat(), (_) => layanan);
      expect(find.text('Hak akses tidak mencukupi.'), findsOneWidget);

      layanan.galat = StateError('rusak');
      await tekan(tester, find.text('Coba lagi'));
      expect(find.text('Terjadi gangguan. Coba lagi nanti.'), findsOneWidget);

      layanan.galat = null;
      await tekan(tester, find.text('Coba lagi'));
      expect(find.text(_judul), findsOneWidget);
    });

    testWidgets('$nama: data akun lama hilang setelah ganti akun', (
      tester,
    ) async {
      final penahan = Completer<Never>();
      final wadah = await bukaLayar(
        tester,
        buat(),
        (id) => id == 'a' ? LayananKeterlambatanPalsu() : _Tertahan(penahan),
      );
      expect(find.text(_judul), findsOneWidget);

      (wadah.read(sesiProvider.notifier) as SesiKontrol).gantiAkun('b');
      await tester.pump();
      expect(find.text(_judul), findsNothing);
      expect(find.byType(KeadaanMemuat), findsOneWidget);

      penahan.completeError(const GalatCatatan('Hak akses tidak mencukupi.'));
      await tester.pumpAndSettle();
      expect(find.text(_judul), findsNothing);
      expect(find.text('Hak akses tidak mencukupi.'), findsOneWidget);
    });

    for (final skala in [1.0, 2.0]) {
      testWidgets('$nama: muat di layar 320 dengan huruf ${skala}x', (
        tester,
      ) async {
        await bukaLayar(
          tester,
          buat(),
          (_) => LayananKeterlambatanPalsu(),
          layar: const Size(320, 640),
          skalaHuruf: skala,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
