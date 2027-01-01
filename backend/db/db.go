// Package db menyematkan berkas migrasi dan data contoh ke dalam program.
package db

import "embed"

// Migrasi berisi migrasi goose di folder migrations.
//
//go:embed migrations/*.sql
var Migrasi embed.FS

// Seed berisi data contoh di folder seed, dijalankan urut nama berkas.
//
//go:embed all:seed
var Seed embed.FS
