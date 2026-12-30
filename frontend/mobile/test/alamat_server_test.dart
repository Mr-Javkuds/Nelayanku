import 'package:flutter_test/flutter_test.dart';
import 'package:nelayanku/app/alamat_server.dart';

void main() {
  const http = 'http://server.example:8080';
  const https = 'https://server.example';

  for (final flavor in ['dev', 'demo']) {
    test('flavor $flavor menerima http dan https', () {
      expect(periksaAlamatServer(http, flavor: flavor), Uri.parse(http));
      expect(periksaAlamatServer(https, flavor: flavor), Uri.parse(https));
    });
  }

  for (final flavor in ['staging', 'prod', null]) {
    test('flavor $flavor menerima https dan menolak http', () {
      expect(periksaAlamatServer(https, flavor: flavor), Uri.parse(https));
      expect(
        () => periksaAlamatServer(http, flavor: flavor),
        throwsFormatException,
      );
    });
  }

  // Potongan pesan ikut diperiksa agar tiap alamat ditolak karena alasan yang benar.
  const ditolak = {
    '': 'URL lengkap',
    'server.example': 'URL lengkap',
    'https://': 'URL lengkap',
    'ftp://server.example': 'wajib https',
    '$https?a=1': 'query',
    '$https#a': 'fragment',
    '$https/api/v1': 'akhiran /api/v1',
    '$https/api/v1/': 'akhiran /api/v1',
  };
  ditolak.forEach((alamat, alasan) {
    test('alamat "$alamat" ditolak', () {
      expect(
        () => periksaAlamatServer(alamat, flavor: 'dev'),
        throwsA(
          isFormatException.having((e) => e.message, 'pesan', contains(alasan)),
        ),
      );
    });
  });

  // Alamat kedua gagal dibaca karena port-nya bukan angka.
  for (final alamat in ['https://u:rahasia@host', 'https://u:rahasia@host:x']) {
    test('$alamat ditolak tanpa membocorkan sandi', () {
      expect(
        () => periksaAlamatServer(alamat, flavor: 'dev'),
        throwsA(
          isFormatException.having(
            (e) => e.toString(),
            'pesan',
            isNot(contains('rahasia')),
          ),
        ),
      );
    });
  }
}
