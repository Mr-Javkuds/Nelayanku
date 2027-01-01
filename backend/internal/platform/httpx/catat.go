package httpx

import (
	"context"
	"crypto/rand"
	"log/slog"
	"net/http"
	"runtime/debug"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"
)

type kunciPermintaan struct{}

type permintaan struct {
	id         string
	idPengguna string
}

func dariContext(ctx context.Context) *permintaan {
	p, _ := ctx.Value(kunciPermintaan{}).(*permintaan)
	return p
}

// IDPermintaan mengembalikan id untuk mencari kejadian di log.
func IDPermintaan(ctx context.Context) string {
	if p := dariContext(ctx); p != nil {
		return p.id
	}
	return ""
}

// CatatPengguna menambahkan id pengguna ke log permintaan ini.
func CatatPengguna(ctx context.Context, id string) {
	if p := dariContext(ctx); p != nil {
		p.idPengguna = id
	}
}

// Catat memberi id pada tiap permintaan, menulis satu baris log, dan mengubah
// panic menjadi galat 500. Yang dicatat adalah pola rute, bukan alamat lengkap,
// sehingga parameter kueri tidak masuk log (SRD 14).
func Catat(log *slog.Logger) func(http.Handler) http.Handler {
	return func(berikut http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			mulai := time.Now()
			p := &permintaan{id: rand.Text()}
			r = r.WithContext(context.WithValue(r.Context(), kunciPermintaan{}, p))
			ww := middleware.NewWrapResponseWriter(w, r.ProtoMajor)

			defer func() {
				sebab := recover()
				if sebab != nil && sebab != http.ErrAbortHandler {
					log.Error("panic", "id_permintaan", p.id, "sebab", sebab, "tumpukan", string(debug.Stack()))
					if ww.Status() == 0 {
						TulisGalat(ww, r, GalatServer)
					}
				}
				status := ww.Status()
				if status == 0 {
					status = http.StatusOK
				}
				rute := ""
				if rc := chi.RouteContext(r.Context()); rc != nil {
					rute = rc.RoutePattern()
				}
				tingkat := slog.LevelInfo
				if status >= 500 {
					tingkat = slog.LevelError
				}
				log.Log(r.Context(), tingkat, "permintaan",
					"id_permintaan", p.id,
					"metode", r.Method,
					"rute", rute,
					"status", status,
					"durasi_ms", time.Since(mulai).Milliseconds(),
					"id_pengguna", p.idPengguna,
				)
				if sebab == http.ErrAbortHandler {
					panic(sebab)
				}
			}()
			berikut.ServeHTTP(ww, r)
		})
	}
}
