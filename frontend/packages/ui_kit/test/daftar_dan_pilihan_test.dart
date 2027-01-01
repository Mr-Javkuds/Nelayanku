import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bantuan.dart';

void main() {
  testWidgets('panah hanya ada di baris yang bisa ditekan', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      KartuDaftar(
        baris: [
          BarisDaftar(judul: 'Tongkol 400 kg', onTekan: () => jumlah++),
          const BarisDaftar(judul: 'Cakalang 1.200 kg', nilai: 'Rp12.000.000'),
        ],
      ),
    );

    expect(find.byIcon(Ikon.chevronRight), findsOneWidget);
    await tester.tap(find.text('Tongkol 400 kg'));
    expect(jumlah, 1);
  });

  testWidgets('warna ikon bisa diganti, lingkarannya tetap abu-abu', (
    tester,
  ) async {
    await pasang(
      tester,
      const KartuDaftar(
        baris: [
          BarisDaftar(judul: 'Solar', ikon: Ikon.localGasStation),
          BarisDaftar(
            judul: 'Cakalang 500 kg',
            ikon: Ikon.setMeal,
            warnaIkon: Warna.primary,
          ),
        ],
      ),
    );

    Color? warna(IconData ikon) => tester.widget<Icon>(find.byIcon(ikon)).color;
    Color? lingkaran(IconData ikon) {
      final wadah = tester.widget<Container>(
        find
            .ancestor(of: find.byIcon(ikon), matching: find.byType(Container))
            .first,
      );
      return (wadah.decoration! as BoxDecoration).color;
    }

    expect(warna(Ikon.localGasStation), Warna.onSurfaceVariant);
    expect(warna(Ikon.setMeal), Warna.primary);
    expect(lingkaran(Ikon.localGasStation), Warna.surfaceContainerHigh);
    expect(lingkaran(Ikon.setMeal), Warna.surfaceContainerHigh);
  });

  testWidgets('judul panjang bisa dibatasi barisnya', (tester) async {
    await pasang(
      tester,
      BarisDaftar(judul: 'Ganti oli dan filter mesin ' * 10, barisJudul: 2),
    );

    // Dua baris judul setinggi 22 ditambah jarak atas dan bawah.
    expect(tester.getSize(find.byType(BarisDaftar)).height, 68);
  });

  testWidgets('daftar dan rekap aman saat huruf dibesarkan', (tester) async {
    await pasang(
      tester,
      Column(
        children: [
          KartuDaftar(
            baris: [
              BarisDaftar(
                judul: 'Tongkol 400 kg',
                keterangan: '20 Des 2026 · Laut Banda',
                ikon: Ikon.setMeal,
                nilai: formatRupiah(12000000),
                onTekan: () {},
              ),
            ],
          ),
          KartuRekap(
            judul: 'Rekap keuangan',
            baris: [
              (label: 'Perbekalan & pembelian', nilai: formatRupiah(-55000000)),
            ],
            total: (label: 'Laba', nilai: formatRupiah(90000000)),
            warnaTotal: Warna.success,
          ),
        ],
      ),
      skalaHuruf: 2,
    );

    expect(tester.takeException(), isNull);
    final total = tester.widget<Text>(find.text('Rp90.000.000'));
    expect(total.style!.color, Warna.success);
    final label = tester.widget<Text>(find.text('Laba'));
    expect(label.style!.fontWeight, FontWeight.w600);
  });

  testWidgets('tab mengirim urutan yang ditekan', (tester) async {
    int? dipilih;
    await pasang(
      tester,
      TabKapsul(
        label: const ['Ringkasan', 'Persinggahan', 'Checklist'],
        aktif: 0,
        onPilih: (urutan) => dipilih = urutan,
      ),
    );

    await tester.tap(find.text('Persinggahan'));

    expect(dipilih, 1);
    expect(tester.getSize(find.byType(TabKapsul)).height, 48);
  });

  testWidgets('tab kapsul bisa membagi rata lebar layar', (tester) async {
    await pasang(
      tester,
      TabKapsul(
        label: const ['Stok', 'Pembelian'],
        aktif: 0,
        penuh: true,
        onPilih: (_) {},
      ),
    );

    final tab = find.descendant(
      of: find.byType(TabKapsul),
      matching: find.byType(InkWell),
    );
    // Lebar layar 390, dikurangi tepi 32 dan jarak antartab 8, dibagi dua.
    expect(tester.getSize(tab.first), const Size(175, 48));
    expect(tester.getSize(tab.last), const Size(175, 48));
  });

  testWidgets('pilihan berjajar mengirim nilainya', (tester) async {
    String? dipilih;
    const opsi = [
      OpsiPilihan('siap', 'Siap', nada: NadaPilihan.sukses),
      OpsiPilihan('belum', 'Belum siap', nada: NadaPilihan.peringatan),
    ];
    await pasang(
      tester,
      PilihanBerjajar(
        opsi: opsi,
        nilai: 'siap',
        onPilih: (nilai) => dipilih = nilai,
      ),
    );
    final terpilih = tester.widget<Text>(find.text('Siap'));
    expect(terpilih.style!.color, Warna.success);
    expect(tester.getSize(find.byType(InkWell).first).height, 48);

    await tester.tap(find.text('Belum siap'));
    expect(dipilih, 'belum');
  });

  testWidgets('pilihan berjajar tanpa aksi hanya bisa dibaca', (tester) async {
    await pasang(
      tester,
      const PilihanBerjajar<int>(
        opsi: [OpsiPilihan(1, 'Siap')],
        nilai: 1,
        onPilih: null,
      ),
    );

    expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
  });

  testWidgets('pilihan bulat cukup besar untuk ditekan', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      PilihanBulat(label: 'Telepon', terpilih: false, onTekan: () => jumlah++),
    );

    await tester.tap(find.text('Telepon'));

    expect(jumlah, 1);
    expect(tester.getSize(find.byType(PilihanBulat)).height, 48);
  });

  testWidgets('pilihan bulat tetap 48 saat huruf dikecilkan', (tester) async {
    await pasang(
      tester,
      PilihanBulat(label: 'Telepon', terpilih: true, onTekan: () {}),
      skalaHuruf: 0.8,
    );

    expect(
      tester.getSize(find.byType(PilihanBulat)).height,
      greaterThanOrEqualTo(Sentuh.minimal),
    );
  });

  testWidgets('sakelar berubah lewat baris maupun sakelarnya', (tester) async {
    final hasil = <bool>[];
    await pasang(
      tester,
      BarisSakelar(judul: 'Pengingat', nyala: true, onUbah: hasil.add),
    );

    await tester.tap(find.text('Pengingat'));
    await tester.tap(find.byType(Switch));

    expect(hasil, [false, false]);
  });

  testWidgets('lencana sinkron yang bisa ditekan setinggi 48', (tester) async {
    var jumlah = 0;
    await pasang(
      tester,
      Align(
        child: LencanaSinkron(KeadaanSinkron.gagal, onTekan: () => jumlah++),
      ),
    );

    await tester.tap(find.text('Gagal sinkron'));

    expect(jumlah, 1);
    expect(tester.getSize(find.byType(InkWell)).height, 48);
  });

  testWidgets('chip label memakai warna nadanya', (tester) async {
    await pasang(
      tester,
      const ChipLabel('stok rendah', nada: NadaLabel.peringatan),
    );

    final teks = tester.widget<Text>(find.text('stok rendah'));
    expect(teks.style!.color, Warna.warning);
  });
}
