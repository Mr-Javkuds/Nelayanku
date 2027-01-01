// Package db membuka koneksi PostgreSQL.
package db

import (
	"context"
	"errors"

	"github.com/jackc/pgx/v5/pgxpool"
)

// Buka menyiapkan kumpulan koneksi. Koneksi baru dibuat saat pertama dipakai,
// jadi server tetap bisa menjawab /health ketika basis data belum siap.
func Buka(ctx context.Context, url string) (*pgxpool.Pool, error) {
	cfg, err := pgxpool.ParseConfig(url)
	if err != nil {
		// Galat aslinya tidak diteruskan karena bisa memuat potongan URL.
		return nil, errors.New("DATABASE_URL tidak dapat dibaca")
	}
	return pgxpool.NewWithConfig(ctx, cfg)
}
