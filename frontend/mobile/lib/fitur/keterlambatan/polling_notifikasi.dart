import 'dart:async';

import 'package:api_client/api_client.dart' as api;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/alamat_server.dart';
import '../../app/peran.dart';
import '../../app/sesi_provider.dart';
import '../../data/sesi.dart';
import 'klien_notifikasi_dummy.dart';

/// Jarak antar pengambilan notifikasi API-9 pada mode `mock` (SRS-F17).
const jedaPollingNotifikasi = Duration(minutes: 1);

/// Klien notifikasi API-9 yang dapat diganti di tes.
final klienNotifikasiProvider = Provider<api.KlienNotifikasi>(
  (ref) => pilihKlienNotifikasi(
    appFlavor,
    kDebugMode,
    const String.fromEnvironment('ALAMAT_SERVER'),
    () => api.KlienNotifikasi(
      alamatServer: bacaAlamatServer().toString(),
      platform: api.PlatformLogin.android,
    ),
  ),
);

/// Keadaan pengambilan notifikasi berkala untuk peran Pengelola (API-9).
class KeadaanNotifikasi {
  const KeadaanNotifikasi({
    this.daftar = const [],
    this.baru = const [],
    this.kunciSudahDitampilkan = const {},
    this.mengambil = false,
    this.perluLogin = false,
    this.gagalTerakhir = false,
    this.terakhirBerhasil,
  });

  /// Daftar notifikasi terakhir dari server (urut sesuai jawaban server).
  final List<api.Notifikasi> daftar;

  /// Notifikasi unik yang belum ditandai sudah ditampilkan.
  final List<api.Notifikasi> baru;

  /// Kumpulan pasangan `id_kasus:ambang_hari` yang sudah ditampilkan selama
  /// sesi ini (penyimpanan lintas restart belum dibuat).
  final Set<String> kunciSudahDitampilkan;

  final bool mengambil;

  /// Server menjawab 401; polling dihentikan sampai ada sesi baru.
  final bool perluLogin;

  /// Pengambilan terakhir gagal karena jaringan atau galat server.
  final bool gagalTerakhir;

  /// Waktu UTC terakhir kali server menjawab daftar notifikasi dengan sah.
  final DateTime? terakhirBerhasil;

  KeadaanNotifikasi salin({
    List<api.Notifikasi>? daftar,
    List<api.Notifikasi>? baru,
    Set<String>? kunciSudahDitampilkan,
    bool? mengambil,
    bool? perluLogin,
    bool? gagalTerakhir,
    DateTime? terakhirBerhasil,
  }) => KeadaanNotifikasi(
    daftar: daftar ?? this.daftar,
    baru: baru ?? this.baru,
    kunciSudahDitampilkan: kunciSudahDitampilkan ?? this.kunciSudahDitampilkan,
    mengambil: mengambil ?? this.mengambil,
    perluLogin: perluLogin ?? this.perluLogin,
    gagalTerakhir: gagalTerakhir ?? this.gagalTerakhir,
    terakhirBerhasil: terakhirBerhasil ?? this.terakhirBerhasil,
  );
}

final pollingNotifikasiProvider =
    NotifierProvider<PollingNotifikasi, KeadaanNotifikasi>(
      PollingNotifikasi.new,
    );

/// Mengambil notifikasi keterlambatan (API-9) sekali saat sesi Pengelola aktif
/// lalu tiap 1 menit selama aplikasi terbuka.
///
/// Belum dipasang di `rute.dart`; aktifkan dengan memantau
/// [pollingNotifikasiProvider] di kerangka Pengelola setelah PR rute digabung.
class PollingNotifikasi extends Notifier<KeadaanNotifikasi> {
  Timer? _pewaktu;
  int _putaran = 0;
  bool _sedangMengambil = false;

