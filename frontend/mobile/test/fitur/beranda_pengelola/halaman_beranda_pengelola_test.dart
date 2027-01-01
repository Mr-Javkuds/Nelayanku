import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/fitur/beranda_pengelola/halaman_beranda_pengelola.dart';
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../estimasi/bantuan_estimasi.dart' show tekan;
import '../kapal/bantuan_kapal.dart' show LayananKapalPalsu, idAbadi, idJaya;
import '../pantauan/bantuan_pantauan.dart'
    show LayananPantauanPalsu, LayananUsulanPalsu, idBerlayar;
import 'bantuan_beranda.dart';

void main() {
  late List<Object> aksi;

  setUp(() => aksi = []);

  Future<void> buka(
    WidgetTester tester, {
    LayananPantauanPalsu? pantauan,
    LayananUsulanPalsu? usulan,
    LayananKapalPalsu? kapal,
    bool terhubung = true,
    bool notifikasiDitolak = false,
    Size layar = const Size(390, 844),
    double skalaHuruf = 1,
  }) async {
    await bukaBeranda(
      tester,
      HalamanBerandaPengelola(
        notifikasiDitolak: notifikasiDitolak,
        onPilihTab: aksi.add,
        onIsiProfilKapal: () => aksi.add('profil'),
        onBukaPelayaran: (id) => aksi.add(('pelayaran', id)),
        onPerbaruiEstimasi: (id) => aksi.add(('estimasi', id)),
        onBukaKeterlambatan: (id) => aksi.add('kasus'),
        onBukaAkun: () => aksi.add('akun'),
        onBukaTentang: () => aksi.add('tentang'),
      ),
      pantauan: pantauan,
      usulan: usulan,
      kapal: kapal,
      terhubung: terhubung,
      layar: layar,
      skalaHuruf: skalaHuruf,
    );
    // Pernyataan D05 wajib tampil di semua keadaan.
    expect(find.byType(BannerBatasFungsi), findsOneWidget);
  }

  String waktu(DateTime utc) => formatTanggalJam(utc.toLocal());

  LayananKapalPalsu duaKapal({bool jaya = false, bool abadi = false}) =>
      LayananKapalPalsu(
        kapal: [
          buatKapal(idJaya, 'KM Jaya', terlambat: jaya),
          buatKapal(idAbadi, 'KM Abadi', terlambat: abadi),
        ],
      );

  testWidgets('ringkasan pelayaran aktif', (tester) async {
    await buka(tester);
    final diterima = waktu(DateTime.utc(2026, 12, 21, 0, 45));

    expect(
      find.text(
        'Pagi, Budi Hartono · data terakhir ${diterima.split(', ').last}',
      ),
      findsOneWidget,
    );
    expect(find.text('Estimasi pulang 28 Des 2026 · H-7'), findsOneWidget);
    expect(
      find.text('Penjualan Cakalang 500 kg di Pelabuhan Ambon.'),
      findsOneWidget,
    );
    expect(find.text('Data terakhir diterima $diterima'), findsOneWidget);
    expect(find.text('Pelabuhan Ambon, tiba 12 Des 2026'), findsOneWidget);
    expect(find.text('Keuangan · sementara'), findsOneWidget);
    expect(find.text('Rp90.000.000'), findsOneWidget);
    expect(find.byType(BannerPesan), findsNothing);
    expect(find.textContaining('Belum ada data baru'), findsNothing);
  });

  testWidgets('kartu dan tombol membuka layar lain', (tester) async {
    await buka(tester);
    await tekan(tester, find.text('Pelayaran PLY-2026-014'));
    await tekan(tester, find.text('Persinggahan terakhir'));
    await tekan(tester, find.text('Perbarui estimasi'));
    await tester.tap(find.text('Laporan'));

    expect(aksi, [
      ('pelayaran', idBerlayar),
      ('pelayaran', idBerlayar),
      ('estimasi', idBerlayar),
      3,
    ]);
  });

  testWidgets('terlambat beserta lamanya', (tester) async {
    await buka(tester, pantauan: buatTerlambat(), kapal: duaKapal(jaya: true));

    expect(
      find.text('Pagi, Budi Hartono · 1 pelayaran terlambat'),
      findsOneWidget,
    );
    expect(
      find.text('Terlambat 36 hari dari estimasi (15 Nov 2026).'),
      findsOneWidget,
    );
    expect(find.text('Belum ada data baru sejak 39 hari.'), findsOneWidget);
    expect(find.textContaining('kapal lain'), findsNothing);
    expect(find.widgetWithText(Badge, '1'), findsOneWidget);

    await tekan(tester, find.text('Lihat detail'));
    expect(aksi, ['kasus']);
  });

  testWidgets('kapal lain terlambat', (tester) async {
    await buka(tester, kapal: duaKapal(abadi: true));
    expect(find.text('1 kapal lain terlambat'), findsOneWidget);
    expect(find.textContaining('data terakhir'), findsOneWidget);

    await tekan(tester, find.text('Lihat'));
    expect(aksi, [2]);
  });

  testWidgets('dua kapal terlambat: kapal ini tidak dihitung lagi', (
    tester,
  ) async {
    await buka(
      tester,
      pantauan: buatTerlambat(),
      kapal: duaKapal(jaya: true, abadi: true),
    );
    expect(find.textContaining('2 pelayaran terlambat'), findsOneWidget);
    expect(find.text('1 kapal lain terlambat'), findsOneWidget);
  });

  testWidgets('memilih kapal tanpa pelayaran aktif', (tester) async {
    await buka(tester);
    await tekan(tester, find.text('KM Sinar Laut Jaya'));
    await tekan(tester, find.text('KM Sinar Laut Abadi'));

    expect(
      find.text('Pagi, Budi Hartono · belum ada pelayaran'),
      findsOneWidget,
    );
    expect(find.text('Belum ada pelayaran aktif'), findsOneWidget);
    expect(find.text('Pelayaran dibuka oleh nelayan.'), findsOneWidget);
    expect(find.byType(Tombol), findsNothing);
  });

  testWidgets('satu kapal: judulnya nama kapal tanpa pilihan', (tester) async {
    await buka(
      tester,
      kapal: LayananKapalPalsu(kapal: [buatKapal(idJaya, 'KM Jaya')]),
    );
    expect(find.text('KM Jaya'), findsOneWidget);
    expect(find.byIcon(Ikon.expandMore), findsNothing);
  });

  testWidgets('belum punya kapal', (tester) async {
    await buka(tester, kapal: LayananKapalPalsu(kapal: []));
    expect(
      find.text('Pagi, Budi Hartono · lengkapi profil kapal'),
      findsOneWidget,
    );
    await tekan(tester, find.text('Isi profil kapal'));
    expect(aksi, ['profil']);
  });

  testWidgets('izin notifikasi ditolak', (tester) async {
    await buka(tester, notifikasiDitolak: true);
    expect(
      find.text('Aktifkan notifikasi untuk menerima kabar keterlambatan.'),
      findsOneWidget,
    );
  });

  testWidgets('tidak ada koneksi', (tester) async {
    await buka(tester, terhubung: false);
    expect(
      find.text('Tidak ada koneksi. Menampilkan data terakhir yang tersimpan.'),
      findsOneWidget,
    );
    expect(find.textContaining('· offline · data terakhir'), findsOneWidget);
  });

  testWidgets('menu akun dan tentang', (tester) async {
    await buka(tester);
    await tekan(tester, find.byIcon(Ikon.moreVert));
    await tekan(tester, find.text('Akun saya'));
    await tekan(tester, find.byIcon(Ikon.moreVert));
    await tekan(tester, find.text('Tentang'));
    expect(aksi, ['akun', 'tentang']);
  });

  testWidgets('rugi dan data yang perlu dicek', (tester) async {
    await buka(
      tester,
      usulan: LayananUsulanPalsu()
        ..angka = (
          pendapatan: 1000000,
          biayaOperasional: 3000000,
          biayaPerawatan: 0,
          labaRugi: -2000000,
          biayaUmum: 0,
          isFinal: false,
          perluDicek: true,
        ),
    );
    expect(find.text('Rugi'), findsOneWidget);
    expect(find.text('−Rp2.000.000'), findsOneWidget);
    expect(find.textContaining('Data perlu dicek'), findsOneWidget);
  });

  testWidgets('gagal dimuat bisa dicoba lagi', (tester) async {
    final pantauan = LayananPantauanPalsu()
      ..galat = const GalatCatatan('Server sedang sibuk.');
    await buka(tester, pantauan: pantauan);
    expect(find.text('Server sedang sibuk.'), findsOneWidget);

    pantauan.galat = null;
    await tekan(tester, find.text('Coba lagi'));
    expect(find.text('Pelayaran PLY-2026-014'), findsOneWidget);
  });

  testWidgets('aman di layar kecil dengan huruf dibesarkan', (tester) async {
    await buka(
      tester,
      pantauan: buatTerlambat(),
      kapal: duaKapal(jaya: true, abadi: true),
      terhubung: false,
      notifikasiDitolak: true,
      layar: const Size(360, 640),
      skalaHuruf: 2,
    );
    expect(tester.takeException(), isNull);

    await tekan(tester, find.byIcon(Ikon.moreVert));
    expect(find.text('Akun saya'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
