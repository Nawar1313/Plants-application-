# MQTT Topic Schema

Broker: EMQX. Each device authenticates with its unique `mqtt_username` / `mqtt_password`
(generated at provisioning time and stored hashed in `devices.mqtt_password_hash`).

## Upstream (device → broker → backend)

### Telemetry  
`devices/{hw_id}/telemetry`  QoS 1, every `report_interval_s` seconds (default 600)

```json
{
  "ts": 1718000000,
  "moist": 42.1,
  "lux": 800,
  "temp": 24.5,
  "batt": 87
}
```

### Watering event  
`devices/{hw_id}/event/watered`  QoS 1, fired after each watering

```json
{
  "source": "auto | cmd | manual_button",
  "duration_ms": 4000,
  "req_id": "uuid-if-triggered-by-cmd"
}
```

### Status (LWT)  
`devices/{hw_id}/status`  retained, QoS 1

```json
{ "online": true }   // connected
{ "online": false }  // LWT / disconnect
```

### Command acknowledgement  
`devices/{hw_id}/cmd/ack`  QoS 1

```json
{ "req_id": "uuid", "ok": true, "error": null }
```

## Downstream (backend → broker → device)

### Water command  
`devices/{hw_id}/cmd/water`  QoS 1

```json
{ "duration_ms": 4000, "req_id": "uuid" }
```
Firmware clamps `duration_ms` to `MAX_DURATION_MS` (15 000 ms) regardless of value sent.

### Config update  
`devices/{hw_id}/cmd/config`  QoS 1

```json
{
  "report_interval_s": 600,
  "auto_water": {
    "enabled": true,
    "below_pct": 25
  }
}
```

## ACL Rules (enforced by EMQX via backend HTTP hook)

| Client     | Allowed publish                    | Allowed subscribe                    |
|------------|-------------------------------------|--------------------------------------|
| device     | `devices/{own_hw_id}/#`            | `devices/{own_hw_id}/cmd/#`          |
| backend    | `devices/+/cmd/#`                  | `devices/+/telemetry`, `devices/+/event/#`, `devices/+/status`, `devices/+/cmd/ack` |
