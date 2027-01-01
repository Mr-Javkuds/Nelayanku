// Command nelayanku adalah server NelayanKU beserta perintah administrasinya.
package main

import (
	"context"
	"errors"
	"fmt"
	"io/fs"
	"log/slog"
	"os"
	"os/signal"
	"syscall"

	"golang.org/x/term"

	berkas "github.com/Mr-Javkuds/Nelayanku/backend/db"
	"github.com/Mr-Javkuds/Nelayanku/backend/internal/app"
	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/config"
	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/db"
)

const caraPakai = `Pakai: nelayanku <perintah>

  serve       menjalankan server
  migrate     menjalankan migrasi basis data yang belum dijalankan
  seed        mengisi data contoh, hanya untuk local dan demo
  buat-admin  membuat akun Admin pertama`

func main() {
	perintah := map[string]func(context.Context, *slog.Logger) error{
		"serve": serve, "migrate": migrate, "seed": seed, "buat-admin": buatAdmin,
	}
	var jalankan func(context.Context, *slog.Logger) error
	if len(os.Args) == 2 {
		jalankan = perintah[os.Args[1]]
	}
	if jalankan == nil {
		fmt.Fprintln(os.Stderr, caraPakai)
		os.Exit(2)
	}

	log := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	slog.SetDefault(log)
	ctx, batal := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	err := jalankan(ctx, log)
	batal()
	if err != nil {
		log.Error("perintah gagal", "perintah", os.Args[1], "galat", err)
		os.Exit(1)
	}
}

func serve(ctx context.Context, log *slog.Logger) error {
	cfg, err := config.Muat(os.Getenv)
	if err != nil {
		return err
	}
	return app.Serve(ctx, cfg, log)
}

func migrate(ctx context.Context, log *slog.Logger) error {
	url, err := config.MuatMigrasi(os.Getenv)
	if err != nil {
		return err
	}
	return db.Migrasikan(ctx, url, log)
}

func seed(ctx context.Context, log *slog.Logger) error {
	url, err := config.MuatSeed(os.Getenv)
	if err != nil {
		return err
	}
	sumber, err := fs.Sub(berkas.Seed, "seed")
	if err != nil {
		return err
	}
	pool, err := db.Buka(ctx, url)
	if err != nil {
		return err
	}
	defer pool.Close()
	nama, err := db.Isi(ctx, pool, sumber)
	if err != nil {
		return err
	}
	if len(nama) == 0 {
		log.Warn("belum ada berkas data contoh, tidak ada yang diisi")
		return nil
	}
	log.Info("data contoh diisi", "berkas", nama)
	return nil
}

func buatAdmin(ctx context.Context, log *slog.Logger) error {
	url, err := config.MuatAdmin(os.Getenv)
	if err != nil {
		return err
	}
	masukan := int(os.Stdin.Fd())
	awal, err := term.GetState(masukan)
	if err != nil {
		return errors.New("buat-admin harus dijalankan langsung di terminal")
	}
	// Pembacaan ketikan tidak berhenti oleh ctx. Ctrl+C mengembalikan tampilan
	// ketikan yang dimatikan saat membaca sandi, lalu keluar.
	selesai := context.AfterFunc(ctx, func() {
		_ = term.Restore(masukan, awal)
		os.Exit(130)
	})
	a, err := app.TanyaAdmin(os.Stdin, os.Stderr, func() (string, error) {
		s, err := term.ReadPassword(masukan)
		return string(s), err
	})
	selesai()
	if err != nil {
		return err
	}

	pool, err := db.Buka(ctx, url)
	if err != nil {
		return err
	}
	defer pool.Close()
	if err := app.BuatAdmin(ctx, pool, a); err != nil {
		return err
	}
	log.Info("akun Admin dibuat", "nama_pengguna", a.NamaPengguna)
	return nil
}
