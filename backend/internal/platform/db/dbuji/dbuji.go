// Package dbuji menyiapkan basis data sementara untuk tes integrasi.
package dbuji

import (
	"context"
	"crypto/rand"
	"log/slog"
	"net/url"
	"os"
	"strings"
	"testing"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/db"
)

// Kosong membuat basis data kosong dan mengembalikan URL pemiliknya. Basis data
// itu dihapus setelah tes selesai. Tes dilewati bila DATABASE_URL kosong.
func Kosong(t *testing.T) string {
	t.Helper()
	dasar := os.Getenv("DATABASE_URL")
	if dasar == "" {
		t.Skip("DATABASE_URL kosong, tes integrasi dilewati")
	}
	u, err := url.Parse(dasar)
	if err != nil {
		t.Fatal("DATABASE_URL tidak dapat dibaca")
	}
	nama := "uji_" + strings.ToLower(rand.Text())
	// Peran berlaku untuk seluruh server PostgreSQL. Dibuat di sini dengan kunci,
	// supaya migrasi dari paket tes yang berjalan bersamaan tidak berebut.
	jalankan(t, dasar, `SELECT pg_advisory_lock(20270101)`, `DO $$ BEGIN
		IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'nelayanku_aplikasi') THEN
			CREATE ROLE nelayanku_aplikasi NOLOGIN;
		END IF;
	END $$`, `CREATE DATABASE `+nama)
	t.Cleanup(func() { jalankan(t, dasar, `DROP DATABASE `+nama+` WITH (FORCE)`) })
	u.Path = "/" + nama
	return u.String()
}

// Termigrasi membuat basis data yang sudah dimigrasi. Koneksinya memakai hak
// akun aplikasi, sama seperti server sungguhan (SEC-4).
func Termigrasi(t *testing.T) *pgxpool.Pool {
	t.Helper()
	alamat := Kosong(t)
	ctx, batal := context.WithTimeout(context.Background(), time.Minute)
	defer batal()
	if err := db.Migrasikan(ctx, alamat, slog.New(slog.DiscardHandler)); err != nil {
		t.Fatal(err)
	}
	return Aplikasi(t, alamat)
}

// Aplikasi membuka basis data dengan hak akun aplikasi.
func Aplikasi(t *testing.T, alamat string) *pgxpool.Pool {
	t.Helper()
	cfg, err := pgxpool.ParseConfig(alamat)
	if err != nil {
		t.Fatal(err)
	}
	cfg.ConnConfig.RuntimeParams["role"] = "nelayanku_aplikasi"
	pool, err := pgxpool.NewWithConfig(context.Background(), cfg)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(pool.Close)
	return pool
}

func jalankan(t *testing.T, alamat string, perintah ...string) {
	t.Helper()
	ctx, batal := context.WithTimeout(context.Background(), 30*time.Second)
	defer batal()
	k, err := pgx.Connect(ctx, alamat)
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = k.Close(ctx) }()
	for _, p := range perintah {
		if _, err := k.Exec(ctx, p); err != nil {
			t.Fatal(err)
		}
	}
}
