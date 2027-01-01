package config

import (
	"strings"
	"testing"
)

func lingkungan(ubah map[string]string) func(string) string {
	isi := map[string]string{
		"APP_ENV":      "local",
		"APP_VERSION":  "0.1.0",
		"DATABASE_URL": "postgres://rahasia-uji@localhost/x",
		"NOTIF_DRIVER": "mock",
	}
	for k, v := range ubah {
		isi[k] = v
	}
	return func(k string) string { return isi[k] }
}

func TestMuatBawaan(t *testing.T) {
	c, err := Muat(lingkungan(nil))
	if err != nil {
		t.Fatal(err)
	}
	if c.HTTPAddr != ":8080" {
		t.Errorf("HTTPAddr = %q", c.HTTPAddr)
	}
}

func TestMuatProduksi(t *testing.T) {
	c, err := Muat(lingkungan(map[string]string{
		"APP_ENV": "production", "NOTIF_DRIVER": "fcm",
		"FCM_CREDENTIALS_FILE": "/run/fcm.json", "TRUSTED_PROXY": "10.0.0.2",
	}))
	if err != nil {
		t.Fatal(err)
	}
	if c.TrustedProxy.String() != "10.0.0.2/32" {
		t.Errorf("TrustedProxy = %s", c.TrustedProxy)
	}
}

func TestMuatMenolak(t *testing.T) {
	kasus := map[string]struct {
		ubah  map[string]string
		pesan string
	}{
		"APP_ENV kosong":      {map[string]string{"APP_ENV": ""}, "APP_ENV wajib"},
		"APP_VERSION kosong":  {map[string]string{"APP_VERSION": " "}, "APP_VERSION wajib"},
		"DATABASE_URL kosong": {map[string]string{"DATABASE_URL": ""}, "DATABASE_URL wajib"},
		"NOTIF_DRIVER kosong": {map[string]string{"NOTIF_DRIVER": ""}, "NOTIF_DRIVER wajib"},
		"APP_ENV asing":       {map[string]string{"APP_ENV": "prod"}, "APP_ENV harus"},
		"driver asing":        {map[string]string{"NOTIF_DRIVER": "sms"}, "NOTIF_DRIVER harus"},
		"fcm tanpa berkas":    {map[string]string{"NOTIF_DRIVER": "fcm"}, "FCM_CREDENTIALS_FILE wajib"},
		"mock di production":  {map[string]string{"APP_ENV": "production", "TRUSTED_PROXY": "10.0.0.2"}, "mock tidak boleh"},
		"staging tanpa proxy": {map[string]string{"APP_ENV": "staging"}, "TRUSTED_PROXY wajib"},
		"proxy salah":         {map[string]string{"TRUSTED_PROXY": "caddy"}, "TRUSTED_PROXY harus"},
	}
	for nama, k := range kasus {
		t.Run(nama, func(t *testing.T) {
			_, err := Muat(lingkungan(k.ubah))
			if err == nil {
				t.Fatal("seharusnya ditolak")
			}
			if !strings.Contains(err.Error(), k.pesan) {
				t.Errorf("galat = %q, harus memuat %q", err, k.pesan)
			}
			if strings.Contains(err.Error(), "rahasia-uji") {
				t.Error("galat memuat isi DATABASE_URL")
			}
		})
	}
}

func TestMuatSeed(t *testing.T) {
	for env, pesan := range map[string]string{
		"local": "", "demo": "",
		"staging": "tidak boleh", "production": "tidak boleh", " production ": "tidak boleh", "": "APP_ENV harus", "prod": "APP_ENV harus",
	} {
		_, err := MuatSeed(lingkungan(map[string]string{"APP_ENV": env}))
		if pesan == "" && err != nil {
			t.Errorf("%q: %v", env, err)
		}
		if pesan != "" && (err == nil || !strings.Contains(err.Error(), pesan)) {
			t.Errorf("%q: galat = %v, harus memuat %q", env, err, pesan)
		}
	}
	if _, err := MuatSeed(lingkungan(map[string]string{"DATABASE_URL": ""})); err == nil {
		t.Error("DATABASE_URL kosong seharusnya ditolak")
	}
}

// Migrasi tidak boleh diam-diam memakai akun aplikasi.
func TestMuatMigrasiTidakMemakaiDatabaseURL(t *testing.T) {
	if _, err := MuatMigrasi(lingkungan(nil)); err == nil || !strings.Contains(err.Error(), "MIGRATE_DATABASE_URL wajib") {
		t.Errorf("galat = %v", err)
	}
	url, err := MuatMigrasi(lingkungan(map[string]string{"MIGRATE_DATABASE_URL": "postgres://pemilik@localhost/x"}))
	if err != nil || url != "postgres://pemilik@localhost/x" {
		t.Errorf("hasil = %q, %v", url, err)
	}
}
