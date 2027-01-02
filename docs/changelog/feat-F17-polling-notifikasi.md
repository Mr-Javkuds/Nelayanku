- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: feat
- ID: F17, API-9
- Perubahan: Menambah klien API-9 (`GET /api/v1/notifikasi`) beserta model `Notifikasi` di `api_client`, klien dummy untuk mode dev, dan pengatur polling notifikasi keterlambatan tiap 1 menit khusus Pengelola (belum dipasang di `rute.dart`)
- Uji: Lulus (Zamil: api_client 54/54, mobile 701/701, APK dev debug OK); Zadine 1 selesai tanpa temuan Kritis/Tinggi (3 Sedang, 5 Rendah tercatat di laporan)

---

- Tanggal: 2027-01-02
- Anggota: Yusuf
- Agent: Gana
- Jenis: fix
- ID: F17, API-9
- Perubahan: Menjeda polling notifikasi selain saat aplikasi `resumed` (termasuk `hidden`/`detached`), menghentikan polling dan mengosongkan `daftar`/`baru` pada HTTP 401 termasuk jawaban non-JSON (`GalatKomunikasi`), menolak token kosong di `_sesiPengelolaSah`, serta menambah tes celah mutasi di `api_client` dan `mobile`
- Uji: Lulus (Zamil: api_client 55/55, mobile 705/705, APK dev debug OK); Zadine 1 ulang selesai: perbaikan utama dan mutasi inti tertutup, tanpa temuan Kritis/Tinggi/regresi (Sedang #1 persistensi lintas restart ditunda)
