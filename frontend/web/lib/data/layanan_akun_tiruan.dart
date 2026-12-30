import 'package:flutter/foundation.dart';

import 'akun.dart';
import 'galat.dart';

/// Pengganti server selama API akun belum tersambung.
///
/// Isinya akun contoh dari dokumen desain dan kembali seperti semula setiap
/// kali halaman dimuat ulang. Di build rilis semua permintaan ditolak. Hapus
/// berkas ini setelah API tersambung.
class LayananAkunTiruan implements LayananAkun {
  LayananAkunTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.barisPerHalaman = 50,
    this.rilis = kReleaseMode,
    List<Akun>? akun,
  }) : _akun = [...akun ?? _contoh];

  static const _sinarLautJaya = (
    id: '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1001',
    nama: 'KM Sinar Laut Jaya',
  );
  static const _kapal = [
    (kapal: _sinarLautJaya, pengelola: 'Budi Hartono'),
    (
      kapal: (
        id: '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1002',
        nama: 'KM Sinar Laut Abadi',
      ),
      pengelola: 'Budi Hartono',
    ),
    (
      kapal: (
        id: '5b1d7a52-0c1e-4c55-8a3c-2f6b9d0e1003',
        nama: 'KM Bahari Mulya',
      ),
      pengelola: 'Wati Lestari',
    ),
  ];
  static const _pesanKapalTerpakai =
      'Kapal ini sudah punya akun nelayan. Nonaktifkan akun lama dulu.';
  static const _kapalTerpakai = GalatLayanan(
    kode: 'KAPAL_SUDAH_PUNYA_NELAYAN',
    pesan: _pesanKapalTerpakai,
    kolom: {'id_kapal': _pesanKapalTerpakai},
  );
  static final _contoh = [
    const Akun(
      id: '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2001',
      namaPengguna: 'budi.pengelola',
      namaLengkap: 'Budi Hartono',
      peran: Peran.pengelola,
      status: StatusAkun.aktif,
    ),
    const Akun(
      id: '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2002',
      namaPengguna: 'sutrisno.nakhoda',
      namaLengkap: 'Sutrisno',
      peran: Peran.nelayan,
      status: StatusAkun.aktif,
      kapal: _sinarLautJaya,
    ),
    const Akun(
      id: '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2003',
      namaPengguna: 'wati.pengelola',
      namaLengkap: 'Wati Lestari',
      peran: Peran.pengelola,
      status: StatusAkun.aktif,
    ),
    const Akun(
      id: '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2004',
      namaPengguna: 'joko.lama',
      namaLengkap: 'Joko Prasetyo',
      peran: Peran.nelayan,
      status: StatusAkun.nonaktif,
      kapal: _sinarLautJaya,
    ),
    const Akun(
      id: '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2005',
      namaPengguna: 'admin.sistem',
      namaLengkap: 'Admin Sistem',
      peran: Peran.admin,
      status: StatusAkun.aktif,
    ),
    Akun(
      id: '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2006',
      namaPengguna: 'rudi.pengelola',
      namaLengkap: 'Rudi Santoso',
      peran: Peran.pengelola,
      status: StatusAkun.terkunci,
      gagalLogin: 5,
      terkunciHingga: DateTime(2026, 12, 21, 9, 45).toUtc(),
    ),
  ];

  /// Meniru waktu tunggu jaringan.
  final Duration jeda;
  final int barisPerHalaman;
  final bool rilis;
  final List<Akun> _akun;

  Future<void> _tunggu() async {
    if (rilis) {
      throw const GalatLayanan(
        kode: 'AKUN_BELUM_TERSEDIA',
        pesan: 'Data akun belum tersedia di versi ini.',
      );
    }
    if (jeda > Duration.zero) await Future<void>.delayed(jeda);
  }

  @override
  Future<HalamanAkun> daftar({String cari = '', String? kursor}) async {
    await _tunggu();
    final kunci = cari.toLowerCase();
    final cocok = [
      for (final akun in _akun)
        if (akun.namaPengguna.toLowerCase().contains(kunci)) akun,
    ];
    final awal = kursor == null ? 0 : int.parse(kursor);
    final akhir = awal + barisPerHalaman;
    return (
      akun: cocok.skip(awal).take(barisPerHalaman).toList(),
      kursorBerikutnya: akhir < cocok.length ? '$akhir' : null,
    );
  }

  @override
  Future<RingkasanAkun> ringkasan() async {
    await _tunggu();
    int jumlah(bool Function(Akun akun) cocok) => _akun.where(cocok).length;

    return (
      nelayan: jumlah((akun) => akun.peran == Peran.nelayan),
      nelayanAktif: jumlah(
        (akun) =>
            akun.peran == Peran.nelayan && akun.status != StatusAkun.nonaktif,
      ),
      pengelola: jumlah((akun) => akun.peran == Peran.pengelola),
      admin: jumlah((akun) => akun.peran == Peran.admin),
      aktif: jumlah((akun) => akun.status == StatusAkun.aktif),
      nonaktif: jumlah((akun) => akun.status == StatusAkun.nonaktif),
      terkunci: jumlah((akun) => akun.status == StatusAkun.terkunci),
    );
  }

  @override
  Future<Akun> lihat(String id) async {
    await _tunggu();
    return _akun[_posisi(id)];
  }

  @override
  Future<void> buat(AkunBaru akun) async {
    await _tunggu();
    final idKapal = akun.idKapal;
    final galatNama = periksaNamaPengguna(akun.namaPengguna);
    final galatLengkap = periksaNamaLengkap(akun.namaLengkap);
    final galatSandi = periksaSandiBaru(akun.sandiAwal);
    final kolom = {
      'nama_pengguna': ?galatNama,
      'nama_lengkap': ?galatLengkap,
      'sandi_awal': ?galatSandi,
      if (akun.peran == Peran.nelayan && idKapal == null)
        'id_kapal': 'Pilih kapal untuk akun nelayan.',
    };
    if (kolom.isNotEmpty) {
      throw GalatLayanan(
        kode: 'ISIAN_TIDAK_SAH',
        pesan: 'Periksa kembali isian Anda.',
        kolom: kolom,
      );
    }
    final nama = akun.namaPengguna.toLowerCase();
    if (_akun.any((lama) => lama.namaPengguna.toLowerCase() == nama)) {
      const pesan = 'Nama pengguna sudah dipakai.';
      throw const GalatLayanan(
        kode: 'NAMA_PENGGUNA_DIPAKAI',
        pesan: pesan,
        kolom: {'nama_pengguna': pesan},
      );
    }
    if (idKapal != null && _punyaNelayanAktif(idKapal)) throw _kapalTerpakai;

    final urutan = '${_akun.length + 1}'.padLeft(3, '0');
    _akun.add(
      Akun(
        id: '9c4e2f10-6d3b-4b7e-9f21-7a5c8e0d2$urutan',
        namaPengguna: akun.namaPengguna,
        namaLengkap: akun.namaLengkap,
        peran: akun.peran,
        status: StatusAkun.aktif,
        kapal: idKapal == null ? null : _cariKapal(idKapal),
      ),
    );
  }

  @override
  Future<void> resetSandi(String id, {required String sandiBaru}) async {
    await _tunggu();
    final posisi = _posisi(id);
    final galatSandi = periksaSandiBaru(sandiBaru);
    if (galatSandi != null) {
      throw GalatLayanan(
        kode: 'ISIAN_TIDAK_SAH',
        pesan: 'Periksa kembali isian Anda.',
        kolom: {'sandi_baru': galatSandi},
      );
    }
    final lama = _akun[posisi];
    // Kunci login ikut terbuka.
    _akun[posisi] = Akun(
      id: lama.id,
      namaPengguna: lama.namaPengguna,
      namaLengkap: lama.namaLengkap,
      peran: lama.peran,
      status: lama.status == StatusAkun.nonaktif
          ? StatusAkun.nonaktif
          : StatusAkun.aktif,
      kapal: lama.kapal,
    );
  }

  @override
  Future<void> ubahKapal(String id, {required String idKapal}) async {
    await _tunggu();
    final posisi = _posisi(id);
    if (_punyaNelayanAktif(idKapal, selain: id)) throw _kapalTerpakai;
    final lama = _akun[posisi];
    _akun[posisi] = Akun(
      id: lama.id,
      namaPengguna: lama.namaPengguna,
      namaLengkap: lama.namaLengkap,
      peran: lama.peran,
      status: lama.status,
      kapal: _cariKapal(idKapal),
      gagalLogin: lama.gagalLogin,
      terkunciHingga: lama.terkunciHingga,
    );
  }

  @override
  Future<void> ubahAktif(String id, {required bool aktif}) async {
    await _tunggu();
    final posisi = _posisi(id);
    final lama = _akun[posisi];
    final idKapal = lama.kapal?.id;
    if (aktif && idKapal != null && _punyaNelayanAktif(idKapal, selain: id)) {
      throw _kapalTerpakai;
    }
    _akun[posisi] = Akun(
      id: lama.id,
      namaPengguna: lama.namaPengguna,
      namaLengkap: lama.namaLengkap,
      peran: lama.peran,
      status: switch (aktif) {
        false => StatusAkun.nonaktif,
        true when lama.terkunciHingga != null => StatusAkun.terkunci,
        true => StatusAkun.aktif,
      },
      kapal: lama.kapal,
      gagalLogin: lama.gagalLogin,
      terkunciHingga: lama.terkunciHingga,
    );
  }

  @override
  Future<List<PilihanKapal>> pilihanKapal() async {
    await _tunggu();
    return [
      for (final (:kapal, :pengelola) in _kapal)
        (
          id: kapal.id,
          nama: kapal.nama,
          namaPengelola: pengelola,
          punyaNelayanAktif: _punyaNelayanAktif(kapal.id),
        ),
    ];
  }

  int _posisi(String id) {
    final posisi = _akun.indexWhere((akun) => akun.id == id);
    if (posisi < 0) {
      throw const GalatLayanan(
        kode: 'TIDAK_DITEMUKAN',
        pesan: 'Data tidak ditemukan.',
      );
    }
    return posisi;
  }

  KapalTertaut _cariKapal(String id) {
    return _kapal.firstWhere((baris) => baris.kapal.id == id).kapal;
  }

  bool _punyaNelayanAktif(String idKapal, {String? selain}) {
    return _akun.any(
      (akun) =>
          akun.id != selain &&
          akun.kapal?.id == idKapal &&
          akun.status != StatusAkun.nonaktif,
    );
  }
}
