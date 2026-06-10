#include <Arduino.h>
#include "sensors.h"
#include "watering.h"
#include "mqtt_client.h"
#include "ble_provision.h"

// Pins
#define PUMP_PIN        26
#define MOISTURE_PIN    34   // ADC1 channel
#define MANUAL_BTN_PIN  0    // BOOT button doubles as manual override

void setup() {
  Serial.begin(115200);
  pinMode(PUMP_PIN, OUTPUT);
  digitalWrite(PUMP_PIN, LOW);   // safety: pump off on boot
  pinMode(MANUAL_BTN_PIN, INPUT_PULLUP);

  Sensors::init(MOISTURE_PIN);
  Watering::init(PUMP_PIN);
  BLEProvision::init();           // starts BLE advertising for WiFi setup
}

void loop() {
  BLEProvision::loop();

  if (BLEProvision::isProvisioned()) {
    MQTTClient::loop();           // handles connect, subscribe, publish telemetry
  }

  Watering::loop();               // handles cooldown, max-duration watchdog

  // Manual button: long press (3s) disables auto-watering
  if (digitalRead(MANUAL_BTN_PIN) == LOW) {
    Watering::manualOverride();
  }

  delay(100);
}
