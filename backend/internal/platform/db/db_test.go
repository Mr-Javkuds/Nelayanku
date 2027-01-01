package db

import (
	"context"
	"os"
	"strings"
	"testing"
	"time"
)

func TestBukaMenolakURLSalahTanpaMembocorkannya(t *testing.T) {
	_, err := Buka(context.Background(), "postgres://pengguna:rahasia-uji@localhost:bukanport/x")
	if err == nil {
		t.Fatal("seharusnya ditolak")
	}
	if strings.Contains(err.Error(), "rahasia-uji") {
		t.Error("galat memuat isi URL")
	}
}

func TestBukaTerhubung(t *testing.T) {
	url := os.Getenv("DATABASE_URL")
	if url == "" {
		t.Skip("DATABASE_URL kosong, tes integrasi dilewati")
	}
	ctx, batal := context.WithTimeout(context.Background(), 10*time.Second)
	defer batal()
	pool, err := Buka(ctx, url)
	if err != nil {
		t.Fatal(err)
	}
	defer pool.Close()
	if err := pool.Ping(ctx); err != nil {
		t.Fatal(err)
	}
}
