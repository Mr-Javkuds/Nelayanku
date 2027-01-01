import 'package:api_client/api_client.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nelayanku/app/aplikasi.dart';
import 'package:nelayanku/app/klien_sinkron_dummy.dart';
import 'package:nelayanku/app/peran.dart';
import 'package:nelayanku/app/rute.dart';
import 'package:nelayanku/data/database_lokal.dart';
import 'package:nelayanku/data/tabel_antrean_sinkron.dart';
import 'package:nelayanku/fitur/biaya/biaya.dart';

import '../fitur/biaya/bantuan_biaya.dart' show buatBiaya, kolom, tekan;
import '../fitur/pelayaran/bantuan_pelayaran.dart';

/// Server tiruan yang menolak biaya sebesar Rp100.
class _KlienMenolak extends KlienSinkronDummy {
  final terkirim = <Map<String, dynamic>>[];

  @override
  Future<List<api.HasilOperasi>> kirimPerubahan(
    List<Map<String, dynamic>> operasi, {
    String? token,
  }) async {
    terkirim.addAll(operasi);
    return [
      for (final o in operasi)
        if ((o['data'] as Map)['jumlah'] == 100)
          api.HasilOperasi(
            idOperasi: o['id_operasi'] as String,
            hasil: api.StatusOperasi.ditolak,
            kode: 'ISIAN_TIDAK_SAH',
            pesan: 'Jumlah terlalu kecil.',
            dataServer: null,
          )
        else
          ...await super.kirimPerubahan([o]),
    ];
  }
}

ItemAntreanSinkron _item(
  EntitasSinkron entitas, [
  OperasiSinkron operasi = OperasiSinkron.ubah,
]) => ItemAntreanSinkron(
  nomorUrut: 1,
  idOperasi: 'op',
  entitas: entitas,
  operasi: operasi,
  idLokal: 'x',
  data: '{"id_lokal_pelayaran":"p1"}',
  waktuPerubahan: DateTime.utc(2027),
  status: StatusSinkron.ditolak,
);

void main() {
  test('tiap jenis data membuka layarnya', () {
    const alamat = {
      EntitasSinkron.biaya: '/nelayan/biaya/x',
      EntitasSinkron.pembelian: '/nelayan/pembelian/x',
      EntitasSinkron.perbekalan: '/nelayan/perbekalan/x',
      EntitasSinkron.perawatan: '/nelayan/perawatan/x',
      EntitasSinkron.tangkapan: '/nelayan/tangkapan',
      EntitasSinkron.penjualan: '/nelayan/tangkapan',
      EntitasSinkron.jenisIkan: '/nelayan/tangkapan',
      EntitasSinkron.checklist: '/nelayan/pelayaran/p1/checklist',
    };
    for (final jenis in EntitasSinkron.values) {
      // Pelayaran, estimasi, dan persinggahan tidak punya layar ubah.
      expect(ruteUbah(_item(jenis)), alamat[jenis], reason: jenis.nilai);
      expect(ruteUbah(_item(jenis, OperasiSinkron.buat)), alamat[jenis]);
      expect(ruteUbah(_item(jenis, OperasiSinkron.hapus)), isNull);
    }
  });

  testWidgets('biaya ditolak, diubah dari daftar, lalu terkirim', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({});
    final klien = _KlienMenolak();
    final wadah = buatWadah(klien: klien);
    await wadah
        .read(layananBiayaProvider)
        .catat(buatBiaya('', jumlah: 100).isian);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: wadah, child: const Aplikasi()),
    );
    wadah.read(peranProvider.notifier).ubah(Peran.nelayan);
    wadah.read(ruterProvider).go('/nelayan/sinkron');
    await tester.pumpAndSettle();

    await tekan(tester, find.text('Jumlah terlalu kecil.'));
    await tester.enterText(kolom('Jumlah (Rp)'), '5000');
    await tekan(tester, find.text('Simpan'));

    // Kembali ke Sinkron: barisnya hilang dan isi barunya sudah terkirim.
    expect(find.text('Semua data sudah terkirim.'), findsOneWidget);
    expect(find.text('Perlu diperbaiki'), findsNothing);
    final [ditolak, buat, ...] = klien.terkirim;
    expect(buat['operasi'], 'buat');
    expect(buat['id_lokal'], ditolak['id_lokal']);
    expect(buat['id_operasi'], isNot(ditolak['id_operasi']));
    expect((buat['data'] as Map)['jumlah'], 5000);
    await tutupLayar(tester, wadah);
  });
}
