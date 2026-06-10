package main

import (
	"context"
	"log/slog"
	"os"
	"os/signal"
	"syscall"

	"github.com/caarlos0/env/v11"
	"github.com/nawar1313/ghosn/backend/internal/store"
)

type config struct {
	DatabaseURL string `env:"DATABASE_URL,required"`
	MQTTBroker  string `env:"MQTT_BROKER" envDefault:"tcp://localhost:1883"`
	JWTSecret   string `env:"JWT_SECRET,required"`
	Env         string `env:"ENV" envDefault:"development"`
	FCMCredFile string `env:"FCM_CRED_FILE"`
}

func main() {
	var cfg config
	if err := env.Parse(&cfg); err != nil {
		slog.Error("config", "err", err)
		os.Exit(1)
	}

	db, err := store.Connect(cfg.DatabaseURL)
	if err != nil {
		slog.Error("db connect", "err", err)
		os.Exit(1)
	}
	defer db.Close()

	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	slog.Info("worker started")

	// River workers and MQTT subscriber registered here in M3+
	<-ctx.Done()
	slog.Info("worker stopped")
}
