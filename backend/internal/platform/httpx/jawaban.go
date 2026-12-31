// Package httpx berisi bentuk jawaban, galat, dan middleware HTTP bersama.
package httpx

import (
	"encoding/json"
	"log/slog"
	"net/http"
)

// Galat adalah galat yang dikirim ke klien (SRD 3.2). Bentuknya mengikuti
// skema Galat di contracts/openapi.yaml.
type Galat struct {
	Status int
	Kode   string
	Pesan  string
	Kolom  map[string]string
}

func (g *Galat) Error() string { return g.Kode + ": " + g.Pesan }

// Galat umum. Kode dan pesannya sama dengan kontrak.
var (
	SesiHabis      = &Galat{Status: http.StatusUnauthorized, Kode: "SESI_HABIS", Pesan: "Sesi berakhir. Silakan login lagi."}
	AksesDitolak   = &Galat{Status: http.StatusForbidden, Kode: "AKSES_DITOLAK", Pesan: "Hak akses tidak mencukupi."}
	TidakDitemukan = &Galat{Status: http.StatusNotFound, Kode: "TIDAK_DITEMUKAN", Pesan: "Data tidak ditemukan."}
	GalatServer    = &Galat{Status: http.StatusInternalServerError, Kode: "GALAT_SERVER", Pesan: "Terjadi gangguan. Coba lagi nanti."}

	// Dua kode berikut belum tercantum di kontrak.
	MetodeDitolak = &Galat{Status: http.StatusMethodNotAllowed, Kode: "METODE_DITOLAK", Pesan: "Permintaan tidak didukung."}
	BelumSiap     = &Galat{Status: http.StatusServiceUnavailable, Kode: "BELUM_SIAP", Pesan: "Server belum siap."}
)

// TulisJSON mengirim isi sebagai JSON.
func TulisJSON(w http.ResponseWriter, status int, isi any) {
	data, err := json.Marshal(isi)
	if err != nil {
		slog.Error("jawaban gagal dibentuk", "galat", err)
		http.Error(w, http.StatusText(http.StatusInternalServerError), http.StatusInternalServerError)
		return
	}
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	_, _ = w.Write(data) // Klien yang sudah memutus koneksi tidak perlu ditangani.
}

// TulisGalat mengirim galat beserta id permintaannya.
func TulisGalat(w http.ResponseWriter, r *http.Request, g *Galat) {
	kolom := g.Kolom
	if kolom == nil {
		kolom = map[string]string{}
	}
	TulisJSON(w, g.Status, struct {
		Kode         string            `json:"kode"`
		Pesan        string            `json:"pesan"`
		Kolom        map[string]string `json:"kolom"`
		IDPermintaan string            `json:"id_permintaan"`
	}{g.Kode, g.Pesan, kolom, IDPermintaan(r.Context())})
}
