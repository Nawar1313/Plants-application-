# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Ghosn (غصن)** — A plant store app with virtual pet-style plant care and IoT sensor integration.
- Owner sells real plants and hardware sensor kits; customers order via the app, plants are delivered personally.
- Each physical plant has a unique QR code. Scanning it claims the plant and creates a virtual pet avatar (Pou-style) with mood states, care reminders, and a points/streak/achievement game.
- Optional ESP32 sensor kits (sold separately) connect via BLE for setup and WiFi/MQTT for remote monitoring and automated watering.
- Arabic (default) + English, full RTL support throughout.

## Monorepo Structure

```
backend/   — Go API server + worker (cmd/api, cmd/worker)
app/       — Flutter mobile app (iOS + Android)
firmware/  — ESP32 PlatformIO project
docs/      — OpenAPI spec, MQTT/BLE protocol docs, game design
```

## Building and Running

### Start dev environment (Postgres + EMQX)
```bash
make up          # docker compose up -d
```

### Backend
```bash
make backend-run            # go run ./cmd/api (needs DATABASE_URL etc. from docker-compose)
make worker-run             # go run ./cmd/worker
make migrate-up             # run SQL migrations
make sqlc                   # regenerate sqlc query code
make test-backend           # go test ./... -race
```

Required env vars (set in docker-compose for dev):
- `DATABASE_URL` — Postgres connection string
- `JWT_SECRET` — signing key for JWT tokens
- `MQTT_BROKER` — EMQX address (default `tcp://localhost:1883`)

### Flutter app
```bash
make app-run     # flutter run
make test-app    # flutter test
cd app && flutter analyze
cd app && dart run build_runner build --delete-conflicting-outputs  # regenerate Riverpod/freezed/drift code
```

### Firmware
```bash
make firmware-build   # pio run
make firmware-test    # pio test -e native (host-side safety logic tests)
```

## Architecture

### Backend (`backend/`)
- **Two binaries**: `cmd/api` (HTTP + admin HTML) and `cmd/worker` (River job queue + MQTT subscriber).
- **Router**: `chi`. DB: `pgx/v5` + `sqlc`-generated queries. Migrations: `golang-migrate`.
- **Auth**: JWT access tokens (15 min) + rotating opaque refresh tokens stored hashed in `refresh_tokens`.
- **Payments**: provider abstraction in `internal/payments/provider.go`; `cod` and `stub` providers ship out of the box; add a gateway by implementing the `Provider` interface.
- **Reminder engine** (M3): River periodic job → evaluate due `reminders` → sensor override if device linked → FCM push via `internal/notifications`.
- **MQTT**: worker subscribes `devices/+/telemetry` and `devices/+/event/#`; validates device identity via EMQX HTTP auth hook at `/internal/mqtt/auth` and `/internal/mqtt/acl`.
- **Admin dashboard**: server-rendered `templ` + `htmx` at `/admin`, same binary as the API.

### Flutter app (`app/`)
- **State management**: Riverpod (+ riverpod_generator). **Navigation**: go_router with deep links.
- **Localization**: ARB files in `lib/l10n/`. Always use `EdgeInsetsDirectional`, `AlignmentDirectional`, and `start/end` (never `left/right`) for RTL safety.
- **Plant avatars**: Rive (`.riv` files in `assets/rive/`). One artboard per species family; mood/level/tap driven via Rive state machine inputs (see `docs/game-design.md`).
- **BLE**: `flutter_blue_plus` for device provisioning only. **QR scanning**: `mobile_scanner`.
- **Offline**: `drift` SQLite cache; care actions queued locally with client UUID for idempotency.

### Firmware (`firmware/`)
- ESP32 + PlatformIO. Reads soil moisture (capacitive ADC), light (BH1750), temp (DHT22/SHT31).
- Drives pump via MOSFET. Safety: 15 s hard cap, 30 min cooldown, max 4 auto-waterings/day — all enforced in firmware, not overridable by server.
- BLE GATT for provisioning (WiFi creds + claim token). WiFi + MQTT for remote operation.

## Key Protocol Docs

- `docs/protocol/mqtt-topics.md` — MQTT topic schema and ACL rules
- `docs/protocol/ble-gatt.md` — BLE GATT service/characteristic UUIDs and provisioning flow
- `docs/game-design.md` — Mood states, points, streaks, levels, Rive inputs
- `docs/api/openapi.yaml` — REST API contract (source of truth)

## RTL Rule

Every layout widget must use directional equivalents:
- `EdgeInsetsDirectional` not `EdgeInsets`
- `AlignmentDirectional` not `Alignment`
- `start`/`end` not `left`/`right` in all contexts
- `TextDirection` is set app-wide from locale; never hardcode it per-widget.
