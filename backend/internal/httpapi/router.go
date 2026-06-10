package httpapi

import (
	"net/http"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"
	"github.com/jackc/pgx/v5/pgxpool"
)

func NewRouter(db *pgxpool.Pool, jwtSecret string) http.Handler {
	r := chi.NewRouter()

	r.Use(middleware.RequestID)
	r.Use(middleware.RealIP)
	r.Use(middleware.Logger)
	r.Use(middleware.Recoverer)
	r.Use(corsMiddleware)

	r.Get("/health", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, map[string]string{"status": "ok"})
	})

	r.Route("/api/v1", func(r chi.Router) {
		// Auth routes — M1
		r.Route("/auth", func(r chi.Router) {
			r.Post("/request-otp", notImplemented)
			r.Post("/verify-otp", notImplemented)
			r.Post("/refresh", notImplemented)
			r.Post("/logout", notImplemented)
		})

		// Authenticated routes
		r.Group(func(r chi.Router) {
			r.Use(jwtMiddleware(jwtSecret))

			// User
			r.Get("/me", notImplemented)
			r.Patch("/me", notImplemented)

			// Store — M2
			r.Get("/products", notImplemented)
			r.Get("/products/{id}", notImplemented)

			// Orders — M2
			r.Post("/orders", notImplemented)
			r.Get("/orders", notImplemented)
			r.Get("/orders/{id}", notImplemented)

			// Payments — M2
			r.Post("/payments/webhook/{provider}", notImplemented)

			// My plants — M3
			r.Post("/plants/claim", notImplemented)
			r.Get("/plants", notImplemented)
			r.Get("/plants/{id}", notImplemented)
			r.Post("/plants/{id}/care", notImplemented)
			r.Post("/plants/{id}/photo", notImplemented)

			// Devices — M5
			r.Post("/devices/claim-token", notImplemented)
			r.Post("/devices", notImplemented)
			r.Get("/devices/{id}", notImplemented)
			r.Post("/devices/{id}/water", notImplemented)

			// Game — M4
			r.Get("/game/state", notImplemented)
			r.Get("/game/achievements", notImplemented)

			// Notifications
			r.Get("/notifications", notImplemented)
			r.Post("/notifications/read/{id}", notImplemented)
		})
	})

	// Internal endpoints (EMQX auth hooks, not exposed publicly)
	r.Route("/internal", func(r chi.Router) {
		r.Post("/mqtt/auth", notImplemented)
		r.Post("/mqtt/acl", notImplemented)
	})

	// Admin dashboard — M2
	r.Route("/admin", func(r chi.Router) {
		r.Use(adminSessionMiddleware)
		r.Get("/", func(w http.ResponseWriter, r *http.Request) {
			http.Redirect(w, r, "/admin/orders", http.StatusFound)
		})
		r.Get("/orders", notImplemented)
		r.Get("/catalog", notImplemented)
		r.Get("/customers", notImplemented)
		r.Get("/devices", notImplemented)
	})

	return r
}

func notImplemented(w http.ResponseWriter, r *http.Request) {
	writeJSON(w, http.StatusNotImplemented, map[string]string{
		"code":    "not_implemented",
		"message": "Coming soon",
	})
}
