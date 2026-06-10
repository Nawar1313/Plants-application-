-- Enable UUID generation
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ─── Users ───────────────────────────────────────────────────────────────────

CREATE TABLE users (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone         TEXT UNIQUE,
    email         TEXT UNIQUE,
    password_hash TEXT,
    name          TEXT NOT NULL DEFAULT '',
    role          TEXT NOT NULL DEFAULT 'customer' CHECK (role IN ('customer','admin')),
    locale        TEXT NOT NULL DEFAULT 'ar',
    fcm_tokens    JSONB NOT NULL DEFAULT '[]',
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE refresh_tokens (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash  TEXT NOT NULL UNIQUE,
    expires_at  TIMESTAMPTZ NOT NULL,
    revoked_at  TIMESTAMPTZ,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_refresh_tokens_user ON refresh_tokens(user_id);

-- ─── Catalog ─────────────────────────────────────────────────────────────────

CREATE TABLE species (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scientific_name      TEXT NOT NULL,
    name_en              TEXT NOT NULL,
    name_ar              TEXT NOT NULL,
    avatar_rive_artboard TEXT NOT NULL DEFAULT 'default',
    difficulty           SMALLINT NOT NULL DEFAULT 2 CHECK (difficulty BETWEEN 1 AND 5),
    -- care_profile keys: water_days, fertilize_days, repot_months, light,
    --   min_moisture_pct, max_moisture_pct, min_temp_c, max_temp_c, notes_en, notes_ar
    care_profile         JSONB NOT NULL DEFAULT '{}',
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE products (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    type        TEXT NOT NULL CHECK (type IN ('plant','hardware','accessory')),
    species_id  UUID REFERENCES species(id),
    sku         TEXT UNIQUE NOT NULL,
    name_en     TEXT NOT NULL,
    name_ar     TEXT NOT NULL,
    desc_en     TEXT NOT NULL DEFAULT '',
    desc_ar     TEXT NOT NULL DEFAULT '',
    price_cents BIGINT NOT NULL,
    currency    TEXT NOT NULL DEFAULT 'SAR',
    stock       INT NOT NULL DEFAULT 0,
    images      JSONB NOT NULL DEFAULT '[]',
    active      BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- One row per physical plant unit; each has a unique QR token
CREATE TABLE plant_units (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id   UUID NOT NULL REFERENCES products(id),
    species_id   UUID NOT NULL REFERENCES species(id),
    qr_token     TEXT NOT NULL UNIQUE,
    status       TEXT NOT NULL DEFAULT 'in_stock' CHECK (status IN ('in_stock','sold','claimed')),
    order_item_id UUID,                       -- set when sold
    claimed_by   UUID REFERENCES users(id),   -- set when claimed via QR scan
    claimed_at   TIMESTAMPTZ,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_plant_units_qr ON plant_units(qr_token);
CREATE INDEX idx_plant_units_status ON plant_units(status);

-- ─── Orders ──────────────────────────────────────────────────────────────────

CREATE TABLE orders (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id              UUID NOT NULL REFERENCES users(id),
    status               TEXT NOT NULL DEFAULT 'pending'
                           CHECK (status IN ('pending','confirmed','out_for_delivery','delivered','cancelled')),
    payment_method       TEXT NOT NULL CHECK (payment_method IN ('cod','online')),
    payment_status       TEXT NOT NULL DEFAULT 'unpaid' CHECK (payment_status IN ('unpaid','paid','refunded')),
    delivery_address     JSONB NOT NULL DEFAULT '{}',
    delivery_notes       TEXT NOT NULL DEFAULT '',
    total_cents          BIGINT NOT NULL,
    currency             TEXT NOT NULL DEFAULT 'SAR',
    scheduled_delivery_at TIMESTAMPTZ,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE order_items (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id        UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id      UUID NOT NULL REFERENCES products(id),
    qty             INT NOT NULL DEFAULT 1,
    unit_price_cents BIGINT NOT NULL
);

CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_status ON orders(status);

CREATE TABLE payments (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id     UUID NOT NULL REFERENCES orders(id),
    provider     TEXT NOT NULL,    -- 'cod', 'stub', or gateway name
    provider_ref TEXT,
    amount_cents BIGINT NOT NULL,
    status       TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','paid','failed','refunded')),
    raw          JSONB,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─── Virtual plants ──────────────────────────────────────────────────────────

CREATE TABLE user_plants (
    id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id            UUID NOT NULL REFERENCES users(id),
    species_id         UUID NOT NULL REFERENCES species(id),
    plant_unit_id      UUID REFERENCES plant_units(id),
    nickname           TEXT NOT NULL DEFAULT '',
    -- avatar_config: {pot_color, accessory_id, face_style}
    avatar_config      JSONB NOT NULL DEFAULT '{}',
    acquired_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_watered_at    TIMESTAMPTZ,
    last_fertilized_at TIMESTAMPTZ,
    last_repotted_at   TIMESTAMPTZ,
    health             INT NOT NULL DEFAULT 100 CHECK (health BETWEEN 0 AND 100),
    mood               TEXT NOT NULL DEFAULT 'happy'
                         CHECK (mood IN ('thriving','happy','thirsty','sad','wilting','sleeping')),
    level              INT NOT NULL DEFAULT 1,
    xp                 INT NOT NULL DEFAULT 0,
    device_id          UUID,                    -- FK added after devices table
    photo_timeline     JSONB NOT NULL DEFAULT '[]',
    archived           BOOLEAN NOT NULL DEFAULT FALSE,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_user_plants_user ON user_plants(user_id);

-- ─── IoT Devices ─────────────────────────────────────────────────────────────

CREATE TABLE devices (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL REFERENCES users(id),
    user_plant_id       UUID REFERENCES user_plants(id),
    hw_id               TEXT NOT NULL UNIQUE,
    mqtt_username       TEXT NOT NULL UNIQUE,
    mqtt_password_hash  TEXT NOT NULL,
    fw_version          TEXT,
    last_seen_at        TIMESTAMPTZ,
    -- config: {report_interval_s, auto_water: {enabled, below_pct}}
    config              JSONB NOT NULL DEFAULT '{"report_interval_s":600,"auto_water":{"enabled":false,"below_pct":25}}',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE user_plants ADD CONSTRAINT fk_device FOREIGN KEY (device_id) REFERENCES devices(id);

CREATE TABLE sensor_readings (
    id                  BIGSERIAL PRIMARY KEY,
    device_id           UUID NOT NULL REFERENCES devices(id),
    ts                  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    soil_moisture_pct   REAL,
    light_lux           REAL,
    temp_c              REAL,
    battery_pct         REAL
);

CREATE INDEX idx_sensor_readings_device_ts ON sensor_readings(device_id, ts DESC);
CREATE INDEX idx_sensor_readings_ts ON sensor_readings USING BRIN(ts);

CREATE TABLE watering_events (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    device_id    UUID NOT NULL REFERENCES devices(id),
    source       TEXT NOT NULL CHECK (source IN ('remote','auto','manual_button')),
    duration_ms  INT NOT NULL,
    requested_by UUID REFERENCES users(id),
    ts           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─── Care & Reminders ────────────────────────────────────────────────────────

CREATE TABLE reminders (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_plant_id  UUID NOT NULL REFERENCES user_plants(id) ON DELETE CASCADE,
    type           TEXT NOT NULL CHECK (type IN ('water','fertilize','repot','sunlight')),
    due_at         TIMESTAMPTZ NOT NULL,
    status         TEXT NOT NULL DEFAULT 'scheduled'
                     CHECK (status IN ('scheduled','sent','done','skipped','suppressed')),
    sent_at        TIMESTAMPTZ,
    done_at        TIMESTAMPTZ
);

CREATE INDEX idx_reminders_due ON reminders(due_at) WHERE status = 'scheduled';
CREATE INDEX idx_reminders_plant ON reminders(user_plant_id);

CREATE TABLE care_actions (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_plant_id  UUID NOT NULL REFERENCES user_plants(id),
    type           TEXT NOT NULL CHECK (type IN ('water','fertilize','repot','sunlight','photo')),
    source         TEXT NOT NULL CHECK (source IN ('app','sensor','device')),
    points_awarded INT NOT NULL DEFAULT 0,
    ts             TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_care_actions_plant ON care_actions(user_plant_id, ts DESC);

-- ─── Game ────────────────────────────────────────────────────────────────────

CREATE TABLE game_state (
    user_id         UUID PRIMARY KEY REFERENCES users(id),
    points          BIGINT NOT NULL DEFAULT 0,
    streak_days     INT NOT NULL DEFAULT 0,
    longest_streak  INT NOT NULL DEFAULT 0,
    last_action_date DATE,
    freeze_tokens   INT NOT NULL DEFAULT 0,
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE achievements (
    id          TEXT PRIMARY KEY,
    name_en     TEXT NOT NULL,
    name_ar     TEXT NOT NULL,
    desc_en     TEXT NOT NULL,
    desc_ar     TEXT NOT NULL,
    icon        TEXT NOT NULL,
    points      INT NOT NULL DEFAULT 0,
    criteria    JSONB NOT NULL DEFAULT '{}'
);

CREATE TABLE user_achievements (
    user_id        UUID NOT NULL REFERENCES users(id),
    achievement_id TEXT NOT NULL REFERENCES achievements(id),
    earned_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, achievement_id)
);

-- ─── Notifications ───────────────────────────────────────────────────────────

CREATE TABLE notifications (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    UUID NOT NULL REFERENCES users(id),
    title_en   TEXT NOT NULL,
    title_ar   TEXT NOT NULL,
    body_en    TEXT NOT NULL,
    body_ar    TEXT NOT NULL,
    type       TEXT NOT NULL,
    payload    JSONB NOT NULL DEFAULT '{}',
    read_at    TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notifications_user ON notifications(user_id, created_at DESC);
