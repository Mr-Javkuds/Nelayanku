// Command nelayanku adalah server NelayanKU beserta perintah administrasinya.
package main

import (
	"context"
	"fmt"
	"log/slog"
	"os"
	"os/signal"
	"syscall"

	"github.com/Mr-Javkuds/Nelayanku/backend/internal/app"
	"github.com/Mr-Javkuds/Nelayanku/backend/internal/platform/config"
)

func main() {
	if len(os.Args) != 2 || os.Args[1] != "serve" {
		fmt.Fprintln(os.Stderr, "Pakai: nelayanku serve")
		os.Exit(2)
	}
	log := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	slog.SetDefault(log)
	if err := serve(log); err != nil {
		log.Error("server gagal berjalan", "galat", err)
		os.Exit(1)
	}
}

func serve(log *slog.Logger) error {
	cfg, err := config.Muat(os.Getenv)
	if err != nil {
		return err
	}
	ctx, batal := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer batal()
	return app.Serve(ctx, cfg, log)
}
