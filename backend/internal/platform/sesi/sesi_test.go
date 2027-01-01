package sesi

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

type pemeriksaTiruan struct{}

func (pemeriksaTiruan) Periksa(_ context.Context, token string) (Identitas, error) {
	switch token {
	case "admin":
		return Identitas{IDPengguna: "1", Peran: Admin}, nil
	case "nelayan":
		return Identitas{IDPengguna: "2", Peran: Nelayan, IDKapal: "k"}, nil
	case "rusak":
		return Identitas{}, errors.New("basis data mati")
	}
	return Identitas{}, ErrTidakSah
}

func TestSesiDanPeran(t *testing.T) {
	kasus := []struct {
		nama, metode, bearer, cookie, web string
		status                            int
		kode                              string
	}{
		{"tanpa sesi", "GET", "", "", "", 401, "SESI_HABIS"},
		{"token asing", "GET", "Bearer salah", "", "", 401, "SESI_HABIS"},
		{"skema lain", "GET", "Basic admin", "", "", 401, "SESI_HABIS"},
		{"skema lain tidak jatuh ke cookie", "GET", "Basic x", "admin", "", 401, "SESI_HABIS"},
		{"pemeriksa gagal", "GET", "Bearer rusak", "", "", 500, "GALAT_SERVER"},
		{"peran lain", "GET", "Bearer nelayan", "", "", 403, "AKSES_DITOLAK"},
		{"bearer berhak", "POST", "Bearer admin", "", "", 204, ""},
		{"cookie membaca", "GET", "", "admin", "", 204, ""},
		{"cookie mengubah tanpa header", "POST", "", "admin", "", 403, "AKSES_DITOLAK"},
		{"cookie menghapus tanpa header", "DELETE", "", "admin", "", 403, "AKSES_DITOLAK"},
		{"cookie mengubah dengan header", "POST", "", "admin", "1", 204, ""},
	}
	log := slog.New(slog.DiscardHandler)
	h := Wajib(pemeriksaTiruan{}, log)(HanyaPeran(Admin)(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if id, ada := Dari(r.Context()); !ada || id.IDPengguna != "1" {
			t.Error("identitas tidak diteruskan")
		}
		w.WriteHeader(http.StatusNoContent)
	})))
	for _, k := range kasus {
		t.Run(k.nama, func(t *testing.T) {
			r := httptest.NewRequest(k.metode, "/", nil)
			if k.bearer != "" {
				r.Header.Set("Authorization", k.bearer)
			}
			if k.cookie != "" {
				r.AddCookie(&http.Cookie{Name: NamaCookie, Value: k.cookie})
			}
			if k.web != "" {
				r.Header.Set(HeaderWeb, k.web)
			}
			w := httptest.NewRecorder()
			h.ServeHTTP(w, r)
			if w.Code != k.status || !strings.Contains(w.Body.String(), k.kode) {
				t.Errorf("jawaban = %d %s, harus %d %s", w.Code, w.Body, k.status, k.kode)
			}
		})
	}
}

func TestHanyaPeranTanpaSesiDitolak(t *testing.T) {
	w := httptest.NewRecorder()
	HanyaPeran(Admin)(http.NotFoundHandler()).ServeHTTP(w, httptest.NewRequest("GET", "/", nil))
	if w.Code != http.StatusForbidden {
		t.Errorf("status = %d", w.Code)
	}
}
