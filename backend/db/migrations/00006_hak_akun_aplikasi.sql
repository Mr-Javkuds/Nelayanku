-- Hak akun aplikasi (SEC-4). Akun aplikasi bukan pemilik skema dan tidak bisa mengubah tabel.
-- Tabel baru di migrasi berikutnya memberi haknya sendiri.
-- Peran ini tidak bisa login.
-- Akun login Neon dibuat melalui SQL, bukan melalui Neon Console.
-- Akun login di DATABASE_URL dijadikan anggotanya saat server disiapkan:
--   GRANT nelayanku_aplikasi TO <akun login>;

-- +goose Up
-- +goose StatementBegin
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'nelayanku_aplikasi') THEN
        CREATE ROLE nelayanku_aplikasi NOLOGIN;
    END IF;
END
$$;
-- +goose StatementEnd

GRANT USAGE ON SCHEMA public TO nelayanku_aplikasi;

-- Data domain dihapus dengan penanda dihapus_pada (SYS-DATA-3), jadi tidak ada hak DELETE.
GRANT SELECT, INSERT, UPDATE ON
    pengguna, kapal, pelayaran, persinggahan, checklist_item, jenis_ikan, hasil_tangkapan,
    penjualan, perbekalan, biaya_operasional, perawatan, kasus_keterlambatan
    TO nelayanku_aplikasi;

-- Hanya-tambah.
GRANT SELECT, INSERT ON riwayat_pelayaran, tindak_lanjut TO nelayanku_aplikasi;

-- Sesi dan token push benar-benar dihapus saat logout.
GRANT SELECT, INSERT, UPDATE, DELETE ON sesi_login, perangkat_push TO nelayanku_aplikasi;

-- Dibaca GET /ready untuk mencocokkan versi migrasi.
GRANT SELECT ON goose_db_version TO nelayanku_aplikasi;

-- +goose Down
-- Perannya tidak dihapus, karena bisa dipakai basis data lain di server yang sama.
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM nelayanku_aplikasi;
REVOKE USAGE ON SCHEMA public FROM nelayanku_aplikasi;
