#pragma once
#include <stdint.h>
#include <stddef.h>
struct Command { uint8_t mode, intensity, duration; };
inline bool parseCommand(const uint8_t* p, size_t n, Command& c) {
  if (!p || n != 3 || p[0] > 3) return false;
  c = {p[0], p[1], uint8_t(p[2] > 30 ? 30 : p[2])};
  return true;
}
enum class Output : uint8_t { Off, Motor, Tone };
struct Sequencer {
  Command cmd{0,0,0};
  uint32_t start = 0;
  void stop() { cmd = {0,0,0}; }
  void begin(Command c, uint32_t now) { cmd = c; start = now; }
  Output output(uint32_t now) const {
    if (!cmd.mode || !cmd.intensity || !cmd.duration) return Output::Off;
    const uint32_t elapsed = now - start, d = uint32_t(cmd.duration)*100;
    if (cmd.mode == 1) return elapsed < d ? Output::Motor : Output::Off;
    if (cmd.mode == 2) return elapsed < d ? Output::Tone : Output::Off;
    if (elapsed < d) return Output::Tone;
    if (elapsed < d + 100) return Output::Off;
    return elapsed < 2*d + 100 ? Output::Motor : Output::Off;
  }
  bool finished(uint32_t now) const {
    return !cmd.mode || !cmd.intensity || !cmd.duration ||
      now-start >= uint32_t(cmd.duration)*100*(cmd.mode == 3 ? 2 : 1)+(cmd.mode == 3 ? 100 : 0);
  }
};
constexpr uint8_t MOTOR_MAX_DUTY = 180;
inline uint8_t motorDuty(uint8_t intensity) { return uint16_t(intensity)*MOTOR_MAX_DUTY/255; }
inline uint8_t batteryPercent(uint16_t mv) {
  constexpr uint16_t v[] = {3300,3500,3650,3700,3750,3800,3850,3900,4000,4100,4200};
  constexpr uint8_t p[] = {0,5,10,20,30,40,50,60,75,90,100};
  if (mv <= v[0]) return 0;
  for (unsigned i=1;i<sizeof(v)/sizeof(v[0]);++i)
    if (mv <= v[i]) return p[i-1]+uint32_t(mv-v[i-1])*(p[i]-p[i-1])/(v[i]-v[i-1]);
  return 100;
}
