-- Jenis ikan, hasil tangkapan, dan penjualan (F08, F09).
-- Berat disimpan dalam perseratus kg (_x100), uang dalam rupiah (SRD 1.3).
-- Stok ikan (D03) dihitung dari tangkapan dikurangi penjualan, tidak disimpan.

-- +goose Up
CREATE TABLE jenis_ikan (
    id_jenis        uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal        uuid NOT NULL UNIQUE,
    id_kapal        uuid NOT NULL REFERENCES kapal (id_kapal),
    nama_ikan       text NOT NULL CHECK (btrim(nama_ikan) <> '' AND char_length(nama_ikan) <= 80),
    keterangan      text,
    waktu_perubahan timestamptz NOT NULL,
    dihapus_pada    timestamptz,
    nomor_ubah      bigint NOT NULL,
    CONSTRAINT jenis_ikan_id_kapal_unik UNIQUE (id_jenis, id_kapal)
);

-- Nama unik per kapal tanpa membedakan huruf besar.
-- Nama yang sudah dihapus boleh dipakai lagi.
CREATE UNIQUE INDEX jenis_ikan_nama_unik_idx ON jenis_ikan (id_kapal, lower(nama_ikan))
    WHERE dihapus_pada IS NULL;

CREATE TABLE hasil_tangkapan (
    id_tangkapan    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal        uuid NOT NULL UNIQUE,
    id_pelayaran    uuid NOT NULL,
    id_jenis        uuid NOT NULL,
    id_kapal        uuid NOT NULL,
    tanggal         date NOT NULL,
    lokasi_perairan text,
    berat_x100      bigint NOT NULL CHECK (berat_x100 > 0),
    waktu_perubahan timestamptz NOT NULL,
    dihapus_pada    timestamptz,
    nomor_ubah      bigint NOT NULL,
    CONSTRAINT hasil_tangkapan_pelayaran_kapal_fk
        FOREIGN KEY (id_pelayaran, id_kapal)
        REFERENCES pelayaran (id_pelayaran, id_kapal),
    CONSTRAINT hasil_tangkapan_jenis_kapal_fk
        FOREIGN KEY (id_jenis, id_kapal)
        REFERENCES jenis_ikan (id_jenis, id_kapal)
);

CREATE INDEX hasil_tangkapan_stok_idx ON hasil_tangkapan (id_pelayaran, id_jenis);
CREATE INDEX hasil_tangkapan_jenis_idx ON hasil_tangkapan (id_jenis);

CREATE TABLE penjualan (
    id_penjualan    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal        uuid NOT NULL UNIQUE,
    id_pelayaran    uuid NOT NULL,
    id_jenis        uuid NOT NULL,
    id_kapal        uuid NOT NULL,
    id_persinggahan uuid,
    tanggal         date NOT NULL,
    lokasi          text NOT NULL CHECK (btrim(lokasi) <> ''),
    jumlah_x100     bigint NOT NULL CHECK (jumlah_x100 > 0),
    harga_per_kg    bigint NOT NULL CHECK (harga_per_kg > 0),
    total_harga     bigint NOT NULL CHECK (total_harga >= 0),
    pembeli         text,
    waktu_perubahan timestamptz NOT NULL,
    dihapus_pada    timestamptz,
    nomor_ubah      bigint NOT NULL,
    CONSTRAINT penjualan_persinggahan_fk
        FOREIGN KEY (id_persinggahan, id_pelayaran)
        REFERENCES persinggahan (id_persinggahan, id_pelayaran),
    CONSTRAINT penjualan_pelayaran_kapal_fk
        FOREIGN KEY (id_pelayaran, id_kapal)
        REFERENCES pelayaran (id_pelayaran, id_kapal),
    CONSTRAINT penjualan_jenis_kapal_fk
        FOREIGN KEY (id_jenis, id_kapal)
        REFERENCES jenis_ikan (id_jenis, id_kapal)
);

CREATE INDEX penjualan_stok_idx ON penjualan (id_pelayaran, id_jenis);
CREATE INDEX penjualan_jenis_idx ON penjualan (id_jenis);
CREATE INDEX penjualan_persinggahan_idx ON penjualan (id_persinggahan);

-- +goose Down
DROP TABLE penjualan;
DROP TABLE hasil_tangkapan;
DROP TABLE jenis_ikan;
