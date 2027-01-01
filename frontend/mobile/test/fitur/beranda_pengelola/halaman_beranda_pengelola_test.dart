import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/koneksi_provider.dart' show cekKoneksiProvider;
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/beranda_pengelola/beranda_pengelola.dart';
import 'package:nelayanku/fitur/beranda_pengelola/halaman_beranda_pengelola.dart';
import 'package:nelayanku/fitur/estimasi/estimasi.dart';
import 'package:nelayanku/fitur/kapal/kapal.dart' show layananKapalProvider;
import 'package:nelayanku/fitur/pantauan/pantauan.dart';
import 'package:ui_kit/ui_kit.dart';

import '../estimasi/bantuan_estimasi.dart' show tekan, tungguMuat;
import '../kapal/bantuan_kapal.dart' show LayananKapalPalsu, idAbadi, idJaya;
import '../pantauan/bantuan_pantauan.dart'
    show LayananPantauanPalsu, LayananUsulanPalsu, idBerlayar, sekarang;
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

  testWidgets('ganti akun: pilihan kapal dan data akun lama dibersihkan', (
    tester,
  ) async {
    final tunda = Completer<List<KapalSaya>>();
    final kapal = _KapalTunda([
      buatKapal(idJaya, 'KM Akun Lama', terlambat: true),
      buatKapal(idAbadi, 'KM Cadangan'),
    ]);
    final wadah = ProviderContainer(
      overrides: [
        sesiProvider.overrideWith(_SesiUbah.new),
        layananKapalProvider.overrideWithValue(kapal),
        layananPantauanProvider.overrideWithValue(LayananPantauanPalsu()),
        layananPantauanUsulanProvider.overrideWithValue(LayananUsulanPalsu()),
        adaKoneksiProvider.overrideWithValue(true),
        sekarangProvider.overrideWithValue(() => sekarang),
      ],
    );
    addTearDown(wadah.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: wadah,
        child: MaterialApp(
          theme: temaTerang(),
          home: HalamanBerandaPengelola(
            onPilihTab: (_) {},
            onIsiProfilKapal: () {},
            onBukaPelayaran: (_) {},
            onPerbaruiEstimasi: (_) {},
            onBukaKeterlambatan: (_) {},
            onBukaAkun: () {},
            onBukaTentang: () {},
          ),
        ),
      ),
    );
    await tungguMuat(tester);
    expect(find.text('KM Akun Lama'), findsOneWidget);
    expect(find.byIcon(Ikon.expandMore), findsOneWidget);
    expect(find.text('Pelayaran PLY-2026-014'), findsOneWidget);
    expect(find.widgetWithText(Badge, '1'), findsOneWidget);

    wadah.read(idKapalPilihanProvider.notifier).pilih(idAbadi);
    await tungguMuat(tester);
    expect(wadah.read(idKapalPilihanProvider), idAbadi);
    expect(find.text('KM Cadangan'), findsOneWidget);

    kapal.tunda = tunda;
    (wadah.read(sesiProvider.notifier) as _SesiUbah).ganti('u2', 'Akun Baru');
    await tester.pump();
    // Pilihan kapal langsung kosong dan data akun lama tidak tampil saat memuat.
    expect(wadah.read(idKapalPilihanProvider), isNull);
    expect(find.text('KM Akun Lama'), findsNothing);
    expect(find.text('KM Cadangan'), findsNothing);
    expect(find.byIcon(Ikon.expandMore), findsNothing);
    expect(find.text('Pelayaran PLY-2026-014'), findsNothing);
    expect(find.widgetWithText(Badge, '1'), findsNothing);
    expect(find.byType(KeadaanMemuat), findsOneWidget);

    tunda.completeError(const GalatCatatan('Gagal memuat daftar kapal.'));
    await tungguMuat(tester);
    // Saat AsyncError membawa nilai lama, data akun lama tetap tidak tampil.
    expect(find.text('KM Akun Lama'), findsNothing);
    expect(find.text('KM Cadangan'), findsNothing);
    expect(find.byIcon(Ikon.expandMore), findsNothing);
    expect(find.text('Pelayaran PLY-2026-014'), findsNothing);
    expect(find.widgetWithText(Badge, '1'), findsNothing);
    expect(find.text('Gagal memuat daftar kapal.'), findsOneWidget);

    kapal.tunda = null;
    kapal.gantiDaftar = [
      buatKapal(idJaya, 'KM Akun Baru 1'),
      buatKapal(idAbadi, 'KM Akun Baru 2'),
    ];
    await tekan(tester, find.text('Coba lagi'));
    expect(wadah.read(idKapalPilihanProvider), isNull);
    expect(find.text('KM Akun Baru 1'), findsOneWidget);
    expect(find.text('KM Akun Lama'), findsNothing);
    expect(find.text('KM Cadangan'), findsNothing);
  });

  testWidgets('beranda memuat ulang/galat tidak tampilkan isi akun lama', (
    tester,
  ) async {
    final pantauan = _PantauanTunda();
    await buka(tester, pantauan: pantauan);
    expect(find.text('Pelayaran PLY-2026-014'), findsOneWidget);

    final wadah = ProviderScope.containerOf(
      tester.element(find.byType(HalamanBerandaPengelola)),
    );
    final tunda = Completer<HalamanPelayaran>();
    pantauan.tunda = tunda;
    wadah.invalidate(berandaPengelolaProvider(idJaya));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('Pelayaran PLY-2026-014'), findsNothing);
    expect(find.byType(KeadaanMemuat), findsOneWidget);

    tunda.completeError(const GalatCatatan('Gagal memuat beranda.'));
    await tungguMuat(tester);
    expect(find.text('Pelayaran PLY-2026-014'), findsNothing);
    expect(find.text('Gagal memuat beranda.'), findsOneWidget);
  });

  testWidgets('banner koneksi dicek ulang lewat Coba lagi dan saat resume', (
    tester,
  ) async {
    const pesanOffline =
        'Tidak ada koneksi. Menampilkan data terakhir yang tersimpan.';
    var online = false;
    var jumlahCek = 0;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sesiProvider.overrideWith(_SesiUbah.new),
          layananKapalProvider.overrideWithValue(LayananKapalPalsu()),
          layananPantauanProvider.overrideWithValue(LayananPantauanPalsu()),
          layananPantauanUsulanProvider.overrideWithValue(LayananUsulanPalsu()),
          sekarangProvider.overrideWithValue(() => sekarang),
          cekKoneksiProvider.overrideWithValue(() async {
            jumlahCek++;
            return online;
          }),
        ],
        child: MaterialApp(
          theme: temaTerang(),
          home: HalamanBerandaPengelola(
            onPilihTab: (_) {},
            onIsiProfilKapal: () {},
            onBukaPelayaran: (_) {},
            onPerbaruiEstimasi: (_) {},
            onBukaKeterlambatan: (_) {},
            onBukaAkun: () {},
            onBukaTentang: () {},
          ),
        ),
      ),
    );
    await tungguMuat(tester);
    expect(jumlahCek, 1);
    expect(find.text(pesanOffline), findsOneWidget);

    // Server masih mati saat "Coba lagi" ditekan: banner tetap tampil.
    await tekan(tester, find.text('Coba lagi'));
    expect(jumlahCek, 2);
    expect(find.text(pesanOffline), findsOneWidget);

    // Server pulih saat "Coba lagi" ditekan: banner hilang.
    online = true;
    await tekan(tester, find.text('Coba lagi'));
    expect(jumlahCek, 3);
    expect(find.text(pesanOffline), findsNothing);

    // Aplikasi dibuka kembali (resume) saat server mati lagi: banner muncul.
    online = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tungguMuat(tester);
    expect(jumlahCek, 4);
    expect(find.text(pesanOffline), findsOneWidget);

    // Aplikasi dibuka kembali saat server pulih: banner hilang.
    online = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tungguMuat(tester);
    expect(jumlahCek, 5);
    expect(find.text(pesanOffline), findsNothing);
  });
}

class _SesiUbah extends SesiNotifier {
  @override
  Sesi? build() => Sesi(
    token: 't1',
    peran: Peran.pengelola,
    idPengguna: 'u1',
    namaLengkap: 'Budi Hartono',
    kedaluwarsa: DateTime.utc(2028),
  );

  void ganti(String id, String nama) => state = Sesi(
    token: 't2',
    peran: Peran.pengelola,
    idPengguna: id,
    namaLengkap: nama,
    kedaluwarsa: DateTime.utc(2028),
  );
}

class _KapalTunda extends LayananKapalPalsu {
  _KapalTunda(List<KapalSaya> kapal) : super(kapal: kapal);
  Completer<List<KapalSaya>>? tunda;
  List<KapalSaya>? gantiDaftar;

  @override
  Future<List<KapalSaya>> daftar() =>
      tunda?.future ??
      (gantiDaftar != null ? Future.value(gantiDaftar!) : super.daftar());
}

class _PantauanTunda extends LayananPantauanPalsu {
  Completer<HalamanPelayaran>? tunda;

  @override
  Future<HalamanPelayaran> daftar(String idKapal, {String? kursor}) =>
      tunda?.future ?? super.daftar(idKapal, kursor: kursor);
}
