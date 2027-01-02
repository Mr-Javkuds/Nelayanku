import 'dart:async';
import 'dart:convert';

import 'package:api_client/api_client.dart' as api;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/database_lokal.dart';
import '../data/database_provider.dart';
import '../data/sesi.dart';
import 'alamat_server.dart';
import 'klien_sinkron_dummy.dart';
import 'peran.dart';
import 'sesi_provider.dart';

/// Batas ukuran satu permintaan `POST /sync` (API-7).
const int batasUkuranSync = 1000000;

/// Jarak antar percobaan selama antrean belum kosong (SRS-F16).
const jedaCobaLagi = Duration(seconds: 30);

/// Klien sinkron Android yang dapat diganti di tes.
final klienSinkronProvider = Provider<api.KlienSinkron>(
  (ref) => pilihKlienSinkron(
    appFlavor,
    kDebugMode,
    const String.fromEnvironment('ALAMAT_SERVER'),
    () => api.KlienSinkron(
      alamatServer: bacaAlamatServer().toString(),
      platform: api.PlatformLogin.android,
    ),
  ),
);

/// Keadaan sinkron untuk layar NEL-16.
class KeadaanPengirim {
  const KeadaanPengirim({
    this.mengirim = false,
    this.serverTerjangkau,
    this.perluLogin = false,
    this.kirimanGagal = false,
    this.terakhirSinkron,
  });

  final bool mengirim;

  /// `null` berarti server belum pernah dicek sejak masuk.
  final bool? serverTerjangkau;

  /// Server menjawab 401. Pengiriman dijeda sampai login ulang.
  final bool perluLogin;

  /// Server terjangkau, tetapi kiriman terakhir gagal (mis. 400, 403, atau
  /// jawaban tidak sah). Tetap dicoba lagi tiap 30 detik.
  final bool kirimanGagal;

  /// Waktu UTC terakhir kali server menjawab kiriman data.
  final DateTime? terakhirSinkron;

  KeadaanPengirim salin({
    bool? mengirim,
    bool? serverTerjangkau,
    bool? perluLogin,
    bool? kirimanGagal,
    DateTime? terakhirSinkron,
  }) => KeadaanPengirim(
    mengirim: mengirim ?? this.mengirim,
    serverTerjangkau: serverTerjangkau ?? this.serverTerjangkau,
    perluLogin: perluLogin ?? this.perluLogin,
    kirimanGagal: kirimanGagal ?? this.kirimanGagal,
    terakhirSinkron: terakhirSinkron ?? this.terakhirSinkron,
  );
}

final pengirimAntreanProvider =
    NotifierProvider<PengirimAntrean, KeadaanPengirim>(PengirimAntrean.new);

/// Mengirim antrean sinkron milik Nelayan yang sedang masuk (SRS-F16).
class PengirimAntrean extends Notifier<KeadaanPengirim> {
  static const _penyimpanan = FlutterSecureStorage();

  /// Penjaga supaya hanya ada satu proses pada satu waktu.
  bool _berjalan = false;

  /// Dijalankan ulang tiap kali sesi berubah, jadi keadaan akun lama
  /// (termasuk jeda karena 401) tidak terbawa.
  @override
  KeadaanPengirim build() {
    final sesi = ref.watch(sesiProvider);
    if (sesi?.peran != Peran.nelayan) return const KeadaanPengirim();

    // Pemicu 1: antrean berubah. Nilai pertama datang saat aplikasi dibuka.
    var menunggu = 0;
    final langganan = ref
        .watch(databaseLokalProvider)
        .pantauJumlahMenunggu()
        .listen((jumlah) {
          menunggu = jumlah;
          if (jumlah > 0) sinkronkan();
        }, onError: (_) {});

    // Pemicu 2: aplikasi kembali ke depan.
    final siklus = AppLifecycleListener(onResume: sinkronkan);

    // Pemicu 3: tiap 30 detik selama aplikasi terbuka dan antrean berisi.
    // Saat server tidak terjangkau tetap dicek walau antrean kosong, supaya
    // tombol "Sinkron sekarang" aktif lagi setelah tersambung.
    final pewaktu = Timer.periodic(jedaCobaLagi, (_) {
      final diLatar =
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused;
      final perlu = menunggu > 0 || state.serverTerjangkau == false;
      if (perlu && !diLatar) sinkronkan();
    });

    ref.onDispose(() {
      langganan.cancel();
      siklus.dispose();
      pewaktu.cancel();
    });
    _muatTerakhirSinkron(sesi!);
    return const KeadaanPengirim();
  }

