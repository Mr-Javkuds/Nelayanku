package app

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"log/slog"
	"maps"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/go-chi/chi/v5"

	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/httpx"
)

type bdTiruan struct {
	ping       error
	belumCocok bool
	migrasi    error
}

func (b bdTiruan) Ping(context.Context) error { return b.ping }

func (b bdTiruan) MigrasiCocok(context.Context) (bool, error) {
	return !b.belumCocok && b.migrasi == nil, b.migrasi
}

func panggil(t *testing.T, h http.Handler, metode, alamat string) (int, map[string]any) {
	t.Helper()
	w := httptest.NewRecorder()
	h.ServeHTTP(w, httptest.NewRequest(metode, alamat, nil))
	var isi map[string]any
	if err := json.Unmarshal(w.Body.Bytes(), &isi); err != nil {
		t.Fatalf("jawaban bukan JSON: %q", w.Body)
	}
	return w.Code, isi
}

func TestHealthTetapHidupSaatBasisDataMati(t *testing.T) {
	h := Router(slog.New(slog.DiscardHandler), "1.2.3", bdTiruan{ping: errors.New("mati")})
	status, isi := panggil(t, h, "GET", "/health")
	if status != 200 || len(isi) != 2 || isi["status"] != "ok" || isi["versi_aplikasi"] != "1.2.3" {
		t.Errorf("jawaban = %d %v", status, isi)
	}
}

func TestReady(t *testing.T) {
	for _, k := range []struct {
		nama                     string
		bd                       bdTiruan
		status                   int
		siap, basisData, migrasi bool
	}{
		{"siap", bdTiruan{}, 200, true, true, true},
		{"basis data mati", bdTiruan{ping: errors.New("rincian-internal")}, 503, false, false, false},
		{"migrasi belum lengkap", bdTiruan{belumCocok: true}, 503, false, true, false},
		{"migrasi gagal dibaca", bdTiruan{migrasi: errors.New("rincian-internal")}, 503, false, true, false},
	} {
		t.Run(k.nama, func(t *testing.T) {
			h := Router(slog.New(slog.DiscardHandler), "1", k.bd)
			status, isi := panggil(t, h, "GET", "/ready")
			harus := map[string]any{"siap": k.siap, "basis_data": k.basisData, "migrasi": k.migrasi, "penjadwal": true}
			if status != k.status || !maps.Equal(isi, harus) {
				t.Errorf("jawaban = %d %v, harus %d %v", status, isi, k.status, harus)
			}
		})
	}
}

func TestBentukGalat(t *testing.T) {
	h := Router(slog.New(slog.DiscardHandler), "1", bdTiruan{})
	for _, k := range []struct {
		metode, alamat, kode string
		status               int
	}{
		{"GET", "/api/v1/tidak-ada", "TIDAK_DITEMUKAN", 404},
		{"GET", "/api/v1/health", "TIDAK_DITEMUKAN", 404},
		{"POST", "/health", "METODE_DITOLAK", 405},
	} {
		status, isi := panggil(t, h, k.metode, k.alamat)
		if status != k.status || isi["kode"] != k.kode {
			t.Errorf("%s %s = %d %v", k.metode, k.alamat, status, isi)
		}
		if _, objek := isi["kolom"].(map[string]any); !objek || isi["id_permintaan"] == "" || isi["pesan"] == "" {
			t.Errorf("bentuk galat tidak lengkap: %v", isi)
		}
	}
}

func TestPanicMenjadi500DanLogTanpaKueri(t *testing.T) {
	var keluaran bytes.Buffer
	r := chi.NewRouter()
	r.Use(httpx.Catat(slog.New(slog.NewJSONHandler(&keluaran, nil))))
	r.Get("/uji/{id}", func(http.ResponseWriter, *http.Request) { panic("rincian-internal") })

	status, isi := panggil(t, r, "GET", "/uji/7?token=rahasia-uji")
	if status != 500 || isi["kode"] != "GALAT_SERVER" || isi["pesan"] != httpx.GalatServer.Pesan {
		t.Errorf("jawaban = %d %v", status, isi)
	}
	log := keluaran.String()
	if strings.Contains(log, "rahasia-uji") {
		t.Error("parameter kueri masuk log")
	}
	if !strings.Contains(log, `"rute":"/uji/{id}"`) || !strings.Contains(log, isi["id_permintaan"].(string)) {
		t.Errorf("log tidak lengkap: %s", log)
	}
}
