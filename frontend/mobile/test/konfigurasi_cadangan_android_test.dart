import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'AndroidManifest mematikan allowBackup dan memasang dataExtractionRules',
    () {
      final isi = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();

      expect(isi, contains('android:allowBackup="false"'));
      expect(
        isi,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );
    },
  );

  test('data_extraction_rules mengecualikan lima domain di kedua blok', () {
    final isi = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();

    expect(isi, contains('<cloud-backup>'));
    expect(isi, contains('<device-transfer>'));
    for (final domain in const [
      'root',
      'file',
      'database',
      'sharedpref',
      'external',
    ]) {
      final jumlah =
          isi.split('<exclude domain="$domain" path="." />').length - 1;
      expect(jumlah, 2, reason: 'Domain $domain harus dikecualikan dua kali');
    }
  });
}
