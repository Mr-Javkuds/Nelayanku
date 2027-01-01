package db

import (
	"context"
	"fmt"
	"io/fs"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

// Isi menjalankan semua berkas .sql di sumber, urut nama berkas, dalam satu
// transaksi. Bila satu berkas gagal, tidak ada data yang tersimpan.
func Isi(ctx context.Context, pool *pgxpool.Pool, sumber fs.FS) ([]string, error) {
	nama, err := fs.Glob(sumber, "*.sql")
	if err != nil {
		return nil, err
	}
	err = pgx.BeginFunc(ctx, pool, func(tx pgx.Tx) error {
		for _, n := range nama {
			isi, err := fs.ReadFile(sumber, n)
			if err != nil {
				return err
			}
			// Exec milik PgConn menerima banyak perintah dalam satu berkas.
			if _, err := tx.Conn().PgConn().Exec(ctx, string(isi)).ReadAll(); err != nil {
				return fmt.Errorf("menjalankan %s: %w", n, err)
			}
		}
		return nil
	})
	if err != nil {
		return nil, err
	}
	return nama, nil
}
