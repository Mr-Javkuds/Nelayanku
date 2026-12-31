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

// cekSiap menjawab API-20. Pemeriksaan versi migrasi dan penjadwal (SRD 14)
// ditambahkan bersama perintah migrate dan penjadwal keterlambatan.
func cekSiap(log *slog.Logger, bd BasisData) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		ctx, batal := context.WithTimeout(r.Context(), 3*time.Second)
		defer batal()
		if err := bd.Ping(ctx); err != nil {
			log.Warn("basis data tidak terjangkau", "id_permintaan", httpx.IDPermintaan(r.Context()), "galat", err)
			httpx.TulisGalat(w, r, httpx.BelumSiap)
			return
		}
		httpx.TulisJSON(w, http.StatusOK, map[string]string{"status": "ok"})
	}
}
