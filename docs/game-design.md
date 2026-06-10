# Ghosn — Game Design

## Mood States

Drives the Rive state machine `mood` input (0–5).

| State     | Value | Trigger condition |
|-----------|-------|-------------------|
| Thriving  | 5     | health ≥ 90, no overdue reminders |
| Happy     | 4     | health ≥ 70 |
| Thirsty   | 3     | water reminder overdue OR sensor moisture < threshold |
| Sad       | 2     | health 40–69 (any reminder > 24 h overdue) |
| Wilting   | 1     | health < 40 (multiple reminders > 3 days overdue) |
| Sleeping  | 0     | local time 22:00–06:00 (cosmetic only, no penalty) |

## Health

- Starts at 100; floor is 10 (the plant is never "dead" — avoids discouraging users).
- **Decrease**: −5 per day for each overdue care type (water, fertilize, repot, sunlight).
- **Restore**: +15 per completed care action; instant restore to ≥ 70 when sensor confirms moisture OK.

## Care Actions & Points

| Action         | Source         | Points | Multiplier |
|----------------|----------------|--------|------------|
| Water          | App/button     | 10     | ×streak, ×1.5 if sensor-verified |
| Fertilize      | App            | 20     | ×streak |
| Repot          | App            | 50     | ×streak |
| Sunlight       | App            | 10     | ×streak |
| Photo check-in | App (camera)   | 15     | — |
| Remote water   | Device/MQTT    | 10     | ×1.5 (sensor-verified) |

Streak multiplier: `1 + min(streak_days / 30, 1.0)` → max ×2.0 at 30-day streak.

## Streaks

- A streak day = at least one care action completed that day when a reminder was due.
- Grace period: 1 freeze token per week. Using a token saves the streak but consumes it.
- `game_state.freeze_tokens` refills by 1 every Monday.

## Plant Levels

- Plant XP accumulates from care actions (points × 0.1 XP per point, rounded).
- Levels 1–20; XP threshold per level: `100 × level^1.4` (level 5 ≈ 950 XP, level 20 ≈ 8 400 XP).
- Level-up unlocks: pot color variants, face accessories, and lusher Rive avatar artboard states.
- Levels 8, 12, 16, 20 require a photo check-in to unlock ("show me how I've grown").

## Sensor Override

When a sensor kit is linked:
1. "Water me!" button is driven by `soil_moisture_pct < species.care_profile.min_moisture_pct`.
2. Tapping "Water" manually (or triggering remote watering) starts a 30-minute confirmation window.
3. If the sensor registers a moisture rise > 10% within the window → action confirmed, full points.
4. If not → gentle nudge: "I'm still thirsty — did the water reach my roots?" (no penalty).
5. Auto-watering (firmware-triggered) auto-confirms the `care_action` in the backend.

## Celebration Moments

- Level-up: full-screen Rive burst animation + haptic + sound.
- Streak milestone (7, 14, 30 days): confetti shower.
- Achievement unlock: slide-up card with icon, name (in user's locale), and points.
- First plant claim: onboarding animation with plant arriving in the greenhouse.

## Rive State Machine Inputs

| Input name  | Type   | Description |
|-------------|--------|-------------|
| `mood`      | Number | 0–5 mood value (see table above) |
| `level`     | Number | 1–20 for avatar size/lushness |
| `tap`       | Trigger| User taps the plant avatar |
| `water`     | Trigger| Watering animation plays |
| `celebrate` | Trigger| Level-up / achievement burst |
| `moisturePct`| Number| 0–100, drives droop when low (live from sensor) |
