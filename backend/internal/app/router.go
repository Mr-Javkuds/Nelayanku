// Package app merakit server dari bagian-bagiannya.
package app

import (
	"context"
	"log/slog"
	"net/http"
	"time"

	"github.com/go-chi/chi/v5"

	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/httpx"
)

// BasisData adalah bagian koneksi yang dibutuhkan /ready.
type BasisData interface {
	Ping(ctx context.Context) error
	MigrasiCocok(ctx context.Context) (bool, error)
}

// Router menyusun semua rute server.
func Router(log *slog.Logger, versi string, bd BasisData) http.Handler {
	r := chi.NewRouter()
	r.Use(httpx.Catat(log))
	r.NotFound(func(w http.ResponseWriter, r *http.Request) {
		httpx.TulisGalat(w, r, httpx.TidakDitemukan)
	})
	r.MethodNotAllowed(func(w http.ResponseWriter, r *http.Request) {
		httpx.TulisGalat(w, r, httpx.MetodeDitolak)
	})

	r.Get("/health", cekHidup(versi))
	r.Get("/ready", cekSiap(log, bd))

	// Rute modul dipasang di bawah /api/v1. Selain login, semuanya memakai
	// sesi.Wajib dan sesi.HanyaPeran.
	return r
}

// cekHidup menjawab API-19. Basis data sengaja tidak diperiksa di sini.
func cekHidup(versi string) http.HandlerFunc {
	return func(w http.ResponseWriter, _ *http.Request) {
		httpx.TulisJSON(w, http.StatusOK, map[string]string{"status": "ok", "versi_aplikasi": versi})
	}
}

// kesiapan mengikuti skema Kesiapan di kontrak.
type kesiapan struct {
	Siap      bool `json:"siap"`
	BasisData bool `json:"basis_data"`
	Migrasi   bool `json:"migrasi"`
	Penjadwal bool `json:"penjadwal"`
}

// cekSiap menjawab API-20. Jawaban 503 memakai bentuk yang sama dengan 200,
// supaya terlihat bagian mana yang belum siap.
func cekSiap(log *slog.Logger, bd BasisData) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		ctx, batal := context.WithTimeout(r.Context(), 3*time.Second)
		defer batal()
		// Penjadwal belum diperiksa. Nilainya true sampai penjadwal
		// keterlambatan tersedia (SRD 14).
		k := kesiapan{Penjadwal: true}
		err := bd.Ping(ctx)
		if k.BasisData = err == nil; k.BasisData {
			k.Migrasi, err = bd.MigrasiCocok(ctx)
		}
		if err != nil {
			log.Warn("pemeriksaan basis data gagal", "id_permintaan", httpx.IDPermintaan(r.Context()), "galat", err)
		} else if !k.Migrasi {
			log.Warn("migrasi basis data belum lengkap", "id_permintaan", httpx.IDPermintaan(r.Context()))
		}
		k.Siap = k.BasisData && k.Migrasi && k.Penjadwal
		status := http.StatusOK
		if !k.Siap {
			status = http.StatusServiceUnavailable
		}
		httpx.TulisJSON(w, status, k)
	}
}
