-- Pemulihan sandi Admin lewat email (F01, SEC-1).

-- +goose Up
-- Email hanya untuk akun Admin. Nelayan dan Pengelola dipulihkan lewat Admin.
-- Kewajiban mengisinya untuk Admin menyusul setelah buat-admin meminta email.
ALTER TABLE pengguna
    ADD COLUMN email text,
    ADD CONSTRAINT pengguna_email_hanya_admin CHECK (email IS NULL OR peran = 'ADMIN'),
    ADD CONSTRAINT pengguna_email_sah CHECK (
        char_length(email) <= 254 AND email ~ '^[^@[:space:]]+@[^@[:space:]]+$'
    );

-- Satu email untuk satu akun, tanpa membedakan huruf besar.
CREATE UNIQUE INDEX pengguna_email_unik_idx ON pengguna (lower(email));

-- "pengelola" dan "Pengelola" adalah nama pengguna yang sama.
ALTER TABLE pengguna DROP CONSTRAINT pengguna_nama_pengguna_key;
CREATE UNIQUE INDEX pengguna_nama_pengguna_unik_idx ON pengguna (lower(nama_pengguna));

CREATE TABLE token_reset_sandi (
    id_token     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pengguna  uuid NOT NULL REFERENCES pengguna (id_pengguna),
    -- Token aslinya hanya ada di tautan email, tidak pernah disimpan.
    token_hash   bytea NOT NULL UNIQUE,
    dibuat_pada  timestamptz NOT NULL DEFAULT now(),
    kedaluwarsa  timestamptz NOT NULL,
    -- Terisi saat dipakai atau dibatalkan, sehingga token hanya berlaku sekali.
    dipakai_pada timestamptz,
    CONSTRAINT token_reset_sandi_berlaku CHECK (
        kedaluwarsa > dibuat_pada AND kedaluwarsa <= dibuat_pada + interval '30 minutes'
    )
);

-- Permintaan baru harus membatalkan token lama dulu, jadi hanya satu yang berlaku per akun.
CREATE UNIQUE INDEX token_reset_sandi_berlaku_idx ON token_reset_sandi (id_pengguna)
    WHERE dipakai_pada IS NULL;

-- DELETE dipakai untuk membersihkan token lama.
GRANT SELECT, INSERT, UPDATE, DELETE ON token_reset_sandi TO nelayanku_aplikasi;

-- +goose Down
DROP TABLE token_reset_sandi;
DROP INDEX pengguna_nama_pengguna_unik_idx;
ALTER TABLE pengguna ADD CONSTRAINT pengguna_nama_pengguna_key UNIQUE (nama_pengguna);
DROP INDEX pengguna_email_unik_idx;
ALTER TABLE pengguna
    DROP CONSTRAINT pengguna_email_sah,
    DROP CONSTRAINT pengguna_email_hanya_admin,
    DROP COLUMN email;
