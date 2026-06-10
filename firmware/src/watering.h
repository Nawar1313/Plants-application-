#pragma once
#include <Arduino.h>

namespace Watering {
  // Safety constants (firmware-enforced, cannot be overridden by server commands)
  static constexpr uint32_t MAX_DURATION_MS  = 15000;   // 15 s hard cap
  static constexpr uint32_t MIN_COOLDOWN_MS  = 1800000; // 30 min between activations
  static constexpr uint8_t  MAX_AUTO_PER_DAY = 4;

  void init(uint8_t pumpPin);
  void loop();

  // Returns actual duration clamped to safety limits; 0 if in cooldown or daily cap reached
  uint32_t water(uint32_t requestedMs, bool isAuto);

  void manualOverride();   // button press; disables auto mode until reboot
  bool isAutoEnabled();
}
