-- Kasus keterlambatan dan tindak lanjut (F17, D09).

-- +goose Up
CREATE TABLE kasus_keterlambatan (
    id_kasus        uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pelayaran    uuid NOT NULL REFERENCES pelayaran (id_pelayaran),
    estimasi_acuan  timestamptz NOT NULL,
    mulai_terlambat timestamptz NOT NULL,
    -- Ambang hari sebagai kunci, waktu kirim sebagai nilai: {"14": "2026-11-29T05:30:00Z"}.
    -- Kunci tidak bisa ganda, sehingga satu ambang hanya tercatat satu kali.
    ambang_terkirim jsonb NOT NULL DEFAULT '{}' CHECK (jsonb_typeof(ambang_terkirim) = 'object'),
    status          text NOT NULL DEFAULT 'Aktif' CHECK (status IN ('Aktif', 'Direset', 'Selesai')),
    ditutup_pada    timestamptz,
    CONSTRAINT kasus_ditutup_sesuai_status CHECK ((status = 'Aktif') = (ditutup_pada IS NULL))
);

CREATE UNIQUE INDEX kasus_satu_aktif_idx ON kasus_keterlambatan (id_pelayaran) WHERE status = 'Aktif';
CREATE INDEX kasus_pelayaran_idx ON kasus_keterlambatan (id_pelayaran);

-- Hanya-tambah (N06, SEC-4). Hak UPDATE dan DELETE tidak diberikan di migrasi 00006.
CREATE TABLE tindak_lanjut (
    id_tindak_lanjut uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    id_kasus         uuid NOT NULL REFERENCES kasus_keterlambatan (id_kasus),
    id_pengguna      uuid NOT NULL REFERENCES pengguna (id_pengguna),
    waktu            timestamptz NOT NULL DEFAULT now(),
    cara_kontak      text NOT NULL CHECK (cara_kontak IN ('Radio', 'Telepon', 'Lainnya')),
    hasil            text NOT NULL CHECK (btrim(hasil) <> ''),
    catatan          text
);

CREATE INDEX tindak_lanjut_kasus_idx ON tindak_lanjut (id_kasus, waktu);

-- +goose Down
DROP TABLE tindak_lanjut;
DROP TABLE kasus_keterlambatan;
