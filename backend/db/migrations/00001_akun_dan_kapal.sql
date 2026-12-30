-- Pengguna, kapal, sesi login, dan perangkat push (F01, F02, SEC-1, SEC-5).

-- +goose Up
CREATE TABLE pengguna (
    id_pengguna     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    nama_pengguna   text NOT NULL UNIQUE CHECK (char_length(nama_pengguna) BETWEEN 4 AND 50),
    nama_lengkap    text NOT NULL CHECK (btrim(nama_lengkap) <> '' AND char_length(nama_lengkap) <= 100),
    kata_sandi_hash text NOT NULL,
    peran           text NOT NULL CHECK (peran IN ('NELAYAN', 'PENGELOLA', 'ADMIN')),
    id_kapal        uuid,
    aktif           boolean NOT NULL DEFAULT true,
    gagal_login     integer NOT NULL DEFAULT 0 CHECK (gagal_login >= 0),
    terkunci_hingga timestamptz,
    CONSTRAINT pengguna_kapal_hanya_nelayan CHECK (id_kapal IS NULL OR peran = 'NELAYAN')
);

CREATE TABLE kapal (
    id_kapal         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pengelola     uuid NOT NULL REFERENCES pengguna (id_pengguna),
    nama_kapal       text NOT NULL CHECK (btrim(nama_kapal) <> '' AND char_length(nama_kapal) <= 100),
    nomor_registrasi text CHECK (char_length(nomor_registrasi) <= 50),
    pangkalan        text NOT NULL DEFAULT 'Juwana, Kabupaten Pati' CHECK (btrim(pangkalan) <> ''),
    catatan          text,
    sinkron_terakhir timestamptz,
    -- Naik satu tiap transaksi yang mengubah data kapal ini. Dipakai sebagai kursor GET /sync.
    nomor_ubah       bigint NOT NULL DEFAULT 0 CHECK (nomor_ubah >= 0)
);

CREATE INDEX kapal_pengelola_idx ON kapal (id_pengelola);

ALTER TABLE pengguna
    ADD CONSTRAINT pengguna_kapal_fk FOREIGN KEY (id_kapal) REFERENCES kapal (id_kapal);

-- Satu akun Nelayan aktif per kapal.
CREATE UNIQUE INDEX pengguna_satu_nelayan_aktif_idx ON pengguna (id_kapal)
    WHERE peran = 'NELAYAN' AND aktif;

CREATE TABLE sesi_login (
    id_sesi     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pengguna uuid NOT NULL REFERENCES pengguna (id_pengguna),
    token_hash  bytea NOT NULL UNIQUE,
    platform    text NOT NULL CHECK (platform IN ('ANDROID', 'WEB')),
    dibuat_pada timestamptz NOT NULL DEFAULT now(),
    kedaluwarsa timestamptz NOT NULL,
    CONSTRAINT sesi_login_maks_24_jam CHECK (
        kedaluwarsa > dibuat_pada AND kedaluwarsa <= dibuat_pada + interval '24 hours'
    )
);

CREATE INDEX sesi_login_pengguna_idx ON sesi_login (id_pengguna);

-- Token push melekat pada sesi, sehingga ikut terhapus saat sesinya dihapus.
CREATE TABLE perangkat_push (
    id_perangkat    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pengguna     uuid NOT NULL REFERENCES pengguna (id_pengguna),
    id_sesi         uuid NOT NULL UNIQUE REFERENCES sesi_login (id_sesi) ON DELETE CASCADE,
    token           text NOT NULL UNIQUE CHECK (token <> ''),
    diperbarui_pada timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX perangkat_push_pengguna_idx ON perangkat_push (id_pengguna);

-- +goose Down
DROP TABLE perangkat_push;
DROP TABLE sesi_login;
ALTER TABLE pengguna DROP CONSTRAINT pengguna_kapal_fk;
DROP TABLE kapal;
DROP TABLE pengguna;
