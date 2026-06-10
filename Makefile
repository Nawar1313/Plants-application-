.PHONY: up down backend-run worker-run test test-backend test-app migrate-up migrate-down sqlc templ app-run

# --- Dev environment ---
up:
	docker compose up -d

down:
	docker compose down

# --- Backend ---
backend-run:
	cd backend && go run ./cmd/api

worker-run:
	cd backend && go run ./cmd/worker

test-backend:
	cd backend && go test ./... -race -count=1

migrate-up:
	cd backend && go run github.com/golang-migrate/migrate/v4/cmd/migrate@latest \
		-path db/migrations -database "$${DATABASE_URL}" up

migrate-down:
	cd backend && go run github.com/golang-migrate/migrate/v4/cmd/migrate@latest \
		-path db/migrations -database "$${DATABASE_URL}" down 1

sqlc:
	cd backend && sqlc generate

templ:
	cd backend && templ generate ./internal/admin/...

# --- Flutter app ---
app-run:
	cd app && flutter run

test-app:
	cd app && flutter test

# --- All tests ---
test: test-backend test-app

# --- Firmware ---
firmware-build:
	cd firmware && pio run

firmware-test:
	cd firmware && pio test -e native
