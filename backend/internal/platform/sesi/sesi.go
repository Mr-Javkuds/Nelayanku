// Package sesi memeriksa sesi dan peran pada tiap permintaan (SRD 2, SEC-2, SEC-7).
package sesi

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"slices"
	"strings"

	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/httpx"
)

// Peran pengguna.
type Peran string

// Nilai peran sesuai kontrak.
const (
	Nelayan   Peran = "NELAYAN"
	Pengelola Peran = "PENGELOLA"
	Admin     Peran = "ADMIN"
)

const (
	// NamaCookie adalah cookie sesi web admin.
	NamaCookie = "nelayanku_sesi"
	// HeaderWeb wajib bernilai 1 pada permintaan bercookie yang mengubah data (anti-CSRF).
	HeaderWeb = "X-NelayanKU-Web"
)

// Identitas adalah pemilik sesi.
type Identitas struct {
	IDPengguna string
	Peran      Peran
	IDKapal    string // Hanya terisi untuk Nelayan.
}

// ErrTidakSah dikembalikan Pemeriksa bila token tidak dikenal, kedaluwarsa,
// atau akunnya nonaktif.
var ErrTidakSah = errors.New("sesi tidak sah")

// Pemeriksa mencari pemilik token. Isinya disediakan modul akun.
type Pemeriksa interface {
	Periksa(ctx context.Context, token string) (Identitas, error)
}

type kunciIdentitas struct{}

// Dari mengembalikan pemilik sesi pada permintaan ini.
func Dari(ctx context.Context) (Identitas, bool) {
	id, ada := ctx.Value(kunciIdentitas{}).(Identitas)
	return id, ada
}

// Wajib menolak permintaan tanpa sesi yang sah.
func Wajib(p Pemeriksa, log *slog.Logger) func(http.Handler) http.Handler {
	return func(berikut http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			token, dariCookie := ambilToken(r)
			if token == "" {
				httpx.TulisGalat(w, r, httpx.SesiHabis)
				return
			}
			if dariCookie && mengubahData(r.Method) && r.Header.Get(HeaderWeb) != "1" {
				httpx.TulisGalat(w, r, httpx.AksesDitolak)
				return
			}
			id, err := p.Periksa(r.Context(), token)
			if errors.Is(err, ErrTidakSah) {
				httpx.TulisGalat(w, r, httpx.SesiHabis)
				return
			}
			if err != nil {
				log.Error("sesi gagal diperiksa", "id_permintaan", httpx.IDPermintaan(r.Context()), "galat", err)
				httpx.TulisGalat(w, r, httpx.GalatServer)
				return
			}
			httpx.CatatPengguna(r.Context(), id.IDPengguna)
			berikut.ServeHTTP(w, r.WithContext(context.WithValue(r.Context(), kunciIdentitas{}, id)))
		})
	}
}

// HanyaPeran menolak peran yang tidak disebut. Dipasang setelah Wajib.
func HanyaPeran(boleh ...Peran) func(http.Handler) http.Handler {
	return func(berikut http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			id, ada := Dari(r.Context())
			if !ada || !slices.Contains(boleh, id.Peran) {
				httpx.TulisGalat(w, r, httpx.AksesDitolak)
				return
			}
			berikut.ServeHTTP(w, r)
		})
	}
}

// ambilToken membaca header Authorization (Android) lebih dulu, lalu cookie (web).
func ambilToken(r *http.Request) (token string, dariCookie bool) {
	if h := r.Header.Get("Authorization"); h != "" {
		skema, nilai, _ := strings.Cut(h, " ")
		if !strings.EqualFold(skema, "Bearer") {
			return "", false
		}
		return strings.TrimSpace(nilai), false
	}
	if c, err := r.Cookie(NamaCookie); err == nil {
		return c.Value, true
	}
	return "", false
}

func mengubahData(metode string) bool {
	return metode != http.MethodGet && metode != http.MethodHead && metode != http.MethodOptions
}
