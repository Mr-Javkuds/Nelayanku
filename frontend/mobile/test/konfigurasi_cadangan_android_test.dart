import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _domainWajib = ['root', 'file', 'database', 'sharedpref', 'external'];
final _komentarXml = RegExp(r'<!--[\s\S]*?-->');

String _tanpaKomentar(String xml) => xml.replaceAll(_komentarXml, '');

bool _manifestValid(String xml) {
  final bersih = _tanpaKomentar(xml);
  return bersih.contains('android:allowBackup="false"') &&
      bersih.contains(
        'android:dataExtractionRules="@xml/data_extraction_rules"',
      );
}

bool _blokMengecualikanSemuaDomain(String xml, String namaBlok) {
  final cocok = RegExp('<$namaBlok\\b[^>]*>([\\s\\S]*?)</$namaBlok>')
      .firstMatch(xml);
  if (cocok == null) return false;
  final isiBlok = cocok.group(1)!;
  return _domainWajib.every(
    (d) =>
        RegExp('<exclude\\b[^>]*domain="$d"[^>]*path="\\."').hasMatch(isiBlok),
  );
}

bool _aturanEkstraksiValid(String xml) {
  final bersih = _tanpaKomentar(xml);
  return _blokMengecualikanSemuaDomain(bersih, 'cloud-backup') &&
      _blokMengecualikanSemuaDomain(bersih, 'device-transfer');
}

void main() {
  test(
    'AndroidManifest mematikan allowBackup dan memasang dataExtractionRules',
    () {
      final isi = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(_manifestValid(isi), isTrue);
    },
  );

  test('data_extraction_rules mengecualikan lima domain di kedua blok', () {
    final isi = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    expect(_aturanEkstraksiValid(isi), isTrue);
  });

  test('gagal bila allowBackup hilang', () {
    const contoh =
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android">'
        '<application android:dataExtractionRules="@xml/data_extraction_rules" />'
        '</manifest>';
    expect(_manifestValid(contoh), isFalse);
  });

  test('gagal bila dataExtractionRules hilang', () {
    const contoh =
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android">'
        '<application android:allowBackup="false" />'
        '</manifest>';
    expect(_manifestValid(contoh), isFalse);
  });

  test('gagal bila satu domain hilang pada data_extraction_rules', () {
    const contoh = '''
<data-extraction-rules>
  <cloud-backup>
    <exclude domain="root" path="." />
    <exclude domain="file" path="." />
    <exclude domain="database" path="." />
    <exclude domain="sharedpref" path="." />
  </cloud-backup>
  <device-transfer>
    <exclude domain="root" path="." />
    <exclude domain="file" path="." />
    <exclude domain="database" path="." />
    <exclude domain="sharedpref" path="." />
    <exclude domain="external" path="." />
  </device-transfer>
</data-extraction-rules>''';
    expect(_aturanEkstraksiValid(contoh), isFalse);
  });
}
