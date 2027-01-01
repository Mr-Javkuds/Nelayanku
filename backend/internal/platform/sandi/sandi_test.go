package sandi

import (
	"errors"
	"strings"
	"testing"

	"golang.org/x/crypto/bcrypt"
)

func TestHash(t *testing.T) {
	for _, k := range []struct {
		nama, sandi string
		galat       error
	}{
		{"7 karakter", "1234567", ErrPendek},
		{"4 karakter 8 byte", "éééé", ErrPendek},
		{"8 karakter", "12345678", nil},
		{"72 byte", strings.Repeat("a", 72), nil},
		{"73 byte", strings.Repeat("a", 73), ErrPanjang},
		{"37 karakter 74 byte", strings.Repeat("é", 37), ErrPanjang},
	} {
		t.Run(k.nama, func(t *testing.T) {
			h, err := Hash(k.sandi)
			if !errors.Is(err, k.galat) {
				t.Fatalf("galat = %v, harus %v", err, k.galat)
			}
			if err == nil && bcrypt.CompareHashAndPassword([]byte(h), []byte(k.sandi)) != nil {
				t.Error("hash tidak cocok dengan sandinya")
			}
		})
	}
}
