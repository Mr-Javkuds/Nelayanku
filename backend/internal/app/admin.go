package app

import (
	"bufio"
	"context"
	"errors"
	"fmt"
	"io"
	"strings"
	"unicode/utf8"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/sandi"
)

// Galat pembuatan Admin pertama.
var (
	ErrAdminSudahAda  = errors.New("akun Admin sudah ada, perintah ini hanya untuk Admin pertama")
	ErrNamaDipakai    = errors.New("nama pengguna sudah dipakai")
	ErrNamaPengguna   = errors.New("nama pengguna harus 4 sampai 50 karakter")
	ErrNamaLengkap    = errors.New("nama lengkap harus 1 sampai 100 karakter")
	ErrSandiTidakSama = errors.New("kedua kata sandi tidak sama")
)

const (
	kunciAdminPertama = 20270102
	kodeNilaiKembar   = "23505"
)

// AdminBaru adalah isian perintah buat-admin.
type AdminBaru struct{ NamaPengguna, NamaLengkap, Sandi string }

// TanyaAdmin meminta isian akun. bacaSandi membaca tanpa menampilkan ketikan.
func TanyaAdmin(masuk io.Reader, keluar io.Writer, bacaSandi func() (string, error)) (AdminBaru, error) {
	var a AdminBaru
	baris := bufio.NewReader(masuk)
	for _, p := range []struct {
		label string
		isi   *string
	}{{"Nama pengguna: ", &a.NamaPengguna}, {"Nama lengkap: ", &a.NamaLengkap}} {
		_, _ = fmt.Fprint(keluar, p.label)
		teks, err := baris.ReadString('\n')
		if err != nil {
			return AdminBaru{}, fmt.Errorf("membaca isian: %w", err)
		}
		*p.isi = strings.TrimSpace(teks)
	}
	var ulang string
	for _, p := range []struct {
		label string
		isi   *string
	}{{"Kata sandi: ", &a.Sandi}, {"Ulangi kata sandi: ", &ulang}} {
		_, _ = fmt.Fprint(keluar, p.label)
		teks, err := bacaSandi()
		_, _ = fmt.Fprintln(keluar)
		if err != nil {
			return AdminBaru{}, fmt.Errorf("membaca kata sandi: %w", err)
		}
		*p.isi = teks
	}
	if a.Sandi != ulang {
		return AdminBaru{}, ErrSandiTidakSama
	}
	return a, nil
}

// BuatAdmin menyimpan akun Admin pertama (SYS-AUTH-7). Ditolak bila sudah ada
// akun Admin, termasuk bila perintahnya dijalankan dua kali bersamaan.
func BuatAdmin(ctx context.Context, pool *pgxpool.Pool, a AdminBaru) error {
	if n := utf8.RuneCountInString(a.NamaPengguna); n < 4 || n > 50 {
		return ErrNamaPengguna
	}
	if n := utf8.RuneCountInString(a.NamaLengkap); n < 1 || n > 100 {
		return ErrNamaLengkap
	}
	hash, err := sandi.Hash(a.Sandi)
	if err != nil {
		return err
	}
	return pgx.BeginFunc(ctx, pool, func(tx pgx.Tx) error {
		if _, err := tx.Exec(ctx, `SELECT pg_advisory_xact_lock($1)`, kunciAdminPertama); err != nil {
			return err
		}
		var ada bool
		if err := tx.QueryRow(ctx, `SELECT EXISTS (SELECT FROM pengguna WHERE peran = 'ADMIN')`).Scan(&ada); err != nil {
			return err
		}
		if ada {
			return ErrAdminSudahAda
		}
		_, err := tx.Exec(ctx,
			`INSERT INTO pengguna (nama_pengguna, nama_lengkap, kata_sandi_hash, peran) VALUES ($1, $2, $3, 'ADMIN')`,
			a.NamaPengguna, a.NamaLengkap, hash)
		var galat *pgconn.PgError
		if errors.As(err, &galat) && galat.Code == kodeNilaiKembar {
			return ErrNamaDipakai
		}
		return err
	})
}
