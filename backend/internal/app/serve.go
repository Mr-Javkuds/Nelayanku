package app

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net"
	"net/http"
	"time"

	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/config"
	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/db"
)

const batasBerhenti = 15 * time.Second

// Serve menjalankan server sampai ctx dibatalkan, lalu menunggu permintaan
// yang sedang berjalan selesai.
func Serve(ctx context.Context, cfg config.Config, log *slog.Logger) error {
	pool, err := db.Buka(ctx, cfg.DatabaseURL)
	if err != nil {
		return err
	}
	defer pool.Close()
	bd, err := db.PemeriksaBaru(pool)
	if err != nil {
		return err
	}

	pendengar, err := net.Listen("tcp", cfg.HTTPAddr)
	if err != nil {
		return fmt.Errorf("membuka %s: %w", cfg.HTTPAddr, err)
	}
	log.Info("server berjalan", "alamat", pendengar.Addr().String(), "lingkungan", cfg.AppEnv, "versi", cfg.AppVersion)
	return layani(ctx, pendengar, Router(log, cfg.AppVersion, bd), log)
}

func layani(ctx context.Context, pendengar net.Listener, h http.Handler, log *slog.Logger) error {
	srv := &http.Server{
		Handler:           h,
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       60 * time.Second, // Kiriman sinkron lewat sinyal lemah bisa lama.
		WriteTimeout:      90 * time.Second,
		IdleTimeout:       120 * time.Second,
		ErrorLog:          slog.NewLogLogger(log.Handler(), slog.LevelError),
	}
	gagal := make(chan error, 1)
	go func() { gagal <- srv.Serve(pendengar) }()

	select {
	case err := <-gagal:
		return err
	case <-ctx.Done():
	}

	log.Info("server berhenti, menunggu permintaan selesai")
	batas, batal := context.WithTimeout(context.Background(), batasBerhenti)
	defer batal()
	if err := srv.Shutdown(batas); err != nil {
		return fmt.Errorf("menghentikan server: %w", err)
	}
	if err := <-gagal; !errors.Is(err, http.ErrServerClosed) {
		return err
	}
	return nil
}
