package app

import (
	"context"
	"errors"
	"io"
	"strings"
	"sync"
	"testing"

	"golang.org/x/crypto/bcrypt"

	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/db/dbuji"
	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/sandi"
)

func sandiTiruan(isi ...string) func() (string, error) {
	return func() (string, error) {
		if len(isi) == 0 {
			return "", io.EOF
		}
		s := isi[0]
		isi = isi[1:]
		return s, nil
	}
}

func TestTanyaAdmin(t *testing.T) {
	var layar strings.Builder
	a, err := TanyaAdmin(strings.NewReader(" admin.uji \r\nAdmin Uji\n"), &layar, sandiTiruan(" sandi uji ", " sandi uji "))
	// Spasi di kata sandi adalah bagian dari sandinya, jadi tidak dipangkas.
	if harus := (AdminBaru{"admin.uji", "Admin Uji", " sandi uji "}); err != nil || a != harus {
		t.Errorf("hasil = %+v, %v", a, err)
	}
	if strings.Contains(layar.String(), "sandi uji") {
		t.Error("kata sandi tampil di layar")
	}
	if _, err := TanyaAdmin(strings.NewReader("admin\nAdmin\n"), io.Discard, sandiTiruan("12345678", "12345679")); !errors.Is(err, ErrSandiTidakSama) {
		t.Errorf("sandi berbeda: %v", err)
	}
	if _, err := TanyaAdmin(strings.NewReader("admin\n"), io.Discard, sandiTiruan()); !errors.Is(err, io.EOF) {
		t.Errorf("masukan terputus: %v", err)
	}
}

func TestBuatAdminMenolakIsianSalah(t *testing.T) {
	for _, k := range []struct {
		nama  string
		a     AdminBaru
		galat error
	}{
		{"nama pengguna pendek", AdminBaru{"abc", "Admin", "12345678"}, ErrNamaPengguna},
		{"nama pengguna panjang", AdminBaru{strings.Repeat("a", 51), "Admin", "12345678"}, ErrNamaPengguna},
		{"nama lengkap kosong", AdminBaru{"admin", "", "12345678"}, ErrNamaLengkap},
		{"nama lengkap panjang", AdminBaru{"admin", strings.Repeat("a", 101), "12345678"}, ErrNamaLengkap},
		{"sandi pendek", AdminBaru{"admin", "Admin", "1234567"}, sandi.ErrPendek},
		{"sandi panjang", AdminBaru{"admin", "Admin", strings.Repeat("a", 73)}, sandi.ErrPanjang},
	} {
		// Isian salah ditolak sebelum basis data disentuh.
		if err := BuatAdmin(context.Background(), nil, k.a); !errors.Is(err, k.galat) {
			t.Errorf("%s: galat = %v, harus %v", k.nama, err, k.galat)
		}
	}
}

func TestBuatAdmin(t *testing.T) {
	pool := dbuji.Termigrasi(t)
	ctx := context.Background()

	if _, err := pool.Exec(ctx, `INSERT INTO pengguna (nama_pengguna, nama_lengkap, kata_sandi_hash, peran)
		VALUES ('pengelola.uji', 'Pengelola', 'x', 'PENGELOLA')`); err != nil {
		t.Fatal(err)
	}
	if err := BuatAdmin(ctx, pool, AdminBaru{"pengelola.uji", "Admin", "sandi-uji"}); !errors.Is(err, ErrNamaDipakai) {
		t.Errorf("nama kembar: %v", err)
	}

	// Dijalankan bersamaan: hanya satu yang boleh berhasil.
	nama := []string{"admin.satu", "admin.dua", "admin.tiga", "admin.empat"}
	galat := make([]error, len(nama))
	var tunggu sync.WaitGroup
	for i, n := range nama {
		tunggu.Go(func() { galat[i] = BuatAdmin(ctx, pool, AdminBaru{n, "Admin", "sandi-uji"}) })
	}
	tunggu.Wait()
	berhasil := 0
	for _, err := range galat {
		if err == nil {
			berhasil++
		} else if !errors.Is(err, ErrAdminSudahAda) {
			t.Errorf("galat = %v", err)
		}
	}
	if berhasil != 1 {
		t.Errorf("%d perintah berhasil, harus 1", berhasil)
	}

	var jumlah int
	var hash string
	if err := pool.QueryRow(ctx, `SELECT count(*), min(kata_sandi_hash) FROM pengguna WHERE peran = 'ADMIN' AND aktif`).Scan(&jumlah, &hash); err != nil {
		t.Fatal(err)
	}
	if jumlah != 1 || bcrypt.CompareHashAndPassword([]byte(hash), []byte("sandi-uji")) != nil {
		t.Errorf("jumlah Admin = %d, atau hash tidak cocok", jumlah)
	}
}