  /// Dijalankan ulang tiap kali sesi berubah, sehingga pewaktu dan data akun
  /// lama langsung dibuang saat logout atau berganti akun.
  @override
  KeadaanNotifikasi build() {
    _pewaktu?.cancel();
    _pewaktu = null;
    _putaran++;
    _sedangMengambil = false;

    final sesi = ref.watch(sesiProvider);
    if (!_sesiPengelolaSah(sesi)) return const KeadaanNotifikasi();

    final putaran = _putaran;
    final siklus = AppLifecycleListener(onResume: periksa);
    _pewaktu = Timer.periodic(jedaPollingNotifikasi, (_) {
      final status = WidgetsBinding.instance.lifecycleState;
      if (status == null || status == AppLifecycleState.resumed) periksa();
    });

    ref.onDispose(() {
      _putaran++;
      _sedangMengambil = false;
      _pewaktu?.cancel();
      _pewaktu = null;
      siklus.dispose();
    });

    Future.microtask(() {
      if (_masihAktif(sesi!, putaran)) periksa();
    });
    return const KeadaanNotifikasi();
  }

  /// Mengambil daftar notifikasi dari server. Tidak melakukan apa pun bila
  /// permintaan lain masih berjalan, sesi bukan Pengelola aktif, atau server
  /// sebelumnya menjawab 401.
  Future<void> periksa() async {
    final sesi = ref.read(sesiProvider);
    if (_sedangMengambil || !_sesiPengelolaSah(sesi) || state.perluLogin) {
      return;
    }

    final putaran = _putaran;
    _sedangMengambil = true;
    state = state.salin(mengambil: true);
    try {
      final klien = ref.read(klienNotifikasiProvider);
      final hasil = await klien.daftar(token: sesi!.token);
      if (!_masihAktif(sesi, putaran)) return;

      final sudah = state.kunciSudahDitampilkan;
      final kunciBaru = <String>{};
      final baru = <api.Notifikasi>[
        for (final satu in hasil)
          if (!sudah.contains(satu.kunci) && kunciBaru.add(satu.kunci)) satu,
      ];
      state = state.salin(
        daftar: List.unmodifiable(hasil),
        baru: List.unmodifiable(baru),
        gagalTerakhir: false,
        terakhirBerhasil: DateTime.now().toUtc(),
      );
    } on api.GalatApi catch (galat) {
      if (!_masihAktif(sesi!, putaran)) return;
      final status = switch (galat) {
        api.GalatServer(:final status) => status,
        api.GalatKomunikasi(:final status) => status,
        api.GalatPermintaan() => null,
      };
      if (status == 401) {
        _hentikanKarena401();
      } else {
        state = state.salin(gagalTerakhir: true);
      }
    } catch (_) {
      // Gagal jaringan/data tidak boleh membuat aplikasi berhenti atau
      // membocorkan token dan isi jawaban ke log.
      if (!_masihAktif(sesi!, putaran)) return;
      state = state.salin(gagalTerakhir: true);
    } finally {
      if (putaran == _putaran) _sedangMengambil = false;
      if (_masihAktif(sesi!, putaran)) {
        state = state.salin(mengambil: false);
      }
    }
  }

  /// Menandai pasangan `id_kasus:ambang_hari` sudah ditampilkan agar tidak
  /// muncul ulang pada polling berikutnya.
  void tandaiSudahDitampilkan(Iterable<api.Notifikasi> items) {
    if (!_sesiPengelolaSah(ref.read(sesiProvider))) return;
    final kunci = {
      ...state.kunciSudahDitampilkan,
      for (final i in items) i.kunci,
    };
    final sisaBaru = [
      for (final satu in state.baru)
        if (!kunci.contains(satu.kunci)) satu,
    ];
    state = state.salin(
      kunciSudahDitampilkan: Set.unmodifiable(kunci),
      baru: List.unmodifiable(sisaBaru),
    );
  }

  void _hentikanKarena401() {
    _pewaktu?.cancel();
    _pewaktu = null;
    state = state.salin(
      daftar: const [],
      baru: const [],
      perluLogin: true,
      gagalTerakhir: true,
    );
  }

  static bool _sesiPengelolaSah(Sesi? sesi) =>
      sesi != null &&
      sesi.peran == Peran.pengelola &&
      sesi.idPengguna.isNotEmpty &&
      sesi.token.trim().isNotEmpty;

  bool _masihAktif(Sesi sesi, int putaran) =>
      ref.mounted &&
      putaran == _putaran &&
      identical(ref.read(sesiProvider), sesi);
}
