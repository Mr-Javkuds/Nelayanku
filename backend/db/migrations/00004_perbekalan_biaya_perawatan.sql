-- Perbekalan, biaya operasional, dan perawatan (F07, F10, F11).

-- +goose Up
CREATE TABLE perbekalan (
    id_perbekalan       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal            uuid NOT NULL UNIQUE,
    id_kapal            uuid NOT NULL REFERENCES kapal (id_kapal),
    nama_item           text NOT NULL CHECK (btrim(nama_item) <> ''),
    kategori            text NOT NULL CHECK (btrim(kategori) <> ''),
    satuan              text NOT NULL CHECK (btrim(satuan) <> ''),
    stok_x100           bigint NOT NULL DEFAULT 0,
    stok_minimum_x100   bigint NOT NULL DEFAULT 0 CHECK (stok_minimum_x100 >= 0),
    -- Penyesuaian stok terakhir: alasan, pelaku, dan waktunya (N06).
    catatan_penyesuaian text,
    diubah_oleh         uuid REFERENCES pengguna (id_pengguna),
    diubah_pada         timestamptz,
    waktu_perubahan     timestamptz NOT NULL,
    dihapus_pada        timestamptz,
    nomor_ubah          bigint NOT NULL,
    CONSTRAINT perbekalan_stok_tidak_negatif CHECK (stok_x100 >= 0),
    CONSTRAINT perbekalan_kapal_unik UNIQUE (id_perbekalan, id_kapal)
);

CREATE INDEX perbekalan_kapal_idx ON perbekalan (id_kapal);

-- Pembelian perbekalan juga disimpan di sini, dengan id_perbekalan terisi (SYS-DATA-5).
CREATE TABLE biaya_operasional (
    id_biaya        uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal        uuid NOT NULL UNIQUE,
    id_kapal        uuid NOT NULL REFERENCES kapal (id_kapal),
    -- Kosong berarti biaya umum yang belum dialokasikan (D06).
    id_pelayaran    uuid,
    id_perbekalan   uuid,
    kategori        text NOT NULL CHECK (kategori IN ('Bahan bakar', 'Perbekalan', 'Pelabuhan', 'Lain-lain')),
    tanggal         date NOT NULL,
    jumlah          bigint NOT NULL CHECK (jumlah > 0),
    kuantitas_x100  bigint CHECK (kuantitas_x100 > 0),
    harga_satuan    bigint CHECK (harga_satuan > 0),
    pemasok         text,
    keterangan      text,
    waktu_perubahan timestamptz NOT NULL,
    dihapus_pada    timestamptz,
    nomor_ubah      bigint NOT NULL,
    CONSTRAINT biaya_pelayaran_fk FOREIGN KEY (id_pelayaran, id_kapal)
        REFERENCES pelayaran (id_pelayaran, id_kapal),
    CONSTRAINT biaya_perbekalan_fk FOREIGN KEY (id_perbekalan, id_kapal)
        REFERENCES perbekalan (id_perbekalan, id_kapal),
    CONSTRAINT biaya_pembelian_lengkap CHECK (
        (id_perbekalan IS NULL AND kuantitas_x100 IS NULL AND harga_satuan IS NULL)
        OR (id_perbekalan IS NOT NULL AND kuantitas_x100 IS NOT NULL AND harga_satuan IS NOT NULL
            AND kategori = 'Perbekalan')
    )
);

CREATE INDEX biaya_operasional_kapal_idx ON biaya_operasional (id_kapal, tanggal);
CREATE INDEX biaya_operasional_pelayaran_idx ON biaya_operasional (id_pelayaran);
CREATE INDEX biaya_operasional_perbekalan_idx ON biaya_operasional (id_perbekalan);

CREATE TABLE perawatan (
    id_perawatan      uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal          uuid NOT NULL UNIQUE,
    id_kapal          uuid NOT NULL REFERENCES kapal (id_kapal),
    id_pelayaran      uuid,
    jenis             text NOT NULL CHECK (jenis IN ('Rutin', 'Perbaikan')),
    tanggal           date NOT NULL,
    deskripsi         text NOT NULL CHECK (btrim(deskripsi) <> '' AND char_length(deskripsi) <= 500),
    biaya             bigint NOT NULL DEFAULT 0 CHECK (biaya >= 0),
    status            text NOT NULL CHECK (status IN ('Terjadwal', 'Selesai')),
    jadwal_berikutnya date,
    waktu_perubahan   timestamptz NOT NULL,
    dihapus_pada      timestamptz,
    nomor_ubah        bigint NOT NULL,
    CONSTRAINT perawatan_pelayaran_fk FOREIGN KEY (id_pelayaran, id_kapal)
        REFERENCES pelayaran (id_pelayaran, id_kapal)
);

CREATE INDEX perawatan_kapal_idx ON perawatan (id_kapal, tanggal DESC);
CREATE INDEX perawatan_pelayaran_idx ON perawatan (id_pelayaran);

-- +goose Down
DROP TABLE perawatan;
DROP TABLE biaya_operasional;
DROP TABLE perbekalan;
