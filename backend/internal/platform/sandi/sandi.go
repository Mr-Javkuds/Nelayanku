// Package sandi memeriksa dan mengacak kata sandi (SEC-1, SEC-9).
package sandi

import (
	"errors"
	"unicode/utf8"

	"golang.org/x/crypto/bcrypt"
)

// Galat aturan panjang sandi.
var (
	ErrPendek  = errors.New("kata sandi minimal 8 karakter")
	ErrPanjang = errors.New("kata sandi maksimal 72 byte")
)

// Hash memeriksa panjang sandi, lalu mengembalikan hash bcrypt-nya. Sandi yang
// terlalu panjang ditolak, tidak dipotong.
func Hash(s string) (string, error) {
	if utf8.RuneCountInString(s) < 8 {
		return "", ErrPendek
	}
	if len(s) > 72 {
		return "", ErrPanjang
	}
	h, err := bcrypt.GenerateFromPassword([]byte(s), bcrypt.DefaultCost)
	return string(h), err
}
