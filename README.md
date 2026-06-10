# Ghosn (غصن) 🌱

A plant store app with virtual pet-style plant care and IoT sensor integration.

- Buy real plants and sensor kits in the app — delivered personally.
- Scan the QR code on your plant to claim it and get a Pou-style virtual avatar with moods, care reminders, points, and streaks.
- Optional ESP32 sensor kit monitors soil moisture, light, and temperature, and can water automatically.
- Arabic (default) + English, full RTL support.

## Monorepo layout

```
backend/   — Go API server + worker (cmd/api, cmd/worker)
app/       — Flutter mobile app (iOS + Android)
firmware/  — ESP32 PlatformIO project
docs/      — OpenAPI spec, MQTT/BLE protocol docs, game design
```

## How to run

### Prerequisites

| Component | Requirements |
|-----------|--------------|
| Flutter app | [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.22+, Android Studio (emulator) or Xcode (iOS, Mac only), or a real phone with USB debugging |
| Backend | Docker + Docker Compose, Go 1.22+ |
| Firmware | [PlatformIO](https://platformio.org/install), ESP32 dev board |

### 1. Clone

```bash
git clone https://github.com/Nawar1313/Plants-application-.git
cd Plants-application-
```

### 2. Run the Flutter app

The app starts without the backend (placeholder screens at this stage):

```bash
cd app
flutter pub get
flutter run
```

You'll see the bottom-nav shell — Store, Greenhouse (my plants), and Profile tabs — plus Login/OTP, QR-scan, cart/checkout, and device screens, in Arabic with RTL by default.

### 3. Run the backend (optional)

```bash
make up           # starts Postgres + EMQX in Docker
export DATABASE_URL="postgres://ghosn:ghosn@localhost:5432/ghosn?sslmode=disable"
make migrate-up   # apply SQL migrations
make backend-run  # API on localhost:8080, admin dashboard at /admin
```

In a second terminal, run the background worker (jobs + MQTT subscriber):

```bash
make worker-run
```

Required env vars (already set in `docker-compose.yml` for dev):

- `DATABASE_URL` — Postgres connection string
- `JWT_SECRET` — signing key for JWT tokens
- `MQTT_BROKER` — EMQX address (default `tcp://localhost:1883`)

### 4. Build the firmware (optional)

```bash
make firmware-build   # pio run
make firmware-test    # pio test -e native (host-side safety logic tests)
```

## Tests

```bash
make test-backend     # go test ./... -race
make test-app         # flutter test
```

## Project status

| Milestone | Scope | Status |
|-----------|-------|--------|
| M0 | Monorepo scaffold — backend, app, firmware, protocol docs | ✅ Done |
| M1 | Auth (phone OTP, JWT + refresh tokens) | ⬜ Next |
| M2 | Store — catalog, cart, orders, payments | ⬜ |
| M3 | Plant claiming, avatars, care game, reminders | ⬜ |
| M4 | IoT — device pairing, telemetry, auto-watering | ⬜ |

## Key docs

- [`docs/api/openapi.yaml`](docs/api/openapi.yaml) — REST API contract (source of truth)
- [`docs/protocol/mqtt-topics.md`](docs/protocol/mqtt-topics.md) — MQTT topic schema and ACL rules
- [`docs/protocol/ble-gatt.md`](docs/protocol/ble-gatt.md) — BLE provisioning flow
- [`docs/game-design.md`](docs/game-design.md) — Moods, points, streaks, levels
