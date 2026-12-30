import 'package:flutter/services.dart';

const _bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Contoh: `5 Jan 2027`.
///
/// Waktu dari server memakai UTC, jadi panggil `toLocal()` lebih dulu.
String formatTanggal(DateTime waktu) {
  return '${waktu.day} ${_bulan[waktu.month - 1]} ${waktu.year}';
}

/// Contoh: `5 Jan 2027, 05.00`.
String formatTanggalJam(DateTime waktu) {
  final jam = waktu.hour.toString().padLeft(2, '0');
  final menit = waktu.minute.toString().padLeft(2, '0');
  return '${formatTanggal(waktu)}, $jam.$menit';
}

/// Contoh: `Rp148.500.000`, atau `−Rp5.000.000` untuk rugi.
String formatRupiah(int rupiah) {
  return '${rupiah < 0 ? '−' : ''}Rp${formatAngka(rupiah.abs())}';
}

/// Menulis bilangan bulat dengan titik ribuan.
///
/// [desimal] adalah banyaknya angka di belakang koma yang ikut tersimpan di
/// [nilai]. Berat disimpan dalam perseratus kg, jadi `formatAngka(123450,
/// desimal: 2)` menghasilkan `1.234,5`.
String formatAngka(int nilai, {int desimal = 0}) {
  final pembagi = _pangkat10(desimal);
  final mutlak = nilai.abs();
  final bulat = _titikRibuan('${mutlak ~/ pembagi}');
  final pecahan = '${mutlak % pembagi}'
      .padLeft(desimal, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  final tanda = nilai < 0 ? '−' : '';
  return pecahan.isEmpty ? '$tanda$bulat' : '$tanda$bulat,$pecahan';
}

/// Kebalikan [formatAngka] untuk isi kolom. Kolom kosong menghasilkan `null`.
int? bacaAngka(String teks, {int desimal = 0}) {
  final bagian = teks.replaceAll(RegExp('[^0-9,]'), '').split(',');
  final pecahan = bagian.length > 1 && desimal > 0 ? bagian[1] : '';
  if (bagian.first.isEmpty && pecahan.isEmpty) return null;
  final bulat = bagian.first.isEmpty ? 0 : int.parse(bagian.first);
  final sisa = pecahan.padRight(desimal, '0').substring(0, desimal);
  return bulat * _pangkat10(desimal) + (sisa.isEmpty ? 0 : int.parse(sisa));
}

/// Memberi titik ribuan selagi pengguna mengetik.
class PemformatAngka extends TextInputFormatter {
  const PemformatAngka({this.desimal = 0});

  /// Banyaknya angka di belakang koma yang boleh diketik.
  final int desimal;

  static const _maksDigit = 12;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var teks = newValue.text;
    var kursor = newValue.selection.end;
    if (kursor < 0) kursor = teks.length;
    final selisih = teks.length - oldValue.text.length;

    // Lebih dari satu karakter masuk sekaligus berarti teks ditempel.
    final awal = oldValue.selection.start;
    final akhir = teks.length - oldValue.text.length + oldValue.selection.end;
    if (desimal > 0 && awal >= 0 && akhir - awal > 1) {
      final tempelan = teks.substring(awal, akhir);
      if (_titiknyaDesimal(tempelan)) {
        teks = teks.replaceRange(awal, akhir, tempelan.replaceFirst('.', ','));
      }
    }

    if (kursor > 0) {
      if (desimal > 0 && selisih == 1 && teks[kursor - 1] == '.') {
        // Sebagian papan ketik hanya punya titik untuk tanda desimal.
        teks = teks.replaceRange(kursor - 1, kursor, ',');
      } else if (selisih == -1 && _isi(teks) == _isi(oldValue.text)) {
        // Yang terhapus titik ribuan, jadi hapus angka di kirinya.
        teks = teks.replaceRange(kursor - 1, kursor, '');
        kursor--;
      }
    }

    final angkaDiKanan = _isi(teks.substring(kursor)).length;
    final bagian = _isi(teks).split(',');
    final bulat = bagian.first.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (bulat.length > _maksDigit) return oldValue;

    var hasil = _titikRibuan(bulat);
    if (desimal > 0 && bagian.length > 1) {
      final pecahan = bagian.skip(1).join();
      final batas = pecahan.length > desimal ? desimal : pecahan.length;
      hasil = '${bulat.isEmpty ? '0' : hasil},${pecahan.substring(0, batas)}';
    }

    var posisi = hasil.length;
    for (var sisa = angkaDiKanan; sisa > 0 && posisi > 0;) {
      posisi--;
      if (hasil[posisi] != '.') sisa--;
    }
    return TextEditingValue(
      text: hasil,
      selection: TextSelection.collapsed(offset: posisi),
    );
  }

  /// `12.50` memakai titik desimal, sedangkan `1.250` memakai titik ribuan.
  /// Titik di luar angka seperti `Maks. 50 kg` atau `400 kg.` diabaikan.
  static bool _titiknyaDesimal(String teks) {
    final angka = teks.replaceAll(RegExp('[^0-9.,]'), '');
    final satuTitik = RegExp(r'^\d*\.\d*$').hasMatch(angka);
    final ribuan = RegExp(r'^[1-9]\d{0,2}\.\d{3}$').hasMatch(angka);
    return satuTitik && !ribuan && RegExp(r'\.\d').hasMatch(teks);
  }

  static String _isi(String teks) => teks.replaceAll(RegExp('[^0-9,]'), '');
}

int _pangkat10(int pangkat) {
  var hasil = 1;
  for (var i = 0; i < pangkat; i++) {
    hasil *= 10;
  }
  return hasil;
}

String _titikRibuan(String angka) {
  return angka.replaceAll(RegExp(r'\B(?=(\d{3})+$)'), '.');
}
