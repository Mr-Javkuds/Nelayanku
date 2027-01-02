package db

import (
	"context"
	"errors"
	"fmt"
	"io/fs"
	"log/slog"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"
	"github.com/pressly/goose/v3/lock"

	berkas "github.com/Mr-Javkuds/Nelayanku/backend/db"
)

// Migrasikan menjalankan semua migrasi yang belum dijalankan. Skema tidak
// pernah diturunkan dari sini (SRD 11.3). Proses lain yang memanggilnya
// bersamaan menunggu giliran.
func Migrasikan(ctx context.Context, url string, log *slog.Logger) error {
	cfg, err := pgx.ParseConfig(url)
	if err != nil {
		// Galat aslinya tidak diteruskan karena bisa memuat potongan URL.
		return errors.New("MIGRATE_DATABASE_URL tidak dapat dibaca")
	}
	bd := stdlib.OpenDB(*cfg)
	defer func() { _ = bd.Close() }()

	// Coba ambil kunci tiap 1 detik, paling lama 5 menit.
	kunci, err := lock.NewPostgresSessionLocker(lock.WithLockTimeout(1, 300))
	if err != nil {
		return err
	}
	sumber, err := fs.Sub(berkas.Migrasi, "migrations")
	if err != nil {
		return err
	}
	p, err := goose.NewProvider(goose.DialectPostgres, bd, sumber, goose.WithSessionLocker(kunci))
	if err != nil {
		return fmt.Errorf("membaca berkas migrasi: %w", err)
	}
	hasil, err := p.Up(ctx)
	if err != nil {
		return fmt.Errorf("menjalankan migrasi: %w", err)
	}
	for _, h := range hasil {
		log.Info("migrasi dijalankan", "berkas", h.Source.Path, "durasi_ms", h.Duration.Milliseconds())
	}
	log.Info("migrasi selesai", "jumlah_baru", len(hasil))
	return nil
}

// Pemeriksa menjawab pertanyaan /ready tentang basis data.
type Pemeriksa struct {
	pool  *pgxpool.Pool
	versi []int64
}

// PemeriksaBaru mencatat versi migrasi yang dibutuhkan program ini.
func PemeriksaBaru(pool *pgxpool.Pool) (*Pemeriksa, error) {
	nama, err := fs.Glob(berkas.Migrasi, "migrations/*.sql")
	if err != nil {
		return nil, err
	}
	p := &Pemeriksa{pool: pool}
	for _, n := range nama {
		v, err := goose.NumericComponent(n)
		if err != nil {
			return nil, fmt.Errorf("nama berkas migrasi %s: %w", n, err)
		}
		p.versi = append(p.versi, v)
	}
	return p, nil
}

// Ping memeriksa apakah basis data terjangkau.
func (p *Pemeriksa) Ping(ctx context.Context) error { return p.pool.Ping(ctx) }

// MigrasiCocok memeriksa apakah semua migrasi yang dibutuhkan sudah berjalan.
// Migrasi yang lebih baru dari program ini diterima, supaya server versi
// sebelumnya tetap siap setelah rollback (SRD 11.4).
func (p *Pemeriksa) MigrasiCocok(ctx context.Context) (bool, error) {
	var jumlah int
	err := p.pool.QueryRow(ctx,
		`SELECT count(DISTINCT version_id) FROM goose_db_version WHERE is_applied AND version_id = ANY($1)`,
		p.versi).Scan(&jumlah)
	var galat *pgconn.PgError
	if errors.As(err, &galat) && galat.Code == "42P01" {
		return false, nil // Tabel versi belum ada: migrasi belum pernah dijalankan.
	}
	if err != nil {
		return false, err
	}
	return jumlah == len(p.versi), nil
}
