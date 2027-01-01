- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin
- Jenis: feat
- ID: SRS-F12, D05, N07, NEL-02
- Perubahan: Tambah `bacaBerandaNelayan` di `lib/data/beranda_nelayan_lokal.dart` beserta `KeadaanBeranda` dan `DataBerandaNelayan` untuk membaca data Beranda Nelayan khusus kapal pada sesi (keadaan kosong/persiapan/berlayar/estimasiTerlewat, selisih hari, checklist belum siap, stok ikan, perbekalan stok rendah, perawatan terdekat, dan laba/rugi sementara termasuk pembelian perbekalan) dengan memakai ulang fungsi yang sudah ada. Menolak peran selain Nelayan dan akun tanpa kapal.
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Addin 2
- Jenis: feat
- ID: SRS-F12, D05, N07, NEL-02
- Perubahan: Menambah widget `KartuBerandaNelayan` untuk menampilkan kartu stok ikan, perbekalan stok rendah, perawatan terdekat, dan laba sementara ringkas dari `DataBerandaNelayan`, lengkap dengan callback ketuk `onStok`, `onPerbekalan`, `onPerawatan`, dan `onKeuangan`.
- Uji: Belum

---

- Tanggal: 2027-01-01
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: SRS-F12, D05, N07, NEL-02
- Perubahan: Tambah isi layar Beranda Nelayan (`IsiBerandaNelayan`) untuk keadaan kosong, Persiapan, Berlayar, dan estimasi terlewat beserta banner D05, pintasan cepat, pemuatan ulang setelah kembali dari halaman lain, sambungan kartu keuangan ke NEL-15, dan pemasangan di rute `/nelayan/beranda`. Menu Beranda tetap hanya Profil kapal.
- Uji: Belum
