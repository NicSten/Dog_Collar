#include "../phase1/src/command.h"
#include <cassert>
int main(){
  Command c{};
  uint8_t p[]={3,255,255};
  assert(parseCommand(p,3,c)&&c.duration==30);
  assert(!parseCommand(p,2,c)); assert(!parseCommand(p,4,c));
  p[0]=4; assert(!parseCommand(p,3,c));
  for(uint8_t m=0;m<4;m++){p[0]=m;assert(parseCommand(p,3,c));}
  Sequencer s; s.begin({3,75,3},100);
  assert(s.output(100)==Output::Tone);
  assert(s.output(399)==Output::Tone);
  assert(s.output(400)==Output::Off);
  assert(s.output(500)==Output::Motor);
  assert(s.finished(800)); assert(s.output(800)==Output::Off);
  s.begin({1,255,15},900); s.begin({2,75,1},950);
  assert(s.output(950)==Output::Tone); s.stop(); assert(s.finished(951));
  s.begin({1,0,3},0); assert(s.finished(0));
  s.begin({1,255,0},0); assert(s.finished(0));
  s.begin({1,255,1},0xfffffff0u); assert(s.output(20)==Output::Motor); assert(s.finished(84));
  assert(motorDuty(255)==180 && motorDuty(0)==0);
  for(int i=0;i<256;i++) assert(motorDuty(i)<=180);
  assert(batteryPercent(3200)==0&&batteryPercent(4200)==100&&batteryPercent(4500)==100);
  for(int v=3301;v<=4200;v++) assert(batteryPercent(v)>=batteryPercent(v-1));
}
