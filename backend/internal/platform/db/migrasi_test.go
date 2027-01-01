package db_test

import (
	"context"
	"log/slog"
	"strings"
	"sync"
	"testing"
	"testing/fstest"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/db"
	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/db/dbuji"
)

var diam = slog.New(slog.DiscardHandler)

func TestMigrasikanMenolakURLSalahTanpaMembocorkannya(t *testing.T) {
	err := db.Migrasikan(context.Background(), "postgres://pengguna:rahasia-uji@localhost:bukanport/x", diam)
	if err == nil || strings.Contains(err.Error(), "rahasia-uji") {
		t.Errorf("galat = %v", err)
	}
}

func harusCocok(t *testing.T, pool *pgxpool.Pool, harus bool) {
	t.Helper()
	p, err := db.PemeriksaBaru(pool)
	if err != nil {
		t.Fatal(err)
	}
	if cocok, err := p.MigrasiCocok(context.Background()); err != nil || cocok != harus {
		t.Errorf("MigrasiCocok = %v, %v, harus %v", cocok, err, harus)
	}
}

func TestMigrasikan(t *testing.T) {
	ctx := context.Background()
	alamat := dbuji.Kosong(t)
	aplikasi := dbuji.Aplikasi(t, alamat)
	harusCocok(t, aplikasi, false)

	// Dua proses bersamaan, lalu sekali lagi saat sudah terbaru.
	galat := make([]error, 2)
	var tunggu sync.WaitGroup
	for i := range galat {
		tunggu.Go(func() { galat[i] = db.Migrasikan(ctx, alamat, diam) })
	}
	tunggu.Wait()
	for _, err := range append(galat, db.Migrasikan(ctx, alamat, diam)) {
		if err != nil {
			t.Fatal(err)
		}
	}
	harusCocok(t, aplikasi, true)

	pemilik, err := db.Buka(ctx, alamat)
	if err != nil {
		t.Fatal(err)
	}
	defer pemilik.Close()
	ubah := func(perintah string) {
		t.Helper()
		if _, err := pemilik.Exec(ctx, perintah); err != nil {
			t.Fatal(err)
		}
	}
	// Skema lebih baru dari program: tetap siap, supaya rollback aman.
	ubah(`INSERT INTO goose_db_version (version_id, is_applied) VALUES (99999, true)`)
	harusCocok(t, aplikasi, true)
	// Satu migrasi yang dibutuhkan hilang, meski versi tertingginya lebih baru.
	ubah(`DELETE FROM goose_db_version WHERE version_id = 3`)
	harusCocok(t, aplikasi, false)
}

func TestIsi(t *testing.T) {
	ctx := context.Background()
	pool := dbuji.Termigrasi(t)
	akun := func(nama string) *fstest.MapFile {
		return &fstest.MapFile{Data: []byte(`INSERT INTO pengguna (nama_pengguna, nama_lengkap, kata_sandi_hash, peran)
			VALUES ('` + nama + `', 'Uji', 'x', 'PENGELOLA');
			UPDATE pengguna SET nama_lengkap = nama_lengkap || '+';`)}
	}
	periksa := func(harus int) {
		t.Helper()
		var jumlah int
		if err := pool.QueryRow(ctx, `SELECT count(*) FROM pengguna`).Scan(&jumlah); err != nil || jumlah != harus {
			t.Errorf("jumlah akun = %d, %v, harus %d", jumlah, err, harus)
		}
	}

	if nama, err := db.Isi(ctx, pool, fstest.MapFS{".gitkeep": {}}); err != nil || len(nama) != 0 {
		t.Errorf("folder kosong = %v, %v", nama, err)
	}

	_, err := db.Isi(ctx, pool, fstest.MapFS{"01.sql": akun("akun.satu"), "02.sql": {Data: []byte("SELECT salah_ketik")}})
	if err == nil || !strings.Contains(err.Error(), "02.sql") {
		t.Errorf("galat = %v, harus menyebut 02.sql", err)
	}
	periksa(0)

	nama, err := db.Isi(ctx, pool, fstest.MapFS{"02.sql": akun("akun.dua"), "01.sql": akun("akun.satu"), "catatan.md": {}})
	if err != nil || strings.Join(nama, ",") != "01.sql,02.sql" {
		t.Errorf("berkas = %v, %v", nama, err)
	}
	periksa(2)
	var tanda string
	if err := pool.QueryRow(ctx, `SELECT nama_lengkap FROM pengguna WHERE nama_pengguna = 'akun.satu'`).Scan(&tanda); err != nil || tanda != "Uji++" {
		t.Errorf("urutan berkas salah: %q, %v", tanda, err)
	}
}
