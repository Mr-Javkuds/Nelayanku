-- Pelayaran, riwayat, persinggahan, dan checklist (F03 sampai F06).
-- waktu_perubahan dipakai saat sinkron: perubahan dengan waktu terbaru yang berlaku (F16).

-- +goose Up
CREATE TABLE pelayaran (
    id_pelayaran          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal              uuid NOT NULL UNIQUE,
    id_kapal              uuid NOT NULL REFERENCES kapal (id_kapal),
    kode_pelayaran        text NOT NULL CHECK (btrim(kode_pelayaran) <> ''),
    status                text NOT NULL DEFAULT 'Persiapan'
        CHECK (status IN ('Persiapan', 'Berlayar', 'Selesai', 'Dibatalkan')),
    dengan_pengecualian   boolean NOT NULL DEFAULT false,
    tgl_rencana_berangkat date NOT NULL,
    waktu_berangkat       timestamptz,
    estimasi_pulang       timestamptz NOT NULL,
    waktu_pulang_aktual   timestamptz,
    alasan_batal          text,
    catatan               text,
    versi                 integer NOT NULL DEFAULT 1 CHECK (versi >= 1),
    waktu_perubahan       timestamptz NOT NULL,
    nomor_ubah            bigint NOT NULL,
    CONSTRAINT pelayaran_kode_unik UNIQUE (id_kapal, kode_pelayaran),
    -- Dirujuk biaya dan perawatan, supaya tidak tertaut ke pelayaran kapal lain.
    CONSTRAINT pelayaran_kapal_unik UNIQUE (id_pelayaran, id_kapal),
    CONSTRAINT pelayaran_berangkat_terisi CHECK (
        status NOT IN ('Berlayar', 'Selesai') OR waktu_berangkat IS NOT NULL
    ),
    CONSTRAINT pelayaran_pulang_terisi CHECK (status <> 'Selesai' OR waktu_pulang_aktual IS NOT NULL),
    CONSTRAINT pelayaran_pulang_setelah_berangkat CHECK (waktu_pulang_aktual >= waktu_berangkat),
    CONSTRAINT pelayaran_batal_beralasan CHECK (
        status <> 'Dibatalkan' OR btrim(coalesce(alasan_batal, '')) <> ''
    )
);

-- D01: satu pelayaran aktif per kapal.
CREATE UNIQUE INDEX pelayaran_satu_aktif_idx ON pelayaran (id_kapal)
    WHERE status IN ('Persiapan', 'Berlayar');

CREATE INDEX pelayaran_daftar_idx ON pelayaran (id_kapal, tgl_rencana_berangkat DESC);

-- Dibaca penjadwal keterlambatan tiap 1 jam.
CREATE INDEX pelayaran_terlambat_idx ON pelayaran (estimasi_pulang) WHERE status = 'Berlayar';

-- Hanya-tambah (SEC-4). Hak UPDATE dan DELETE tidak diberikan di migrasi 00006.
CREATE TABLE riwayat_pelayaran (
    id_riwayat      uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal        uuid NOT NULL UNIQUE,
    id_pelayaran    uuid NOT NULL REFERENCES pelayaran (id_pelayaran),
    id_pengguna     uuid NOT NULL REFERENCES pengguna (id_pengguna),
    jenis           text NOT NULL CHECK (jenis IN ('STATUS', 'ESTIMASI')),
    nilai_lama      text,
    nilai_baru      text NOT NULL,
    alasan          text,
    waktu_perubahan timestamptz NOT NULL,
    sumber          text NOT NULL CHECK (sumber IN ('online', 'offline')),
    nomor_ubah      bigint NOT NULL,
    CONSTRAINT riwayat_estimasi_beralasan CHECK (
        jenis <> 'ESTIMASI' OR btrim(coalesce(alasan, '')) <> ''
    )
);

CREATE INDEX riwayat_pelayaran_urut_idx ON riwayat_pelayaran (id_pelayaran, waktu_perubahan);

CREATE TABLE persinggahan (
    id_persinggahan uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal        uuid NOT NULL UNIQUE,
    id_pelayaran    uuid NOT NULL REFERENCES pelayaran (id_pelayaran),
    lokasi          text NOT NULL CHECK (btrim(lokasi) <> '' AND char_length(lokasi) <= 100),
    tgl_tiba        date NOT NULL,
    tgl_berangkat   date,
    catatan         text,
    waktu_perubahan timestamptz NOT NULL,
    dihapus_pada    timestamptz,
    nomor_ubah      bigint NOT NULL,
    -- Dirujuk penjualan, supaya persinggahannya pasti milik pelayaran yang sama.
    CONSTRAINT persinggahan_pelayaran_unik UNIQUE (id_persinggahan, id_pelayaran),
    CONSTRAINT persinggahan_berangkat_setelah_tiba CHECK (tgl_berangkat >= tgl_tiba)
);

CREATE INDEX persinggahan_pelayaran_idx ON persinggahan (id_pelayaran, tgl_tiba);

CREATE TABLE checklist_item (
    id_item             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_lokal            uuid NOT NULL UNIQUE,
    id_pelayaran        uuid NOT NULL REFERENCES pelayaran (id_pelayaran),
    nama_item           text NOT NULL CHECK (btrim(nama_item) <> ''),
    kategori            text NOT NULL CHECK (kategori IN (
        'BBM', 'Es/Freezer', 'Makanan', 'Alat tangkap', 'Keselamatan',
        'Obat', 'Suku cadang', 'Perawatan kapal', 'Lainnya'
    )),
    status              text NOT NULL DEFAULT 'Belum siap'
        CHECK (status IN ('Siap', 'Belum siap', 'Dikecualikan')),
    alasan_pengecualian text,
    -- Juga berperan sebagai waktu_perubahan saat sinkron.
    diperbarui_pada     timestamptz NOT NULL,
    dihapus_pada        timestamptz,
    nomor_ubah          bigint NOT NULL,
    -- D04
    CONSTRAINT checklist_pengecualian_beralasan CHECK (
        status <> 'Dikecualikan' OR btrim(coalesce(alasan_pengecualian, '')) <> ''
    )
);

CREATE INDEX checklist_item_pelayaran_idx ON checklist_item (id_pelayaran);

-- +goose Down
DROP TABLE checklist_item;
DROP TABLE persinggahan;
DROP TABLE riwayat_pelayaran;
DROP TABLE pelayaran;
