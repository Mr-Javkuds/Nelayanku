import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/sesi_provider.dart';
import 'package:nelayanku/data/sesi.dart';
import 'package:nelayanku/fitur/hasil/hasil.dart';
import 'package:nelayanku/fitur/hasil/lembar_jenis_ikan.dart';

import '../biaya/bantuan_biaya.dart' show kolom, tekan;
import 'layanan_hasil_tiruan.dart';

Sesi _sesi(String id) => Sesi(
  token: 't-$id',
  peran: Peran.nelayan,
  idPengguna: id,
  namaLengkap: 'Pengguna $id',
  idKapal: 'k-$id',
  kedaluwarsa: DateTime.utc(2100),
);

class _SesiBerganti extends SesiNotifier {
  _SesiBerganti(this._awal);
  final Sesi? _awal;

  @override
  Sesi? build() => _awal;

  void ganti(Sesi? baru) => state = baru;
}

void main() {
  testWidgets('nama dan keterangan disimpan, lembar mengembalikan id', (
    tester,
  ) async {
    final layanan = LayananHasilTiruan();
    String? hasil;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [layananHasilProvider.overrideWithValue(layanan)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async =>
                    hasil = await tampilkanJenisIkanBaru(context),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Sarden');
    await tester.enterText(find.byType(TextField).at(1), 'Lokal');
    await tester.tap(find.text('Tambah jenis ikan'));
    await tester.pumpAndSettle();
    expect(hasil, isNotNull);
  });

  testWidgets('nama kosong atau kembar ditolak, lembar tetap terbuka', (
    tester,
  ) async {
    final layanan = LayananHasilTiruan();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [layananHasilProvider.overrideWithValue(layanan)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => tampilkanJenisIkanBaru(context),
              child: const Text('buka'),
            ),
          ),
        ),
      ),
    );
    await tekan(tester, find.text('buka'));
    final tambah = find.text('Tambah jenis ikan');

    await tester.enterText(kolom('Nama ikan'), '  ');
    await tekan(tester, tambah);
    expect(
      find.text('Nama jenis ikan wajib diisi (maks. 80 karakter).'),
      findsOneWidget,
    );

    // Tongkol sudah ada di isi contoh, huruf besarnya tidak dibedakan.
    await tester.enterText(kolom('Nama ikan'), 'tongkol');
    await tekan(tester, tambah);
    expect(find.text('Jenis ikan sudah ada.'), findsOneWidget);
    expect(tambah, findsOneWidget);
    expect((await layanan.muat()).jenis, hasLength(2));
  });

  testWidgets('ubah dan hapus jenis ikan dari daftar di lembar', (
    tester,
  ) async {
    final layanan = LayananHasilTiruan();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [layananHasilProvider.overrideWithValue(layanan)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => tampilkanJenisIkanBaru(context),
              child: const Text('buka'),
            ),
          ),
        ),
      ),
    );
    await tekan(tester, find.text('buka'));

    // Ubah Cakalang: duplikat ditolak, lalu nama baru tersimpan.
    await tekan(tester, find.byTooltip('Ubah Cakalang'));
    expect(find.text('Ubah jenis ikan'), findsOneWidget);
    await tester.enterText(kolom('Nama ikan'), 'TONGKOL');
    await tekan(tester, find.text('Simpan'));
    expect(find.text('Jenis ikan sudah ada.'), findsOneWidget);

    await tester.enterText(kolom('Nama ikan'), 'Cakalang Muda');
    await tester.enterText(kolom('Keterangan'), 'Segar');
    await tekan(tester, find.text('Simpan'));
    expect(find.text('Cakalang Muda'), findsOneWidget);
    expect(find.text('Segar'), findsOneWidget);
    expect(find.text('Jenis ikan baru'), findsOneWidget);

    // Tongkol sudah dipakai tangkapan, jadi ditolak; Cakalang Muda terhapus.
    await tekan(tester, find.byTooltip('Hapus Tongkol'));
    await tekan(tester, find.text('Hapus'));
    expect(
      find.text('Tongkol sudah dipakai dan tidak bisa dihapus.'),
      findsOneWidget,
    );
    expect(find.text('Tongkol'), findsOneWidget);

    await tekan(tester, find.byTooltip('Hapus Cakalang Muda'));
    await tekan(tester, find.text('Hapus'));
    expect(find.text('Cakalang Muda'), findsNothing);
    expect((await layanan.muat()).jenis.map((j) => j.namaIkan), ['Tongkol']);
  });

  testWidgets(
    'ganti akun saat form atau dialog hapus terbuka membatalkan aksi',
    (tester) async {
      final layanan = LayananHasilTiruan();
      final sesi = _SesiBerganti(_sesi('u1'));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sesiProvider.overrideWith(() => sesi),
            layananHasilProvider.overrideWithValue(layanan),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => tampilkanJenisIkanBaru(context),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      );

      // Ganti akun saat form terbuka: lembar tertutup dan tidak ada perubahan.
      await tekan(tester, find.text('buka'));
      await tester.enterText(kolom('Nama ikan'), 'Layang');
      sesi.ganti(_sesi('u2'));
      await tester.pumpAndSettle();
      expect(find.text('Jenis ikan baru'), findsNothing);
      expect((await layanan.muat()).jenis, hasLength(2));

      // Ganti akun saat dialog hapus terbuka: konfirmasi tidak menghapus data.
      await tekan(tester, find.text('buka'));
      await tekan(tester, find.byTooltip('Hapus Cakalang'));
      expect(find.text('Hapus jenis ikan?'), findsOneWidget);
      sesi.ganti(_sesi('u3'));
      await tester.pumpAndSettle();
      await tekan(tester, find.text('Hapus'));
      expect(find.text('Jenis ikan baru'), findsNothing);
      expect(
        (await layanan.muat()).jenis.map((j) => j.namaIkan),
        contains('Cakalang'),
      );

      // Sesi baru walau idPengguna sama tidak identik: simpan dibatalkan.
      await tekan(tester, find.text('buka'));
      await tester.enterText(kolom('Nama ikan'), 'Layang');
      sesi.ganti(_sesi('u3'));
      await tester.pump();
      await tekan(tester, find.text('Tambah jenis ikan'));
      expect(find.text('Jenis ikan baru'), findsNothing);
      expect((await layanan.muat()).jenis, hasLength(2));
    },
  );
}
