import 'akun.dart';
import 'galat.dart';

/// Pengganti server selama API akun belum tersambung.
///
/// Isinya akun contoh dari dokumen desain dan kembali seperti semula setiap
/// kali halaman dimuat ulang. Hapus berkas ini setelah API tersambung.
class LayananAkunTiruan implements LayananAkun {
  LayananAkunTiruan({
    this.jeda = const Duration(milliseconds: 400),
    this.barisPerHalaman = 50,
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
  final List<Akun> _akun;

  Future<void> _tunggu() async {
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
  Future<Akun> lihat(String id) async {
    await _tunggu();
    return _akun[_posisi(id)];
  }

  @override
  Future<void> resetSandi(String id, {required String sandiBaru}) async {
    await _tunggu();
    final posisi = _posisi(id);
    if (sandiBaru.length < 8) {
      throw const GalatLayanan(
        kode: 'ISIAN_TIDAK_SAH',
        pesan: 'Periksa kembali isian Anda.',
        kolom: {'sandi_baru': 'Kata sandi minimal 8 karakter.'},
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
    if (_punyaNelayanAktif(idKapal, selain: id)) {
      const pesan =
          'Kapal ini sudah punya akun nelayan. Nonaktifkan akun lama dulu.';
      throw const GalatLayanan(
        kode: 'KAPAL_SUDAH_PUNYA_NELAYAN',
        pesan: pesan,
        kolom: {'id_kapal': pesan},
      );
    }
    final lama = _akun[posisi];
    _akun[posisi] = Akun(
      id: lama.id,
      namaPengguna: lama.namaPengguna,
      namaLengkap: lama.namaLengkap,
      peran: lama.peran,
      status: lama.status,
      kapal: _kapal.firstWhere((baris) => baris.kapal.id == idKapal).kapal,
      gagalLogin: lama.gagalLogin,
      terkunciHingga: lama.terkunciHingga,
    );
  }

  @override
  Future<void> nonaktifkan(String id) async {
    await _tunggu();
    final posisi = _posisi(id);
    final lama = _akun[posisi];
    _akun[posisi] = Akun(
      id: lama.id,
      namaPengguna: lama.namaPengguna,
      namaLengkap: lama.namaLengkap,
      peran: lama.peran,
      status: StatusAkun.nonaktif,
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

  bool _punyaNelayanAktif(String idKapal, {String? selain}) {
    return _akun.any(
      (akun) =>
          akun.id != selain &&
          akun.kapal?.id == idKapal &&
          akun.status != StatusAkun.nonaktif,
    );
  }
}
