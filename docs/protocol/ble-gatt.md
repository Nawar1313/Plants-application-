# BLE GATT Profile — Ghosn Sensor Kit

Service UUID: `A11B0001-D4E5-4F6A-B7C8-9D0E1F2A3B4C`

## Characteristics

| UUID suffix | Name              | Properties   | Description |
|-------------|-------------------|--------------|-------------|
| `...0002`   | `wifi_ssid`       | Write        | WiFi SSID (UTF-8, max 32 bytes) |
| `...0003`   | `wifi_pass`       | Write        | WiFi password; app must be paired via BLE bonding before write is accepted |
| `...0004`   | `claim_token`     | Write        | One-time token from `POST /api/v1/devices/claim-token`; device sends on first MQTT connect to bind to the user account |
| `...0005`   | `provision_status`| Notify       | `0x00` = idle, `0x01` = connecting, `0x02` = connected+claimed, `0xFF` = error |
| `...0006`   | `live_reading`    | Notify       | 10-byte packed reading when in BLE range (no cloud needed); `[moist_u8, lux_hi, lux_lo, temp_s8_x2, batt_u8, pad3]` |
| `...0007`   | `local_water`     | Write        | Trigger watering locally: 4-byte little-endian `duration_ms`; firmware applies safety clamp |

## Provisioning flow

1. App fetches `POST /api/v1/devices/claim-token` → `{ "token": "...", "hw_id": "..." }`.
2. App opens BLE scan, finds device advertising service UUID.
3. App bonds (ensures secure channel), writes `wifi_ssid`, `wifi_pass`, then `claim_token`.
4. App subscribes to `provision_status` notify.
5. Device connects to WiFi, connects to MQTT broker, sends claim token in CONNECT payload.
6. Backend validates token, creates `devices` row, links to user.
7. Device publishes `{ "online": true }` on status topic; backend updates `last_seen_at`.
8. `provision_status` notifies `0x02` — provisioning complete.
