// Package config membaca konfigurasi server dari variabel lingkungan (SRD 11.2).
package config

import (
	"errors"
	"fmt"
	"net/netip"
	"strings"
)

// Config berisi konfigurasi untuk perintah serve.
type Config struct {
	AppEnv             string
	AppVersion         string
	HTTPAddr           string
	DatabaseURL        string
	NotifDriver        string
	FCMCredentialsFile string
	// TrustedProxy kosong di local dan demo, karena tidak ada proxy di depan server.
	TrustedProxy netip.Prefix
}

// Muat membaca dan memeriksa semua variabel sekaligus, supaya semua yang salah
// terlihat dalam satu kali jalan. Pesan galat tidak memuat nilai variabel.
func Muat(ambil func(string) string) (Config, error) {
	var galat []error
	baca := func(nama string) string { return strings.TrimSpace(ambil(nama)) }
	wajib := func(nama string) string {
		nilai := baca(nama)
		if nilai == "" {
			galat = append(galat, fmt.Errorf("%s wajib diisi", nama))
		}
		return nilai
	}

	c := Config{
		AppEnv:             wajib("APP_ENV"),
		AppVersion:         wajib("APP_VERSION"),
		HTTPAddr:           baca("HTTP_ADDR"),
		DatabaseURL:        wajib("DATABASE_URL"),
		NotifDriver:        wajib("NOTIF_DRIVER"),
		FCMCredentialsFile: baca("FCM_CREDENTIALS_FILE"),
	}
	if c.HTTPAddr == "" {
		c.HTTPAddr = ":8080"
	}

	switch c.AppEnv {
	case "", "local", "demo", "staging", "production":
	default:
		galat = append(galat, errors.New("APP_ENV harus local, demo, staging, atau production"))
	}

	switch c.NotifDriver {
	case "":
	case "mock":
		if c.AppEnv == "production" {
			galat = append(galat, errors.New("NOTIF_DRIVER mock tidak boleh dipakai di production"))
		}
	case "fcm":
		if c.FCMCredentialsFile == "" {
			galat = append(galat, errors.New("FCM_CREDENTIALS_FILE wajib diisi bila NOTIF_DRIVER fcm"))
		}
	default:
		galat = append(galat, errors.New("NOTIF_DRIVER harus mock atau fcm"))
	}

	proxy := baca("TRUSTED_PROXY")
	if proxy == "" {
		if c.AppEnv == "staging" || c.AppEnv == "production" {
			galat = append(galat, errors.New("TRUSTED_PROXY wajib diisi di staging dan production"))
		}
	} else if p, err := bacaProxy(proxy); err != nil {
		galat = append(galat, errors.New("TRUSTED_PROXY harus berupa alamat IP atau CIDR"))
	} else {
		c.TrustedProxy = p
	}

	if len(galat) > 0 {
		return Config{}, errors.Join(galat...)
	}
	return c, nil
}

func bacaProxy(s string) (netip.Prefix, error) {
	if strings.Contains(s, "/") {
		return netip.ParsePrefix(s)
	}
	a, err := netip.ParseAddr(s)
	if err != nil {
		return netip.Prefix{}, err
	}
	return a.Prefix(a.BitLen())
}