  /// Dipanggil semua pemicu dan tombol "Sinkron sekarang". Tidak melakukan
  /// apa pun bila proses lain masih berjalan.
  ///
  /// [ulangTurunan] hanya diisi oleh tombol. Bila pewaktu ikut memakainya,
  /// turunan yang terus ditolak akan dikirim tanpa henti.
  Future<void> sinkronkan({bool ulangTurunan = false}) async {
    final sesi = ref.read(sesiProvider);
    if (_berjalan || sesi?.peran != Peran.nelayan || state.perluLogin) return;

    _berjalan = true;
    state = state.salin(mengirim: true);
    try {
      if (ulangTurunan) {
        await ref.read(databaseLokalProvider).antreUlangTurunanTertahan();
      }
      await _kirimSampaiKosong(sesi!);
    } on api.GalatApi catch (galat) {
      // Data tetap menunggu dan dicoba lagi dengan id_operasi yang sama.
      if (_masihAktif(sesi!)) _catatGalat(galat);
    } catch (_) {
      // Database akun lama sudah ditutup saat ganti akun: bukan galat.
      if (_masihAktif(sesi!)) throw const GalatDatabase();
    } finally {
      _berjalan = false;
      if (_masihAktif(sesi!)) state = state.salin(mengirim: false);
    }
  }

  Future<void> _kirimSampaiKosong(Sesi sesi) async {
    final klien = ref.read(klienSinkronProvider);
    final db = ref.read(databaseLokalProvider);
    String? awalSebelumnya;

    while (true) {
      final terjangkau = await klien.cekServer();
      if (!_masihAktif(sesi)) return;
      state = state.salin(serverTerjangkau: terjangkau);
      if (!terjangkau) return;

      final operasi = _batasiUkuran(await db.ambilAntreanSiapKirim());
      if (!_masihAktif(sesi) || operasi.isEmpty) return;
      // Operasi pertama masih sama: putaran lalu tidak menghasilkan kemajuan.
      final awal = operasi.first['id_operasi'] as String;
      if (awal == awalSebelumnya) return;
      awalSebelumnya = awal;

      final hasil = await klien.kirimPerubahan(operasi, token: sesi.token);
      // Akun sudah berganti: jawaban dibuang. Aman, karena kiriman ulang
      // dengan id_operasi yang sama tidak menggandakan data di server.
      if (!_masihAktif(sesi)) return;
      await db.terapkanHasilSync([
        for (final h in hasil)
          h.hasil == api.StatusOperasi.diterima
              ? HasilSinkronOperasi.diterima(h.idOperasi)
              : HasilSinkronOperasi.ditolak(
                  h.idOperasi,
                  kodePenolakan: h.kode,
                  pesanPenolakan: h.pesan,
                ),
      ]);
      await _simpanTerakhirSinkron(sesi);
    }
  }

  /// Benar bila [sesi] masih sesi yang sedang masuk.
  bool _masihAktif(Sesi sesi) =>
      ref.mounted && identical(ref.read(sesiProvider), sesi);

  void _catatGalat(api.GalatApi galat) {
    if (galat is api.GalatServer && galat.status == 401) {
      state = state.salin(perluLogin: true);
    } else if (galat is api.GalatKomunikasi &&
        galat.jenis != api.JenisGalatKomunikasi.jawabanTidakSah) {
      state = state.salin(serverTerjangkau: false);
    } else {
      state = state.salin(kirimanGagal: true);
    }
  }

  /// Mengubah antrean ke bentuk JSON API-7, dari yang terlama, dan berhenti
  /// sebelum kiriman melewati [batasUkuranSync].
  List<Map<String, dynamic>> _batasiUkuran(List<ItemAntreanSinkron> antrean) {
    final operasi = <Map<String, dynamic>>[];
    var ukuran = utf8.encode('{"operasi":[]}').length;
    for (final item in antrean) {
      final satu = <String, dynamic>{
        'id_operasi': item.idOperasi,
        'entitas': item.entitas.nilai,
        'operasi': item.operasi.nilai,
        'id_lokal': item.idLokal,
        // Operasi hapus dikirim tanpa isi.
        if (item.data case final data?) 'data': jsonDecode(data),
        'waktu_perubahan': item.waktuPerubahan.toUtc().toIso8601String(),
      };
      ukuran += utf8.encode(jsonEncode(satu)).length + 1; // 1 untuk koma.
      if (ukuran > batasUkuranSync) break;
      operasi.add(satu);
    }
    return operasi;
  }

  // Waktu sinkron terakhir disimpan per akun di penyimpanan yang sama dengan
  // sesi. Gagal baca atau simpan tidak boleh mengganggu pengiriman.
  String _kunci(Sesi sesi) => 'sinkron_terakhir_${sesi.idPengguna}';

  Future<void> _muatTerakhirSinkron(Sesi sesi) async {
    try {
      final isi = await _penyimpanan.read(
        key: _kunci(sesi),
        aOptions: const AndroidOptions(resetOnError: false),
      );
      if (isi == null || !_masihAktif(sesi)) return;
      if (state.terakhirSinkron != null) return;
      state = state.salin(terakhirSinkron: DateTime.parse(isi));
    } catch (_) {}
  }

  Future<void> _simpanTerakhirSinkron(Sesi sesi) async {
    if (!_masihAktif(sesi)) return;
    final waktu = DateTime.now().toUtc();
    state = state.salin(terakhirSinkron: waktu, kirimanGagal: false);
    try {
      await _penyimpanan.write(
        key: _kunci(sesi),
        value: waktu.toIso8601String(),
      );
    } catch (_) {}
  }
}
