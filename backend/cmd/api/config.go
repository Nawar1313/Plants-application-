package main

import (
	"log/slog"
	"os"

	"github.com/caarlos0/env/v11"
)

type config struct {
	DatabaseURL   string `env:"DATABASE_URL,required"`
	JWTSecret     string `env:"JWT_SECRET,required"`
	Port          string `env:"PORT" envDefault:"8080"`
	Env           string `env:"ENV" envDefault:"development"`
	AdminEmail    string `env:"ADMIN_EMAIL"`
	AdminPassword string `env:"ADMIN_PASSWORD"`
	FCMCredFile   string `env:"FCM_CRED_FILE"`
	SentryDSN     string `env:"SENTRY_DSN"`
}

func mustLoadConfig() config {
	var cfg config
	if err := env.Parse(&cfg); err != nil {
		slog.Error("config", "err", err)
		os.Exit(1)
	}
	return cfg
}
