package app

import (
	"context"
	"io"
	"log/slog"
	"net"
	"net/http"
	"testing"
	"time"
)

func TestLayaniMenungguPermintaanSelesai(t *testing.T) {
	pendengar, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	masuk, lepas := make(chan struct{}), make(chan struct{})
	h := http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		close(masuk)
		<-lepas
		_, _ = io.WriteString(w, "selesai")
	})
	ctx, hentikan := context.WithCancel(context.Background())
	defer hentikan()
	berhenti := make(chan error, 1)
	go func() { berhenti <- layani(ctx, pendengar, h, slog.New(slog.DiscardHandler)) }()

	jawaban := make(chan string, 1)
	go func() {
		res, err := http.Get("http://" + pendengar.Addr().String())
		if err != nil {
			jawaban <- err.Error()
			return
		}
		defer func() { _ = res.Body.Close() }()
		isi, _ := io.ReadAll(res.Body)
		jawaban <- string(isi)
	}()

	<-masuk
	hentikan()
	select {
	case err := <-berhenti:
		t.Fatalf("server berhenti sebelum permintaan selesai: %v", err)
	case <-time.After(100 * time.Millisecond):
	}
	close(lepas)
	if isi := <-jawaban; isi != "selesai" {
		t.Errorf("jawaban = %q", isi)
	}
	if err := <-berhenti; err != nil {
		t.Errorf("layani = %v", err)
	}
}
